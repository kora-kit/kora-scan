use brick_engine::sql::{Connection, OptionalExtension, params};
use brick_engine::{Command, CommandError, StorageError};
use brick_scan_imaging::{EraseStroke, Finish, Look, Point, Retouch, Surface, erase_coverage};

use super::card::render_with;
use super::context::ScanContext;
use super::document::Page;
use super::flatten::{FLATTEN_ENGINE, surface_from, surface_text};
use super::markup::{MAX_STROKE_POINTS, points_from, points_text, shown_point, stored_point};
use super::page::{change_page, load_original, preview};
use super::refusal::{Outcome, Refusal};
use super::text::forget_page_text;

pub const MAX_ERASE_STROKES: usize = 200;
pub const MAX_ERASE_WIDTH: f64 = 0.5;
pub const MAX_ERASE_COVER: f64 = 0.5;

pub struct SetErase {
    pub page_id: String,
    pub strokes: Vec<EraseStroke>,
}

impl Command for SetErase {
    const NAME: &'static str = "scan.retouch.set_erase";
    type Output = Outcome<Page>;
}

pub struct GetErase {
    pub page_id: String,
}

impl Command for GetErase {
    const NAME: &'static str = "scan.retouch.get_erase";
    type Output = Outcome<Vec<EraseStroke>>;
}

pub struct PreviewErase {
    pub page_id: String,
    pub strokes: Vec<EraseStroke>,
    pub max_side: u32,
}

impl Command for PreviewErase {
    const NAME: &'static str = "scan.retouch.preview_erase";
    type Output = Outcome<Vec<u8>>;
}

fn turned(strokes: &[EraseStroke], turn: impl Fn(Point) -> Point) -> Vec<EraseStroke> {
    strokes
        .iter()
        .map(|stroke| EraseStroke {
            points: stroke
                .points
                .iter()
                .map(|(x, y)| turn(Point { x: *x, y: *y }))
                .map(|p| (p.x, p.y))
                .collect(),
            width: stroke.width,
        })
        .collect()
}

fn straight_size(page: &Page) -> (u32, u32) {
    let Some(quad) = &page.corners else {
        return (page.width, page.height);
    };
    let side = |a: Point, b: Point| (a.x - b.x).hypot(a.y - b.y);
    let across = side(quad.top_left, quad.top_right) + side(quad.bottom_left, quad.bottom_right);
    let down = side(quad.top_left, quad.bottom_left) + side(quad.top_right, quad.bottom_right);
    let pixels = |relative: f64, of: u32| ((relative / 2.0 * f64::from(of)).round().max(1.0)) as u32;
    (pixels(across, page.width), pixels(down, page.height))
}

pub(super) fn sound(strokes: &[EraseStroke]) -> bool {
    strokes.len() <= MAX_ERASE_STROKES
        && strokes.iter().all(|stroke| {
            stroke.width.is_finite()
                && stroke.width > 0.0
                && stroke.width <= MAX_ERASE_WIDTH
                && !stroke.points.is_empty()
                && stroke.points.len() <= MAX_STROKE_POINTS
                && stroke
                    .points
                    .iter()
                    .all(|(x, y)| (0.0..=1.0).contains(x) && (0.0..=1.0).contains(y))
        })
}

fn checked(page: &Page, shown: &[EraseStroke]) -> Outcome<Vec<EraseStroke>> {
    if page.source_page.is_some() {
        return Err(Refusal::ImportedPdfPage);
    }
    if page.card.is_some() {
        return Err(Refusal::CardSheet);
    }
    if !sound(shown) {
        return Err(Refusal::InvalidErase);
    }
    let stored = turned(shown, |p| stored_point(p, page.quarter_turns));
    let (width, height) = straight_size(page);
    if erase_coverage(&stored, width, height) > MAX_ERASE_COVER {
        return Err(Refusal::EraseTooLarge);
    }
    Ok(stored)
}

pub(super) fn strokes_text(strokes: &[EraseStroke]) -> Option<String> {
    if strokes.is_empty() {
        return None;
    }
    let parts: Vec<String> = strokes
        .iter()
        .map(|stroke| {
            let points: Vec<Point> = stroke.points.iter().map(|(x, y)| Point { x: *x, y: *y }).collect();
            format!("{};{}", stroke.width, points_text(&points))
        })
        .collect();
    Some(parts.join("|"))
}

fn strokes_from(text: &str) -> Vec<EraseStroke> {
    text.split('|')
        .filter_map(|part| {
            let (width, points) = part.split_once(';')?;
            Some(EraseStroke {
                width: width.parse().ok()?,
                points: points_from(points).into_iter().map(|p| (p.x, p.y)).collect(),
            })
        })
        .collect()
}

