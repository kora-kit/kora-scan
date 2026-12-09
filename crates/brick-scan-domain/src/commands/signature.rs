use std::collections::HashMap;

use brick_engine::files::FileKey;
use brick_engine::sql::{Connection, params};
use brick_engine::{Command, CommandError, JobContext, StorageError};
use brick_scan_imaging::{
    ImagingError, InkColour, InkPoint, RgbImage, RgbaImage, TEXT_INK_HEIGHT, decode_ink, encode_ink, rasterize_ink,
    render_text, stamp, stamp_turned,
};
use uuid::Uuid;

use super::carry::keep_all;
use super::context::ScanContext;
use super::document::{Document, Page, document_title, read_document, read_pages};
use super::files::{insert_file, remove_files};
use super::now;
use super::refusal::{Outcome, Refusal};
use super::rework::Rework;

pub const MAX_PLACEMENTS: usize = 50;
pub const MIN_SIGNATURE_WIDTH: f64 = 0.05;
const SIGNATURE_DRAWING: &str = "signature_drawing";
const INK_SCALE: f32 = 3.0;

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Signature {
    pub id: String,
    pub width: u32,
    pub height: u32,
    pub created_at: i64,
}

#[derive(Debug, Clone, PartialEq)]
pub struct Placement {
    pub page_id: String,
    pub signature_id: Option<String>,
    pub text: Option<String>,
    pub left: f64,
    pub top: f64,
    pub width: f64,
    pub turn: f64,
}

pub struct SaveSignature {
    pub strokes: Vec<Vec<InkPoint>>,
    pub stroke_width: f32,
    pub ink: InkColour,
}

impl Command for SaveSignature {
    const NAME: &'static str = "scan.signature.save";
    type Output = Outcome<Signature>;
}

pub struct ListSignatures;

impl Command for ListSignatures {
    const NAME: &'static str = "scan.signature.list";
    type Output = Outcome<Vec<Signature>>;
}

pub struct DeleteSignature {
    pub id: String,
}

impl Command for DeleteSignature {
    const NAME: &'static str = "scan.signature.delete";
    type Output = Outcome<()>;
}

pub struct RenderSignature {
    pub id: String,
}

impl Command for RenderSignature {
    const NAME: &'static str = "scan.signature.render";
    type Output = Outcome<Vec<u8>>;
}

