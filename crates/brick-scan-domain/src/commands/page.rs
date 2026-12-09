use std::collections::HashSet;

use brick_engine::files::FileKey;
use brick_engine::sql::{Connection, OptionalExtension, params};
use brick_engine::{Command, CommandError, StorageError};
use brick_scan_imaging::{
    Finish, FoundCode, Look, PageSize, Point, Quad, Retouch, RgbImage, decode, detect_page, draw_strokes, encode_jpeg,
    find_codes, fit_within,
};

use super::card::{read_card, render_whole};
use super::context::ScanContext;
use super::document::{MAX_PAGES, NewPage, Page, insert_page, read_pages};
use super::files::remove_files;
use super::finish::refit_trim;
use super::flatten::refresh_surface;
use super::markup::shown_marks;
use super::now;
use super::pdf_import::{PDF_PAGE_SIDE, refusal_for};
use super::refusal::{Outcome, Refusal};
use super::render_cache::{Lookup, kept_side, lookup, remember, shrink};
use super::rows::{corner_values, corners_at, finish_at, look_from_name, look_name, size_from_name, size_name};
use super::text::{forget_lost_text, forget_page_text};
use super::titles::page_count_follower;

pub const MAX_PREVIEW_SIDE: u32 = 4096;
const PREVIEW_QUALITY: u8 = 85;

pub struct SetCorners {
    pub page_id: String,
    pub corners: Option<Quad>,
}

impl Command for SetCorners {
    const NAME: &'static str = "scan.page.rectify";
    type Output = Outcome<Page>;
}

pub struct SetLook {
    pub page_id: String,
    pub look: Look,
}

impl Command for SetLook {
    const NAME: &'static str = "scan.page.set_look";
    type Output = Outcome<Page>;
}

pub struct SetPageSize {
    pub page_id: String,
    pub size: Option<PageSize>,
}

impl Command for SetPageSize {
    const NAME: &'static str = "scan.page.set_size";
    type Output = Outcome<Page>;
}

pub struct SplitFacingPages {
    pub page_id: String,
    pub split_at: f64,
    pub right_first: bool,
}

impl Command for SplitFacingPages {
    const NAME: &'static str = "scan.page.split_facing";
    type Output = Outcome<Vec<Page>>;
}

pub const MIN_SPLIT_AT: f64 = 0.05;

pub struct ReadCodes {
    pub page_id: String,
}

impl Command for ReadCodes {
    const NAME: &'static str = "scan.page.read_codes";
    type Output = Outcome<Vec<FoundCode>>;
}

pub struct RotatePage {
    pub page_id: String,
    pub quarter_turns: u8,
}

impl Command for RotatePage {
    const NAME: &'static str = "scan.page.rotate";
    type Output = Outcome<Page>;
}

pub struct RotatePages {
    pub document_id: String,
    pub page_ids: Vec<String>,
    pub quarter_turns: u8,
}

impl Command for RotatePages {
    const NAME: &'static str = "scan.page.rotate_many";
    type Output = Outcome<Vec<Page>>;
}

pub struct ReorderPages {
    pub document_id: String,
    pub page_ids: Vec<String>,
}

impl Command for ReorderPages {
    const NAME: &'static str = "scan.page.reorder";
    type Output = Outcome<Vec<Page>>;
}

pub struct DeletePage {
    pub document_id: String,
    pub page_id: String,
}

impl Command for DeletePage {
    const NAME: &'static str = "scan.page.delete";
    type Output = Outcome<Vec<Page>>;
}

pub struct RenderPage {
    pub page_id: String,
    pub max_side: u32,
    pub markings: bool,
    pub trimmed: bool,
}

impl Command for RenderPage {
    const NAME: &'static str = "scan.page.render";
    type Output = Outcome<Vec<u8>>;
}

pub struct RenderOriginal {
    pub page_id: String,
    pub max_side: u32,
}

impl Command for RenderOriginal {
    const NAME: &'static str = "scan.page.render_original";
    type Output = Outcome<Vec<u8>>;
}

pub struct DetectEdges {
    pub page_id: String,
}

impl Command for DetectEdges {
    const NAME: &'static str = "scan.page.detect_edges";
    type Output = Outcome<Option<Quad>>;
}

pub(super) struct StoredPage {
    pub(super) document_id: String,
    pub(super) page: Page,
    original: Option<(String, Vec<u8>)>,
    source_pdf: Option<(String, Vec<u8>)>,
}

