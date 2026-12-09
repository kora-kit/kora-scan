use std::collections::HashMap;

use brick_engine::files::FileKey;
use brick_engine::sql::{Connection, params};
use brick_engine::{Command, CommandError, JobContext, StorageError};
use brick_scan_imaging::{
    InkPoint, Look, RgbImage, RgbaImage, decode_ink, encode_ink, encode_jpeg, rasterize_ink, render_page, stamp,
};
use brick_scan_pdf::{PickedPage, assemble};
use uuid::Uuid;

use super::combine::{Built, copy_original, store_all};
use super::context::ScanContext;
use super::document::{Document, DocumentKind, NewPage, Page, document_title, read_document, read_pages};
use super::export::{PRODUCER, pdf_bytes};
use super::files::{ORIGINAL_IMAGE, insert_file, insert_unclaimed, remove_files};
use super::now;
use super::page::load_original;
use super::pdf_import::{refusal_for, store_pdfs};
use super::refusal::{Outcome, Refusal};
use crate::pdf::{Paper, PdfBuilder};

pub const MAX_PLACEMENTS: usize = 50;
pub const MIN_SIGNATURE_WIDTH: f64 = 0.05;
const SIGNATURE_DRAWING: &str = "signature_drawing";
const INK_SCALE: f32 = 3.0;
const SIGNED_QUALITY: u8 = 92;

type SizedPage = (NewPage, (u32, u32));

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
    pub left: f64,
    pub top: f64,
    pub width: f64,
}

pub struct SaveSignature {
    pub strokes: Vec<Vec<InkPoint>>,
    pub stroke_width: f32,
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
    let ink = match rasterize(&command.strokes, command.stroke_width) {
        Ok(ink) => ink,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let bytes = encode_ink(&ink).map_err(|e| CommandError::failed::<SaveSignature>(e.to_string()))?;
    store_signature::<SaveSignature>(context, &bytes, ink.width(), ink.height()).map(Ok)
}

fn rasterize(strokes: &[Vec<InkPoint>], stroke_width: f32) -> Outcome<RgbaImage> {
    match rasterize_ink(strokes, stroke_width, INK_SCALE) {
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
    rasterize(&drawing.strokes, drawing.stroke_width)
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
    let mut inks: HashMap<Option<String>, RgbaImage> = HashMap::new();
    if let Some(drawing) = &command.drawing {
        match drawn_ink(drawing) {
            Ok(ink) => inks.insert(None, ink),
            Err(refusal) => return Ok(Err(refusal)),
        };
    }
    for placement in &command.placements {
        let Some(id) = &placement.signature_id else {
            continue;
        };
        if !inks.contains_key(&placement.signature_id) {
            match load_ink::<PlaceSignatures>(context, id)? {
                Ok(ink) => inks.insert(placement.signature_id.clone(), ink),
                Err(refusal) => return Ok(Err(refusal)),
            };
        }
    }
    let mut copied = Vec::new();
    let signing = Signing {
        context,
        job: &command.job,
        by_page: &by_page,
        inks: &inks,
    };
    if pages.iter().any(|page| page.source_page.is_some()) {
        return signing.pdf(&document, &pages, title);
    }
    let result = signing.pages(&pages, &mut copied);
    let time = now();
    let stored = match result {
        Ok(Ok(new_pages)) => {
            let built = Built {
                document: Document {
                    id: Uuid::now_v7().to_string(),
                    folder_id: document.folder_id,
                    title,
                    kind: DocumentKind::Scanned,
                    page_count: u32::try_from(new_pages.len()).unwrap_or(u32::MAX),
                    created_at: time,
                    changed_at: time,
                },
                pages: new_pages,
            };
            store_all::<PlaceSignatures>(context, std::slice::from_ref(&built))
                .map(|outcome| outcome.map(|()| built.document))
        }
        Ok(Err(refusal)) => Ok(Err(refusal)),
        Err(error) => Err(error),
    };
    if !matches!(stored, Ok(Ok(_))) {
        remove_files(context, &copied)?;
    }
    stored
}

struct Signing<'a> {
    context: &'a ScanContext,
    job: &'a JobContext,
    by_page: &'a HashMap<&'a str, Vec<&'a Placement>>,
    inks: &'a HashMap<Option<String>, RgbaImage>,
}

impl Signing<'_> {
    fn pages(&self, pages: &[Page], copied: &mut Vec<String>) -> Result<Outcome<Vec<SizedPage>>, CommandError> {
        let total = u64::try_from(pages.len()).unwrap_or(u64::MAX);
        let mut made = Vec::with_capacity(pages.len());
        for (done, page) in (0_u64..).zip(pages) {
            self.job.advance::<PlaceSignatures>(done, Some(total))?;
            let next = match self.by_page.get(page.id.as_str()) {
                Some(placements) => self.signed(page, placements, copied)?,
                None => match copy_original::<PlaceSignatures>(self.context, &page.id, copied)? {
                    Some(file_id) => Ok((
                        NewPage {
                            file_id,
                            corners: page.corners,
                            look: page.look,
                            quarter_turns: page.quarter_turns,
                            page_size: page.page_size,
                        },
                        (page.width, page.height),
                    )),
                    None => Err(Refusal::ImageNotFound),
                },
            };
            match next {
                Ok(next) => made.push(next),
                Err(refusal) => return Ok(Err(refusal)),
            }
        }
        self.job.advance::<PlaceSignatures>(total, Some(total))?;
        Ok(Ok(made))
    }