pub struct Drawing {
    pub strokes: Vec<Vec<InkPoint>>,
    pub stroke_width: f32,
    pub ink: InkColour,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct DrawnInk {
    pub png: Vec<u8>,
    pub width: u32,
    pub height: u32,
}

impl Command for Drawing {
    const NAME: &'static str = "scan.signature.preview";
    type Output = Outcome<DrawnInk>;
}

pub struct StampText {
    pub text: String,
}

impl Command for StampText {
    const NAME: &'static str = "scan.stamp.preview";
    type Output = Outcome<DrawnInk>;
}

#[derive(Debug, Clone, PartialEq, Eq, Hash)]
enum InkSource {
    Drawn,
    Saved(String),
    Text(String),
}

impl InkSource {
    fn of(placement: &Placement) -> Self {
        match (&placement.text, &placement.signature_id) {
            (Some(text), _) => Self::Text(text.clone()),
            (None, Some(id)) => Self::Saved(id.clone()),
            (None, None) => Self::Drawn,
        }
    }
}

pub struct PlaceSignatures {
    pub document_id: String,
    pub placements: Vec<Placement>,
    pub drawing: Option<Drawing>,
    pub title: String,
    pub job: JobContext,
}

impl Command for PlaceSignatures {
    const NAME: &'static str = "scan.signature.place";
    type Output = Outcome<Document>;
}

pub(super) fn save_signature(
    context: &ScanContext,
    command: SaveSignature,
) -> Result<Outcome<Signature>, CommandError> {
    let ink = match rasterize(&command.strokes, command.stroke_width, command.ink) {
        Ok(ink) => ink,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let bytes = encode_ink(&ink).map_err(|e| CommandError::failed::<SaveSignature>(e.to_string()))?;
    store_signature::<SaveSignature>(context, &bytes, ink.width(), ink.height()).map(Ok)
}

fn rasterize(strokes: &[Vec<InkPoint>], stroke_width: f32, ink: InkColour) -> Outcome<RgbaImage> {
    match rasterize_ink(strokes, stroke_width, INK_SCALE, ink) {
        Ok(ink) => Ok(ink),
        Err(brick_scan_imaging::ImagingError::EmptyDrawing) => Err(Refusal::EmptyDrawing),
        Err(_) => Err(Refusal::InvalidDrawing),
    }
}

pub(super) fn preview_drawing(drawing: &Drawing) -> Result<Outcome<DrawnInk>, CommandError> {
    let ink = match drawn_ink(drawing) {
        Ok(ink) => ink,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let png = encode_ink(&ink).map_err(|e| CommandError::failed::<Drawing>(e.to_string()))?;
    Ok(Ok(DrawnInk {
        png,
        width: ink.width(),
        height: ink.height(),
    }))
}

fn drawn_ink(drawing: &Drawing) -> Outcome<RgbaImage> {
    rasterize(&drawing.strokes, drawing.stroke_width, drawing.ink)
}

pub(super) fn store_signature<C: Command>(
    context: &ScanContext,
    bytes: &[u8],
    width: u32,
    height: u32,
) -> Result<Signature, CommandError> {
    let file_id = Uuid::now_v7().to_string();
    let seal = context
        .files
        .write_bytes(&file_id, bytes)
        .map_err(|e| CommandError::failed::<C>(e.to_string()))?;
    let signature = Signature {
        id: Uuid::now_v7().to_string(),
        width,
        height,
        created_at: now(),
    };
    let stored = context.store.command::<C, _>(|store| {
        store.transaction(|tx| {
            insert_file(tx, &file_id, SIGNATURE_DRAWING, &seal, "complete", signature.created_at)?;
            tx.execute(
                "INSERT INTO scan_signatures (id, drawing_file_id, width, height, created_at) \
                 VALUES (?1, ?2, ?3, ?4, ?5);",
                params![
                    signature.id,
                    file_id,
                    signature.width,
                    signature.height,
                    signature.created_at
                ],
            )?;
            Ok(())
        })
    });
    if let Err(error) = stored {
        let _ = context.files.remove(&file_id);
        return Err(error);
    }
    Ok(signature)
}

pub(super) fn list_signatures(context: &ScanContext) -> Result<Outcome<Vec<Signature>>, CommandError> {
    context.store.command::<ListSignatures, _>(|store| {
        let mut statement = store
            .connection()
            .prepare("SELECT id, width, height, created_at FROM scan_signatures ORDER BY created_at DESC, id DESC;")?;
        let rows = statement.query_map([], |row| {
            Ok(Signature {
                id: row.get(0)?,
                width: row.get(1)?,
                height: row.get(2)?,
                created_at: row.get(3)?,
            })
        })?;
        Ok(Ok(rows.collect::<Result<Vec<_>, _>>()?))
    })
}

pub(super) fn delete_signature(context: &ScanContext, command: DeleteSignature) -> Result<Outcome<()>, CommandError> {
    let removed = context.store.command::<DeleteSignature, _>(|store| {
        store.transaction(|tx| {
            let Some((file_id, _)) = drawing_of(tx, &command.id)? else {
                return Ok(Err(Refusal::SignatureNotFound));
            };
            tx.execute("DELETE FROM scan_signatures WHERE id = ?1;", params![command.id])?;
            tx.execute(
                "UPDATE scan_files SET state = 'orphaned' WHERE id = ?1;",
                params![file_id],
            )?;
            Ok(Ok(file_id))
        })
    })?;
    match removed {
        Ok(file_id) => {
            remove_files(context, &[file_id])?;
            Ok(Ok(()))
        }
        Err(refusal) => Ok(Err(refusal)),
    }
}

pub(super) fn render_signature(
    context: &ScanContext,
    command: RenderSignature,
) -> Result<Outcome<Vec<u8>>, CommandError> {
    Ok(load_ink::<RenderSignature>(context, &command.id)?
        .and_then(|ink| encode_ink(&ink).map_err(|_| Refusal::DamagedImage)))
}

pub(super) fn place_signatures(
    context: &ScanContext,
    command: PlaceSignatures,
) -> Result<Outcome<Document>, CommandError> {
    if command.placements.is_empty() || command.placements.len() > MAX_PLACEMENTS {
        return Ok(Err(Refusal::NoPlacements));
    }
    let Some(title) = document_title(&command.title) else {
        return Ok(Err(Refusal::InvalidTitle));
    };
    let source = context.store.command::<PlaceSignatures, _>(|store| {
        let connection = store.connection();
        Ok(match read_document(connection, &command.document_id)? {
            Some(document) => Some((document, read_pages(connection, &command.document_id)?)),
            None => None,
        })
    })?;
    let Some((document, pages)) = source else {
        return Ok(Err(Refusal::DocumentNotFound));
    };
    let mut by_page: HashMap<&str, Vec<&Placement>> = HashMap::new();
    for placement in &command.placements {
        if !pages.iter().any(|page| page.id == placement.page_id) {
            return Ok(Err(Refusal::PageNotFound));
        }
        by_page.entry(placement.page_id.as_str()).or_default().push(placement);
    }
    let mut inks: HashMap<InkSource, RgbaImage> = HashMap::new();
    if let Some(drawing) = &command.drawing {
        match drawn_ink(drawing) {
            Ok(ink) => inks.insert(InkSource::Drawn, ink),
            Err(refusal) => return Ok(Err(refusal)),
        };
    }
    for placement in &command.placements {
        let source = InkSource::of(placement);
        if inks.contains_key(&source) {
            continue;
        }
        let ink = match &source {
            InkSource::Drawn => continue,
            InkSource::Saved(id) => load_ink::<PlaceSignatures>(context, id)?,
            InkSource::Text(text) => text_ink(text),
        };
        match ink {
            Ok(ink) => inks.insert(source, ink),
            Err(refusal) => return Ok(Err(refusal)),
        };
    }
    Rework {
        context,
        job: &command.job,
        touched: |page: &Page| by_page.contains_key(page.id.as_str()),
        draw: |page: &Page, sheet: &mut RgbImage| {
            for placement in by_page.get(page.id.as_str()).map(Vec::as_slice).unwrap_or_default() {
                let Some(ink) = inks.get(&InkSource::of(placement)) else {
                    return Err(Refusal::SignatureNotFound);
                };
                let Some((left, top, width, height)) = box_on(placement, ink, sheet.width(), sheet.height()) else {
                    return Err(Refusal::SignatureOutOfBounds);
                };
                if placement.turn == 0.0 {
                    stamp(sheet, ink, left, top, width, height);
                } else {
                    stamp_turned(sheet, ink, left, top, width, height, placement.turn);
                }
            }
            Ok(())
        },
        keeps: keep_all,
    }
    .document::<PlaceSignatures>(&document, &pages, title)
}

fn text_ink(text: &str) -> Outcome<RgbaImage> {
    match render_text(text, TEXT_INK_HEIGHT) {
        Ok(ink) => Ok(ink),
        Err(ImagingError::UnsupportedCharacter) => Err(Refusal::StampTextUnsupported),
        Err(_) => Err(Refusal::StampTextLength),
    }
}

pub(super) fn preview_stamp(command: &StampText) -> Result<Outcome<DrawnInk>, CommandError> {
    let ink = match text_ink(&command.text) {
        Ok(ink) => ink,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let png = encode_ink(&ink).map_err(|e| CommandError::failed::<StampText>(e.to_string()))?;
    Ok(Ok(DrawnInk {
        png,
        width: ink.width(),
        height: ink.height(),
    }))
}

fn box_on(placement: &Placement, ink: &RgbaImage, page_width: u32, page_height: u32) -> Option<(u32, u32, u32, u32)> {
    let Placement {
        left, top, width, turn, ..
    } = *placement;
    if ![left, top, width, turn].iter().all(|v| v.is_finite()) || width < MIN_SIGNATURE_WIDTH || left < 0.0 || top < 0.0
    {
        return None;
    }
    let (page_w, page_h) = (f64::from(page_width), f64::from(page_height));
    let box_w = width * page_w;
    let box_h = box_w * f64::from(ink.height()) / f64::from(ink.width());
    let (x, y) = (left * page_w, top * page_h);
    let slack = 0.5;
    if x + box_w > page_w + slack || y + box_h > page_h + slack {
        return None;
    }
    let pixel = |v: f64| v.round().max(0.0) as u32;
    let (x, y) = (pixel(x), pixel(y));
    let w = pixel(box_w).clamp(1, page_width.saturating_sub(x).max(1));
    let h = pixel(box_h).clamp(1, page_height.saturating_sub(y).max(1));
    Some((x, y, w, h))
}

fn drawing_of(connection: &Connection, id: &str) -> Result<Option<(String, Vec<u8>)>, StorageError> {
    let mut statement = connection.prepare(
        "SELECT f.id, f.file_key FROM scan_signatures s JOIN scan_files f ON f.id = s.drawing_file_id \
         WHERE s.id = ?1;",
    )?;
    let mut rows = statement.query_map(params![id], |row| Ok((row.get(0)?, row.get(1)?)))?;
    Ok(rows.next().transpose()?)
}

fn load_ink<C: Command>(context: &ScanContext, id: &str) -> Result<Outcome<RgbaImage>, CommandError> {
    let Some((file_id, key)) = context
        .store
        .command::<C, _>(|store| drawing_of(store.connection(), id))?
    else {
        return Ok(Err(Refusal::SignatureNotFound));
    };
    let key = FileKey::from_bytes(&key).map_err(|e| CommandError::failed::<C>(e.to_string()))?;
    let Ok(bytes) = context.files.read_to_vec(&file_id, &key) else {
        return Ok(Err(Refusal::DamagedImage));
    };
    Ok(decode_ink(&bytes).map_err(|_| Refusal::DamagedImage))
}