pub(super) fn read_page(connection: &Connection, page_id: &str) -> Result<Option<StoredPage>, StorageError> {
    let stored = read_page_row(connection, page_id)?;
    let Some(mut stored) = stored else {
        return Ok(None);
    };
    stored.page.card = read_card(connection, page_id)?;
    Ok(Some(stored))
}

fn read_page_row(connection: &Connection, page_id: &str) -> Result<Option<StoredPage>, StorageError> {
    Ok(connection
        .query_row(
            "SELECT p.document_id, p.id, p.position, p.width, p.height, p.look, p.quarter_turns, \
             p.top_left_x, p.top_left_y, p.top_right_x, p.top_right_y, \
             p.bottom_right_x, p.bottom_right_y, p.bottom_left_x, p.bottom_left_y, \
             f.id, f.file_key, p.source_page_index, s.id, s.file_key, p.page_size, \
             EXISTS (SELECT 1 FROM scan_page_retouch r WHERE r.page_id = p.id AND r.erase_strokes IS NOT NULL) \
             , EXISTS (SELECT 1 FROM scan_page_retouch r WHERE r.page_id = p.id AND r.flatten = 1), \
             p.brightness, p.contrast, t.x, t.y, t.width, t.height \
             FROM scan_pages p LEFT JOIN scan_files f ON f.id = p.original_file_id \
             LEFT JOIN scan_page_trims t ON t.page_id = p.id \
             JOIN scan_documents d ON d.id = p.document_id \
             LEFT JOIN scan_files s ON s.id = d.source_pdf_file_id \
             WHERE p.id = ?1 AND p.state = 'live';",
            params![page_id],
            |row| {
                let look: String = row.get(5)?;
                let file_id: Option<String> = row.get(15)?;
                let file_key: Option<Vec<u8>> = row.get(16)?;
                let source_id: Option<String> = row.get(18)?;
                let source_key: Option<Vec<u8>> = row.get(19)?;
                Ok(StoredPage {
                    document_id: row.get(0)?,
                    page: Page {
                        id: row.get(1)?,
                        position: row.get(2)?,
                        width: row.get(3)?,
                        height: row.get(4)?,
                        look: look_from_name(&look).unwrap_or(Look::Original),
                        quarter_turns: row.get(6)?,
                        corners: corners_at(row, 7)?,
                        source_page: row.get(17)?,
                        page_size: row.get::<_, Option<String>>(20)?.as_deref().and_then(size_from_name),
                        card: None,
                        erased: row.get(21)?,
                        flattened: row.get(22)?,
                        finish: finish_at(row, 23)?,
                    },
                    original: file_id.zip(file_key),
                    source_pdf: source_id.zip(source_key),
                })
            },
        )
        .optional()?)
}

pub(super) fn touch(connection: &Connection, document_id: &str) -> Result<(), StorageError> {
    connection.execute(
        "UPDATE scan_documents SET changed_at = ?2 WHERE id = ?1;",
        params![document_id, now()],
    )?;
    Ok(())
}

pub(super) fn change_page<C: Command<Output = Outcome<Page>>>(
    context: &ScanContext,
    page_id: &str,
    change: impl FnOnce(&Connection, &Page) -> Result<Outcome<()>, StorageError>,
) -> Result<Outcome<Page>, CommandError> {
    context.store.command::<C, _>(|store| {
        store.transaction(|tx| {
            let Some(stored) = read_page(tx, page_id)? else {
                return Ok(Err(Refusal::PageNotFound));
            };
            if let Err(refusal) = change(tx, &stored.page)? {
                return Ok(Err(refusal));
            }
            touch(tx, &stored.document_id)?;
            Ok(read_page(tx, page_id)?.map(|s| s.page).ok_or(Refusal::PageNotFound))
        })
    })
}

pub(super) fn set_corners(context: &ScanContext, command: SetCorners) -> Result<Outcome<Page>, CommandError> {
    let changed = recorner(context, &command)?;
    match changed {
        Ok(page) if page.flattened => {
            refresh_surface::<SetCorners>(context, &page.id)?;
            let again = context
                .store
                .command::<SetCorners, _>(|store| read_page(store.connection(), &page.id))?;
            Ok(again.map(|stored| stored.page).ok_or(Refusal::PageNotFound))
        }
        other => Ok(other),
    }
}