type StoredRetouch = (Option<String>, bool, Option<String>, Option<String>);

pub(super) fn stored_retouch(connection: &Connection, page_id: &str) -> Result<Retouch, StorageError> {
    let row: Option<StoredRetouch> = connection
        .query_row(
            "SELECT erase_strokes, flatten, flatten_surface, flatten_engine FROM scan_page_retouch WHERE page_id = ?1;",
            params![page_id],
            |row| Ok((row.get(0)?, row.get(1)?, row.get(2)?, row.get(3)?)),
        )
        .optional()?;
    let Some((strokes, flatten, surface, engine)) = row else {
        return Ok(Retouch::default());
    };
    Ok(Retouch {
        erase: strokes.as_deref().map(strokes_from).unwrap_or_default(),
        surface: surface
            .filter(|_| flatten && engine.as_deref() == Some(FLATTEN_ENGINE))
            .as_deref()
            .and_then(surface_from),
    })
}

pub(super) fn stored_erase(connection: &Connection, page_id: &str) -> Result<Vec<EraseStroke>, StorageError> {
    Ok(stored_retouch(connection, page_id)?.erase)
}

pub(super) fn store_erase(connection: &Connection, page_id: &str, stored: &[EraseStroke]) -> Result<(), StorageError> {
    connection.execute(
        "INSERT INTO scan_page_retouch (page_id, erase_strokes) VALUES (?1, ?2) \
         ON CONFLICT (page_id) DO UPDATE SET erase_strokes = excluded.erase_strokes;",
        params![page_id, strokes_text(stored)],
    )?;
    Ok(())
}

pub(super) fn store_surface(
    connection: &Connection,
    page_id: &str,
    surface: Option<&Surface>,
) -> Result<(), StorageError> {
    let text = surface.map(surface_text);
    connection.execute(
        "INSERT INTO scan_page_retouch (page_id, flatten, flatten_surface, flatten_engine) VALUES (?1, ?2, ?3, ?4) \
         ON CONFLICT (page_id) DO UPDATE SET flatten = excluded.flatten, \
         flatten_surface = excluded.flatten_surface, flatten_engine = excluded.flatten_engine;",
        params![page_id, text.is_some(), text, text.as_ref().map(|_| FLATTEN_ENGINE)],
    )?;
    Ok(())
}

pub(super) fn store_retouch(connection: &Connection, page_id: &str, retouch: &Retouch) -> Result<(), StorageError> {
    if !retouch.erase.is_empty() {
        store_erase(connection, page_id, &retouch.erase)?;
    }
    if retouch.surface.is_some() {
        store_surface(connection, page_id, retouch.surface.as_ref())?;
    }
    Ok(())
}

pub(super) fn set_erase(context: &ScanContext, command: &SetErase) -> Result<Outcome<Page>, CommandError> {
    change_page::<SetErase>(context, &command.page_id, |tx, page| {
        let stored = match checked(page, &command.strokes) {
            Ok(stored) => stored,
            Err(refusal) => return Ok(Err(refusal)),
        };
        store_erase(tx, &page.id, &stored)?;
        forget_page_text(tx, &page.id)?;
        Ok(Ok(()))
    })
}

pub(super) fn get_erase(context: &ScanContext, command: &GetErase) -> Result<Outcome<Vec<EraseStroke>>, CommandError> {
    context.store.command::<GetErase, _>(|store| {
        let connection = store.connection();
        let turns: Option<u8> = connection
            .query_row(
                "SELECT quarter_turns FROM scan_pages WHERE id = ?1 AND state = 'live';",
                params![command.page_id],
                |row| row.get(0),
            )
            .optional()?;
        let Some(turns) = turns else {
            return Ok(Err(Refusal::PageNotFound));
        };
        let stored = stored_erase(connection, &command.page_id)?;
        Ok(Ok(turned(&stored, |p| shown_point(p, turns))))
    })
}

pub(super) fn preview_erase(context: &ScanContext, command: &PreviewErase) -> Result<Outcome<Vec<u8>>, CommandError> {
    let (page, original) = match load_original::<PreviewErase>(context, &command.page_id)? {
        Ok(loaded) => loaded,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let stored = match checked(&page, &command.strokes) {
        Ok(stored) => stored,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let surface = context
        .store
        .command::<PreviewErase, _>(|store| stored_retouch(store.connection(), &page.id))?
        .surface;
    let retouch = Retouch { surface, erase: stored };
    let shown = render_with(
        &page,
        &original,
        Look::Original,
        page.quarter_turns,
        &retouch,
        &Finish::default(),
    );
    Ok(match shown {
        Ok(shown) => Ok(preview::<PreviewErase>(&shown, command.max_side)?),
        Err(refusal) => Err(refusal),
    })
}