    fn signed(
        &self,
        page: &Page,
        placements: &[&Placement],
        copied: &mut Vec<String>,
    ) -> Result<Outcome<SizedPage>, CommandError> {
        let sheet = match self.sheet(page, placements)? {
            Ok(sheet) => sheet,
            Err(refusal) => return Ok(Err(refusal)),
        };
        let bytes =
            encode_jpeg(&sheet, SIGNED_QUALITY).map_err(|e| CommandError::failed::<PlaceSignatures>(e.to_string()))?;
        let file_id = Uuid::now_v7().to_string();
        let seal = self
            .context
            .files
            .write_bytes(&file_id, &bytes)
            .map_err(|e| CommandError::failed::<PlaceSignatures>(e.to_string()))?;
        copied.push(file_id.clone());
        self.context.store.command::<PlaceSignatures, _>(|store| {
            insert_unclaimed(store.connection(), &file_id, ORIGINAL_IMAGE, &seal, now())
        })?;
        Ok(Ok((
            NewPage {
                file_id,
                corners: None,
                look: Look::Original,
                quarter_turns: 0,
                page_size: None,
            },
            (sheet.width(), sheet.height()),
        )))
    }

    fn sheet(&self, page: &Page, placements: &[&Placement]) -> Result<Outcome<RgbImage>, CommandError> {
        let original = match load_original::<PlaceSignatures>(self.context, &page.id)? {
            Ok((_, original)) => original,
            Err(refusal) => return Ok(Err(refusal)),
        };
        let Ok(mut sheet) = render_page(
            &original,
            page.corners.as_ref(),
            page.look,
            page.quarter_turns,
            page.page_size,
        ) else {
            return Ok(Err(Refusal::InvalidCorners));
        };
        for placement in placements {
            let Some(ink) = self.inks.get(&placement.signature_id) else {
                return Ok(Err(Refusal::SignatureNotFound));
            };
            let Some((left, top, width, height)) = box_on(placement, ink, sheet.width(), sheet.height()) else {
                return Ok(Err(Refusal::SignatureOutOfBounds));
            };
            stamp(&mut sheet, ink, left, top, width, height);
        }
        Ok(Ok(sheet))
    }

    fn pdf(&self, document: &Document, pages: &[Page], title: String) -> Result<Outcome<Document>, CommandError> {
        let whole = match pdf_bytes::<PlaceSignatures>(self.context, document, pages, Paper::FitImage, |_| Ok(()))? {
            Ok(whole) => whole,
            Err(refusal) => return Ok(Err(refusal)),
        };
        let total = u64::try_from(pages.len()).unwrap_or(u64::MAX);
        let mut builder = PdfBuilder::new(Paper::FitImage);
        let mut picks = Vec::with_capacity(pages.len());
        let mut signed = 0;
        for (done, (index, page)) in (0_u64..).zip(pages.iter().enumerate()) {
            self.job.advance::<PlaceSignatures>(done, Some(total))?;
            let Some(placements) = self.by_page.get(page.id.as_str()) else {
                picks.push(PickedPage {
                    source: 0,
                    index,
                    quarter_turns: 0,
                });
                continue;
            };
            let sheet = match self.sheet(page, placements)? {
                Ok(sheet) => sheet,
                Err(refusal) => return Ok(Err(refusal)),
            };
            let jpeg = encode_jpeg(&sheet, SIGNED_QUALITY)
                .map_err(|e| CommandError::failed::<PlaceSignatures>(e.to_string()))?;
            builder.add_jpeg_page(&jpeg, sheet.width(), sheet.height(), None);
            picks.push(PickedPage {
                source: 1,
                index: signed,
                quarter_turns: 0,
            });
            signed += 1;
        }
        let sheets = builder.finish(&title, PRODUCER);
        let bytes = match assemble(&[&whole, &sheets], &picks) {
            Ok(bytes) => bytes,
            Err(error) => return Ok(Err(refusal_for(error))),
        };
        self.job.advance::<PlaceSignatures>(total, Some(total))?;
        Ok(
            store_pdfs::<PlaceSignatures>(self.context, vec![(document.folder_id.clone(), title, bytes)])?
                .map(|mut stored| stored.remove(0)),
        )
    }
}

fn box_on(placement: &Placement, ink: &RgbaImage, page_width: u32, page_height: u32) -> Option<(u32, u32, u32, u32)> {
    let Placement { left, top, width, .. } = *placement;
    if ![left, top, width].iter().all(|v| v.is_finite()) || width < MIN_SIGNATURE_WIDTH || left < 0.0 || top < 0.0 {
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