fn recorner(context: &ScanContext, command: &SetCorners) -> Result<Outcome<Page>, CommandError> {
    change_page::<SetCorners>(context, &command.page_id, |tx, page| {
        if page.source_page.is_some() {
            return Ok(Err(Refusal::ImportedPdfPage));
        }
        if command
            .corners
            .is_some_and(|corners| corners.validate(page.width, page.height).is_err())
        {
            return Ok(Err(Refusal::InvalidCorners));
        }
        let [a, b, c, d, e, f, g, h] = corner_values(command.corners);
        tx.execute(
            "UPDATE scan_pages SET top_left_x = ?2, top_left_y = ?3, top_right_x = ?4, top_right_y = ?5, \
             bottom_right_x = ?6, bottom_right_y = ?7, bottom_left_x = ?8, bottom_left_y = ?9 WHERE id = ?1;",
            params![page.id, a, b, c, d, e, f, g, h],
        )?;
        refit_trim(tx, page, command.corners.as_ref())?;
        forget_page_text(tx, &page.id)?;
        Ok(Ok(()))
    })
}

pub(super) fn set_look(context: &ScanContext, command: SetLook) -> Result<Outcome<Page>, CommandError> {
    change_page::<SetLook>(context, &command.page_id, |tx, page| {
        if page.source_page.is_some() {
            return Ok(Err(Refusal::ImportedPdfPage));
        }
        tx.execute(
            "UPDATE scan_pages SET look = ?2 WHERE id = ?1;",
            params![page.id, look_name(command.look)],
        )?;
        Ok(Ok(()))
    })
}

pub(super) fn set_page_size(context: &ScanContext, command: SetPageSize) -> Result<Outcome<Page>, CommandError> {
    change_page::<SetPageSize>(context, &command.page_id, |tx, page| {
        if page.source_page.is_some() {
            return Ok(Err(Refusal::ImportedPdfPage));
        }
        if page.card.is_some() {
            return Ok(Err(Refusal::CardSheet));
        }
        tx.execute(
            "UPDATE scan_pages SET page_size = ?2 WHERE id = ?1;",
            params![page.id, command.size.map(size_name)],
        )?;
        Ok(Ok(()))
    })
}

pub(super) fn rotate_page(context: &ScanContext, command: RotatePage) -> Result<Outcome<Page>, CommandError> {
    change_page::<RotatePage>(context, &command.page_id, |tx, page| {
        let turns = (page.quarter_turns + command.quarter_turns % 4) % 4;
        tx.execute(
            "UPDATE scan_pages SET quarter_turns = ?2 WHERE id = ?1;",
            params![page.id, turns],
        )?;
        Ok(Ok(()))
    })
}

pub(super) fn rotate_pages(context: &ScanContext, command: RotatePages) -> Result<Outcome<Vec<Page>>, CommandError> {
    if command.page_ids.len() > MAX_PAGES {
        return Err(CommandError::invalid::<RotatePages>("too many pages"));
    }
    context.store.command::<RotatePages, _>(|store| {
        store.transaction(|tx| {
            if !document_known(tx, &command.document_id)? {
                return Ok(Err(Refusal::DocumentNotFound));
            }
            let pages = read_pages(tx, &command.document_id)?;
            let unique: HashSet<&String> = command.page_ids.iter().collect();
            let chosen: Vec<&Page> = pages.iter().filter(|p| unique.contains(&p.id)).collect();
            if chosen.len() != unique.len() {
                return Ok(Err(Refusal::PageNotFound));
            }
            for page in chosen {
                let turns = (page.quarter_turns + command.quarter_turns % 4) % 4;
                tx.execute(
                    "UPDATE scan_pages SET quarter_turns = ?2 WHERE id = ?1;",
                    params![page.id, turns],
                )?;
            }
            touch(tx, &command.document_id)?;
            Ok(Ok(read_pages(tx, &command.document_id)?))
        })
    })
}

pub(super) fn place_pages(connection: &Connection, document_id: &str, order: &[String]) -> Result<(), StorageError> {
    connection.execute(
        "UPDATE scan_pages SET position = -1 - position WHERE document_id = ?1;",
        params![document_id],
    )?;
    for (position, page_id) in order.iter().enumerate() {
        connection.execute(
            "UPDATE scan_pages SET position = ?3 WHERE id = ?1 AND document_id = ?2;",
            params![page_id, document_id, i64::try_from(position).unwrap_or(i64::MAX)],
        )?;
    }
    touch(connection, document_id)
}

fn document_known(connection: &Connection, document_id: &str) -> Result<bool, StorageError> {
    Ok(super::document::read_document(connection, document_id)?.is_some())
}

pub(super) fn reorder_pages(context: &ScanContext, command: ReorderPages) -> Result<Outcome<Vec<Page>>, CommandError> {
    context.store.command::<ReorderPages, _>(|store| {
        store.transaction(|tx| {
            if !document_known(tx, &command.document_id)? {
                return Ok(Err(Refusal::DocumentNotFound));
            }
            let current: HashSet<String> = read_pages(tx, &command.document_id)?
                .into_iter()
                .map(|p| p.id)
                .collect();
            let proposed: HashSet<String> = command.page_ids.iter().cloned().collect();
            if proposed.len() != command.page_ids.len() || proposed != current {
                return Ok(Err(Refusal::NotAPermutation));
            }
            place_pages(tx, &command.document_id, &command.page_ids)?;
            Ok(Ok(read_pages(tx, &command.document_id)?))
        })
    })
}

pub(super) fn delete_page(context: &ScanContext, command: DeletePage) -> Result<Outcome<Vec<Page>>, CommandError> {
    let follower = page_count_follower::<DeletePage>(context)?;
    let outcome = context.store.command::<DeletePage, _>(|store| {
        store.transaction(|tx| {
            if !document_known(tx, &command.document_id)? {
                return Ok(Err(Refusal::DocumentNotFound));
            }
            let pages = read_pages(tx, &command.document_id)?;
            let before = pages.len();
            if !pages.iter().any(|p| p.id == command.page_id) {
                return Ok(Err(Refusal::PageNotFound));
            }
            if pages.len() == 1 {
                return Ok(Err(Refusal::LastPage));
            }
            let mut statement = tx.prepare(
                "SELECT original_file_id FROM scan_pages WHERE id = ?1 \
                 UNION SELECT rendered_file_id FROM scan_pages WHERE id = ?1 \
                 UNION SELECT thumbnail_file_id FROM scan_pages WHERE id = ?1 \
                 UNION SELECT back_file_id FROM scan_card_sheets WHERE page_id = ?1;",
            )?;
            let files = statement
                .query_map(params![command.page_id], |row| row.get::<_, Option<String>>(0))?
                .collect::<Result<Vec<_>, _>>()?
                .into_iter()
                .flatten()
                .collect::<Vec<_>>();
            tx.execute("DELETE FROM scan_pages WHERE id = ?1;", params![command.page_id])?;
            forget_lost_text(tx)?;
            let files = orphan_unused(tx, files)?;
            let order: Vec<String> = pages
                .into_iter()
                .map(|p| p.id)
                .filter(|id| *id != command.page_id)
                .collect();
            place_pages(tx, &command.document_id, &order)?;
            tx.execute(
                "UPDATE scan_documents SET page_count = ?2 WHERE id = ?1;",
                params![command.document_id, i64::try_from(order.len()).unwrap_or(i64::MAX)],
            )?;
            follower.follow(tx, &command.document_id, before, order.len())?;
            Ok(Ok((files, read_pages(tx, &command.document_id)?)))
        })
    })?;
    match outcome {
        Ok((files, pages)) => {
            remove_files(context, &files)?;
            Ok(Ok(pages))
        }
        Err(refusal) => Ok(Err(refusal)),
    }
}

pub(super) fn load_original<C: Command>(
    context: &ScanContext,
    page_id: &str,
) -> Result<Outcome<(Page, RgbImage)>, CommandError> {
    let stored = context
        .store
        .command::<C, _>(|store| read_page(store.connection(), page_id))?;
    let Some(stored) = stored else {
        return Ok(Err(Refusal::PageNotFound));
    };
    if let (Some(index), Some((file_id, key))) = (stored.page.source_page, &stored.source_pdf) {
        let Some(bytes) = read_file::<C>(context, file_id, key)? else {
            return Ok(Err(Refusal::DamagedPdf));
        };
        return Ok(render_pdf_page(&bytes, index, PDF_PAGE_SIDE).map(|image| (stored.page, image)));
    }
    let Some((file_id, key)) = stored.original else {
        return Ok(Err(Refusal::ImageNotFound));
    };
    let Some(bytes) = read_file::<C>(context, &file_id, &key)? else {
        return Ok(Err(Refusal::DamagedImage));
    };
    let Ok(original) = decode(&bytes) else {
        return Ok(Err(Refusal::DamagedImage));
    };
    Ok(Ok((stored.page, original)))
}

fn read_file<C: Command>(context: &ScanContext, file_id: &str, key: &[u8]) -> Result<Option<Vec<u8>>, CommandError> {
    let key = FileKey::from_bytes(key).map_err(|error| CommandError::failed::<C>(error.to_string()))?;
    Ok(context.files.read_to_vec(file_id, &key).ok())
}

pub(super) fn render_pdf_page(bytes: &[u8], index: u32, side: u32) -> Outcome<RgbImage> {
    let index = usize::try_from(index).map_err(|_| Refusal::DamagedPdf)?;
    brick_scan_pdf::render_page(bytes, index, side).map_err(refusal_for)
}

pub(super) fn preview<C: Command>(image: &RgbImage, max_side: u32) -> Result<Vec<u8>, CommandError> {
    let side = max_side.clamp(1, MAX_PREVIEW_SIDE);
    encode_jpeg(&fit_within(image, side), PREVIEW_QUALITY).map_err(|error| CommandError::failed::<C>(error.to_string()))
}

pub(super) fn render(context: &ScanContext, command: RenderPage) -> Result<Outcome<Vec<u8>>, CommandError> {
    let side = command.max_side.clamp(1, MAX_PREVIEW_SIDE);
    let Some(kept_side) = kept_side(side).filter(|_| command.markings && command.trimmed) else {
        return render_fresh(context, &command);
    };
    let stamp = match lookup::<RenderPage>(context, &command.page_id, kept_side)? {
        Lookup::Hit(jpeg) => return Ok(Ok(shrink(jpeg, side))),
        Lookup::Miss(stamp) => stamp,
    };
    let whole = RenderPage {
        page_id: command.page_id,
        max_side: kept_side,
        markings: true,
        trimmed: true,
    };
    let rendered = render_fresh(context, &whole)?;
    if let Ok(jpeg) = &rendered {
        remember::<RenderPage>(context, &whole.page_id, kept_side, stamp, jpeg);
    }
    Ok(rendered.map(|jpeg| shrink(jpeg, side)))
}

fn render_fresh(context: &ScanContext, command: &RenderPage) -> Result<Outcome<Vec<u8>>, CommandError> {
    let (page, original) = match load_original::<RenderPage>(context, &command.page_id)? {
        Ok(loaded) => loaded,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let finish = if command.trimmed {
        page.finish
    } else {
        Finish {
            trim: None,
            ..page.finish
        }
    };
    let rendered = match render_whole::<RenderPage>(context, &page, &original, page.look, page.quarter_turns, finish)? {
        Ok(rendered) => rendered,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let mut rendered = fit_within(&rendered, command.max_side.clamp(1, MAX_PREVIEW_SIDE));
    if command.markings {
        let marks = context
            .store
            .command::<RenderPage, _>(|store| shown_marks(store.connection(), &page.id, page.quarter_turns))?;
        draw_strokes(&mut rendered, &marks.strokes);
    }
    Ok(Ok(preview::<RenderPage>(&rendered, command.max_side)?))
}

pub(super) fn render_original(
    context: &ScanContext,
    command: RenderOriginal,
) -> Result<Outcome<Vec<u8>>, CommandError> {
    match load_original::<RenderOriginal>(context, &command.page_id)? {
        Ok((_, original)) => Ok(Ok(preview::<RenderOriginal>(&original, command.max_side)?)),
        Err(refusal) => Ok(Err(refusal)),
    }
}

pub(super) fn detect_edges(context: &ScanContext, command: DetectEdges) -> Result<Outcome<Option<Quad>>, CommandError> {
    Ok(load_original::<DetectEdges>(context, &command.page_id)?.map(|(_, original)| detect_page(&original)))
}

pub(super) fn orphan_unused(connection: &Connection, files: Vec<String>) -> Result<Vec<String>, StorageError> {
    let mut orphaned = Vec::with_capacity(files.len());
    for id in files {
        let changed = connection.execute(
            "UPDATE scan_files SET state = 'orphaned' WHERE id = ?1 AND NOT EXISTS (SELECT 1 FROM scan_pages \
             WHERE original_file_id = ?1 OR rendered_file_id = ?1 OR thumbnail_file_id = ?1) \
             AND NOT EXISTS (SELECT 1 FROM scan_card_sheets WHERE back_file_id = ?1);",
            params![id],
        )?;
        if changed > 0 {
            orphaned.push(id);
        }
    }
    Ok(orphaned)
}

pub(super) fn split_facing_pages(
    context: &ScanContext,
    command: SplitFacingPages,
) -> Result<Outcome<Vec<Page>>, CommandError> {
    if !command.split_at.is_finite() || !(MIN_SPLIT_AT..=1.0 - MIN_SPLIT_AT).contains(&command.split_at) {
        return Ok(Err(Refusal::InvalidCorners));
    }
    let follower = page_count_follower::<SplitFacingPages>(context)?;
    context.store.command::<SplitFacingPages, _>(|store| {
        store.transaction(|tx| {
            let Some(stored) = read_page(tx, &command.page_id)? else {
                return Ok(Err(Refusal::PageNotFound));
            };
            let page = stored.page;
            let Some((file_id, _)) = stored.original else {
                return Ok(Err(Refusal::ImportedPdfPage));
            };
            if page.card.is_some() {
                return Ok(Err(Refusal::CardSheet));
            }
            let pages = read_pages(tx, &stored.document_id)?;
            if pages.len() >= MAX_PAGES {
                return Ok(Err(Refusal::TooManyPages));
            }
            let quad = page
                .corners
                .unwrap_or_else(|| Quad::full_image(page.width, page.height));
            let halves = facing_halves(&quad, page.quarter_turns, command.split_at);
            if halves
                .iter()
                .any(|half| half.validate(page.width, page.height).is_err())
            {
                return Ok(Err(Refusal::InvalidCorners));
            }
            let end = pages.len();
            let mut made = Vec::with_capacity(2);
            for (offset, half) in halves.into_iter().enumerate() {
                let new = NewPage {
                    file_id: file_id.clone(),
                    corners: Some(half),
                    look: page.look,
                    quarter_turns: page.quarter_turns,
                    page_size: page.page_size,
                    card: None,
                    retouch: Retouch::default(),
                    finish: Finish {
                        adjustments: page.finish.adjustments,
                        trim: None,
                    },
                };
                made.push(insert_page(
                    tx,
                    &stored.document_id,
                    end + offset,
                    &new,
                    (page.width, page.height),
                )?);
            }
            if command.right_first {
                made.reverse();
            }
            tx.execute("DELETE FROM scan_pages WHERE id = ?1;", params![page.id])?;
            let order: Vec<String> = pages
                .iter()
                .flat_map(|p| {
                    if p.id == page.id {
                        made.clone()
                    } else {
                        vec![p.id.clone()]
                    }
                })
                .collect();
            place_pages(tx, &stored.document_id, &order)?;
            tx.execute(
                "UPDATE scan_documents SET page_count = ?2 WHERE id = ?1;",
                params![stored.document_id, i64::try_from(order.len()).unwrap_or(i64::MAX)],
            )?;
            follower.follow(tx, &stored.document_id, pages.len(), order.len())?;
            Ok(Ok(read_pages(tx, &stored.document_id)?))
        })
    })
}

fn facing_halves(quad: &Quad, quarter_turns: u8, split_at: f64) -> [Quad; 2] {
    let turns = usize::from(quarter_turns % 4);
    let original = quad.corners();
    let shown: [Point; 4] = std::array::from_fn(|i| original[(i + 4 - turns) % 4]);
    let [top_left, top_right, bottom_right, bottom_left] = shown;
    let along =
        |from: Point, to: Point| Point::new(from.x + (to.x - from.x) * split_at, from.y + (to.y - from.y) * split_at);
    let (top, bottom) = (along(top_left, top_right), along(bottom_left, bottom_right));
    let unturn = |corners: [Point; 4]| {
        let [a, b, c, d]: [Point; 4] = std::array::from_fn(|j| corners[(j + turns) % 4]);
        Quad::new(a, b, c, d)
    };
    [
        unturn([top_left, top, bottom, bottom_left]),
        unturn([top, top_right, bottom_right, bottom]),
    ]
}

pub(super) fn read_codes(context: &ScanContext, command: &ReadCodes) -> Result<Outcome<Vec<FoundCode>>, CommandError> {
    let (page, original) = match load_original::<ReadCodes>(context, &command.page_id)? {
        Ok(loaded) => loaded,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let straight = match render_whole::<ReadCodes>(context, &page, &original, Look::Original, 0, Finish::default())? {
        Ok(straight) => straight,
        Err(refusal) => return Ok(Err(refusal)),
    };
    Ok(Ok(find_codes(&straight)))
}
