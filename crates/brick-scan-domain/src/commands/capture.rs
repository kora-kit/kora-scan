use brick_engine::files::FileKey;
use brick_engine::sql::{Connection, Error as SqlError, OptionalExtension, Row, params};
use brick_engine::{Command, CommandError, StorageError};
use brick_scan_imaging::{
    FoundCode, FrameHints, Quad, RgbImage, assess_frame, decode, detect_page, find_codes, find_outline,
};

use super::context::ScanContext;
use super::document::{Document, MAX_PAGES, NewPage, folder_exists, insert_page, read_document};
use super::files::{ORIGINAL_IMAGE, insert_file, remove_files};
use super::import::{KEPT_PREVIEW_SIDE, stage_original};
use super::now;
use super::page::preview;
use super::refusal::{Outcome, Refusal};
use super::rows::{corner_values, corners_at};
use super::titles::page_count_follower;

#[derive(Debug, Clone, PartialEq)]
pub struct PendingCapture {
    pub file_id: String,
    pub folder_id: Option<String>,
    pub width: u32,
    pub height: u32,
    pub detected: Option<Quad>,
    pub captured_at: i64,
}

pub struct AddCapture {
    pub path: String,
    pub folder_id: Option<String>,
    pub replacing: Option<String>,
}

impl Command for AddCapture {
    const NAME: &'static str = "scan.capture.add";
    type Output = Outcome<PendingCapture>;
}

pub struct PendingCaptures;

impl Command for PendingCaptures {
    const NAME: &'static str = "scan.capture.pending";
    type Output = Vec<PendingCapture>;
}

pub struct PreviewCapture {
    pub file_id: String,
    pub max_side: u32,
}

impl Command for PreviewCapture {
    const NAME: &'static str = "scan.capture.preview";
    type Output = Outcome<Vec<u8>>;
}

pub struct DiscardCaptures {
    pub file_ids: Vec<String>,
}

impl Command for DiscardCaptures {
    const NAME: &'static str = "scan.capture.discard";
    type Output = Outcome<()>;
}

pub struct RemoveCapture {
    pub file_id: String,
}

impl Command for RemoveCapture {
    const NAME: &'static str = "scan.capture.remove";
    type Output = Outcome<()>;
}

pub struct RestoreCapture {
    pub file_id: String,
}

impl Command for RestoreCapture {
    const NAME: &'static str = "scan.capture.restore";
    type Output = Outcome<()>;
}

pub struct FinaliseRemovedCaptures;

impl Command for FinaliseRemovedCaptures {
    const NAME: &'static str = "scan.capture.finalise_removed";
    type Output = ();
}

const LIVE: &str = "live";
const REMOVED: &str = "deleted_undoable";

pub(super) fn add_capture(context: &ScanContext, command: AddCapture) -> Result<Outcome<PendingCapture>, CommandError> {
    let mut staged = match stage_original::<AddCapture>(context, &command.path)? {
        Ok(staged) => staged,
        Err(refusal) => return Ok(Err(refusal)),
    };
    if let Some(jpeg) = staged.preview.take() {
        context.keep_capture_preview(&staged.file_id, jpeg);
    }
    let capture = PendingCapture {
        file_id: staged.file_id.clone(),
        folder_id: command.folder_id,
        width: staged.width,
        height: staged.height,
        detected: staged.detected,
        captured_at: now(),
    };
    let stored = context.store.command::<AddCapture, _>(|store| {
        store.transaction(|tx| {
            if let Some(folder_id) = &capture.folder_id
                && !folder_exists(tx, folder_id)?
            {
                return Ok(Err(Refusal::FolderNotFound));
            }
            let position = match &command.replacing {
                Some(old) => {
                    let Some(position) = position_of(tx, old)? else {
                        return Ok(Err(Refusal::ImageNotFound));
                    };
                    release_pending(tx, old)?;
                    position
                }
                None => {
                    if pending_count(tx)? >= MAX_PAGES {
                        return Ok(Err(Refusal::TooManyPages));
                    }
                    next_position(tx)?
                }
            };
            insert_file(
                tx,
                &capture.file_id,
                ORIGINAL_IMAGE,
                &staged.seal,
                "complete",
                capture.captured_at,
            )?;
            insert_pending(tx, &capture, position)?;
            Ok(Ok(()))
        })
    });
    match stored {
        Ok(Ok(())) => {}
        Ok(Err(refusal)) => {
            let _ = context.files.remove(&capture.file_id);
            return Ok(Err(refusal));
        }
        Err(error) => {
            let _ = context.files.remove(&capture.file_id);
            return Err(error);
        }
    }
    if let Some(old) = command.replacing {
        remove_files(context, &[old])?;
    }
    Ok(Ok(capture))
}

pub(super) fn pending_captures(context: &ScanContext) -> Result<Vec<PendingCapture>, CommandError> {
    context.store.command::<PendingCaptures, _>(|store| {
        let mut statement = store.connection().prepare(
            "SELECT file_id, folder_id, width, height, top_left_x, top_left_y, top_right_x, top_right_y, \
             bottom_right_x, bottom_right_y, bottom_left_x, bottom_left_y, captured_at \
             FROM scan_pending_captures WHERE state = 'live' ORDER BY position;",
        )?;
        let captures = statement.query_map([], pending_row)?.collect::<Result<Vec<_>, _>>()?;
        Ok(captures)
    })
}

pub struct ReadCaptureCodes {
    pub file_id: String,
}

impl Command for ReadCaptureCodes {
    const NAME: &'static str = "scan.capture.read_codes";
    type Output = Outcome<Vec<FoundCode>>;
}

pub(super) fn preview_capture(
    context: &ScanContext,
    command: PreviewCapture,
) -> Result<Outcome<Vec<u8>>, CommandError> {
    let keeps = command.max_side <= KEPT_PREVIEW_SIDE;
    if keeps
        && let Some(kept) = context.capture_preview(&command.file_id)
        && let Ok(image) = decode(&kept)
        && is_live::<PreviewCapture>(context, &command.file_id)?
    {
        if image.width().max(image.height()) <= command.max_side {
            return Ok(Ok(kept));
        }
        return Ok(Ok(preview::<PreviewCapture>(&image, command.max_side)?));
    }
    match load_capture::<PreviewCapture>(context, &command.file_id)? {
        Ok(image) => {
            if keeps && let Ok(kept) = preview::<PreviewCapture>(&image, KEPT_PREVIEW_SIDE) {
                context.keep_capture_preview(&command.file_id, kept);
            }
            Ok(Ok(preview::<PreviewCapture>(&image, command.max_side)?))
        }
        Err(refusal) => Ok(Err(refusal)),
    }
}

fn is_live<C: Command>(context: &ScanContext, file_id: &str) -> Result<bool, CommandError> {
    context.store.command::<C, _>(|store| {
        Ok(store.connection().query_row(
            "SELECT EXISTS (SELECT 1 FROM scan_pending_captures WHERE file_id = ?1 AND state = 'live');",
            params![file_id],
            |row| row.get(0),
        )?)
    })
}

pub(super) fn read_capture_codes(
    context: &ScanContext,
    command: &ReadCaptureCodes,
) -> Result<Outcome<Vec<FoundCode>>, CommandError> {
    Ok(load_capture::<ReadCaptureCodes>(context, &command.file_id)?.map(|image| find_codes(&image)))
}

fn load_capture<C: Command>(context: &ScanContext, file_id: &str) -> Result<Outcome<RgbImage>, CommandError> {
    let key = context.store.command::<C, _>(|store| {
        Ok(store
            .connection()
            .query_row(
                "SELECT f.file_key FROM scan_pending_captures p JOIN scan_files f ON f.id = p.file_id \
                 WHERE p.file_id = ?1 AND p.state = 'live';",
                params![file_id],
                |row| row.get::<_, Vec<u8>>(0),
            )
            .optional()?)
    })?;
    let Some(key) = key else {
        return Ok(Err(Refusal::ImageNotFound));
    };
    let key = FileKey::from_bytes(&key).map_err(|error| CommandError::failed::<C>(error.to_string()))?;
    let Ok(bytes) = context.files.read_to_vec(file_id, &key) else {
        return Ok(Err(Refusal::DamagedImage));
    };
    let Ok(image) = decode(&bytes) else {
        return Ok(Err(Refusal::DamagedImage));
    };
    Ok(Ok(image))
}

pub struct SetCaptureCorners {
    pub file_id: String,
    pub corners: Option<Quad>,
}

impl Command for SetCaptureCorners {
    const NAME: &'static str = "scan.capture.set_corners";
    type Output = Outcome<PendingCapture>;
}

pub struct DetectCaptureEdges {
    pub file_id: String,
}

impl Command for DetectCaptureEdges {
    const NAME: &'static str = "scan.capture.detect_edges";
    type Output = Outcome<Option<Quad>>;
}

pub(super) fn set_capture_corners(
    context: &ScanContext,
    command: &SetCaptureCorners,
) -> Result<Outcome<PendingCapture>, CommandError> {
    context.store.command::<SetCaptureCorners, _>(|store| {
        store.transaction(|tx| {
            let Some((width, height)) = pending_size(tx, &command.file_id)? else {
                return Ok(Err(Refusal::ImageNotFound));
            };
            if command
                .corners
                .is_some_and(|corners| corners.validate(width, height).is_err())
            {
                return Ok(Err(Refusal::InvalidCorners));
            }
            let [a, b, c, d, e, f, g, h] = corner_values(command.corners);
            tx.execute(
                "UPDATE scan_pending_captures SET top_left_x = ?2, top_left_y = ?3, top_right_x = ?4, \
                 top_right_y = ?5, bottom_right_x = ?6, bottom_right_y = ?7, bottom_left_x = ?8, bottom_left_y = ?9 \
                 WHERE file_id = ?1 AND state = 'live';",
                params![command.file_id, a, b, c, d, e, f, g, h],
            )?;
            let capture = tx
                .query_row(
                    "SELECT file_id, folder_id, width, height, top_left_x, top_left_y, top_right_x, top_right_y, \
                     bottom_right_x, bottom_right_y, bottom_left_x, bottom_left_y, captured_at \
                     FROM scan_pending_captures WHERE file_id = ?1 AND state = 'live';",
                    params![command.file_id],
                    pending_row,
                )
                .optional()?;
            Ok(capture.ok_or(Refusal::ImageNotFound))
        })
    })
}

pub(super) fn detect_capture_edges(
    context: &ScanContext,
    command: &DetectCaptureEdges,
) -> Result<Outcome<Option<Quad>>, CommandError> {
    Ok(load_capture::<DetectCaptureEdges>(context, &command.file_id)?.map(|image| detect_page(&image)))
}

fn pending_row(row: &Row<'_>) -> Result<PendingCapture, SqlError> {
    Ok(PendingCapture {
        file_id: row.get(0)?,
        folder_id: row.get(1)?,
        width: row.get(2)?,
        height: row.get(3)?,
        detected: corners_at(row, 4)?,
        captured_at: row.get(12)?,
    })
}

pub(super) fn discard_captures(context: &ScanContext, command: DiscardCaptures) -> Result<Outcome<()>, CommandError> {
    let released = context.store.command::<DiscardCaptures, _>(|store| {
        store.transaction(|tx| {
            for id in &command.file_ids {
                if position_of(tx, id)?.is_none() {
                    return Ok(Err(Refusal::ImageNotFound));
                }
            }
            for id in &command.file_ids {
                release_pending(tx, id)?;
            }
            Ok(Ok(()))
        })
    })?;
    if let Err(refusal) = released {
        return Ok(Err(refusal));
    }
    context.forget_capture_previews(&command.file_ids);
    remove_files(context, &command.file_ids)?;
    Ok(Ok(()))
}

pub(super) fn remove_capture(context: &ScanContext, command: RemoveCapture) -> Result<Outcome<()>, CommandError> {
    let finalised = context.store.command::<RemoveCapture, _>(|store| {
        store.transaction(|tx| {
            if position_of(tx, &command.file_id)?.is_none() {
                return Ok(Err(Refusal::ImageNotFound));
            }
            let finalised = release_removed(tx)?;
            set_state(tx, &command.file_id, LIVE, REMOVED)?;
            Ok(Ok(finalised))
        })
    })?;
    let finalised = match finalised {
        Ok(finalised) => finalised,
        Err(refusal) => return Ok(Err(refusal)),
    };
    remove_files(context, &finalised)?;
    Ok(Ok(()))
}

pub(super) fn restore_capture(context: &ScanContext, command: RestoreCapture) -> Result<Outcome<()>, CommandError> {
    context.store.command::<RestoreCapture, _>(|store| {
        store.transaction(|tx| {
            if pending_count(tx)? >= MAX_PAGES {
                return Ok(Err(Refusal::TooManyPages));
            }
            if set_state(tx, &command.file_id, REMOVED, LIVE)? == 0 {
                return Ok(Err(Refusal::ImageNotFound));
            }
            Ok(Ok(()))
        })
    })
}

pub(super) fn finalise_removed(context: &ScanContext) -> Result<(), CommandError> {
    let finalised = context
        .store
        .command::<FinaliseRemovedCaptures, _>(|store| store.transaction(|tx| release_removed(tx)))?;
    remove_files(context, &finalised)?;
    Ok(())
}

fn set_state(connection: &Connection, file_id: &str, from: &str, to: &str) -> Result<usize, StorageError> {
    Ok(connection.execute(
        "UPDATE scan_pending_captures SET state = ?3 WHERE file_id = ?1 AND state = ?2;",
        params![file_id, from, to],
    )?)
}

fn release_removed(connection: &Connection) -> Result<Vec<String>, StorageError> {
    let ids = {
        let mut statement = connection.prepare("SELECT file_id FROM scan_pending_captures WHERE state = ?1;")?;
        statement
            .query_map(params![REMOVED], |row| row.get::<_, String>(0))?
            .collect::<Result<Vec<_>, _>>()?
    };
    for id in &ids {
        release_pending(connection, id)?;
    }
    Ok(ids)
}

pub(super) fn pending_size(connection: &Connection, file_id: &str) -> Result<Option<(u32, u32)>, StorageError> {
    Ok(connection
        .query_row(
            "SELECT width, height FROM scan_pending_captures WHERE file_id = ?1 AND state = 'live';",
            params![file_id],
            |row| Ok((row.get(0)?, row.get(1)?)),
        )
        .optional()?)
}

pub(super) fn claim_pending(connection: &Connection, file_id: &str) -> Result<(), StorageError> {
    connection.execute(
        "DELETE FROM scan_pending_captures WHERE file_id = ?1;",
        params![file_id],
    )?;
    Ok(())
}

fn release_pending(connection: &Connection, file_id: &str) -> Result<(), StorageError> {
    claim_pending(connection, file_id)?;
    connection.execute(
        "UPDATE scan_files SET state = 'orphaned' WHERE id = ?1;",
        params![file_id],
    )?;
    Ok(())
}

fn position_of(connection: &Connection, file_id: &str) -> Result<Option<i64>, StorageError> {
    Ok(connection
        .query_row(
            "SELECT position FROM scan_pending_captures WHERE file_id = ?1 AND state = 'live';",
            params![file_id],
            |row| row.get(0),
        )
        .optional()?)
}

fn pending_count(connection: &Connection) -> Result<usize, StorageError> {
    let count: i64 = connection.query_row(
        "SELECT count(*) FROM scan_pending_captures WHERE state = 'live';",
        [],
        |row| row.get(0),
    )?;
    Ok(usize::try_from(count).unwrap_or(usize::MAX))
}

fn next_position(connection: &Connection) -> Result<i64, StorageError> {
    Ok(connection.query_row(
        "SELECT coalesce(max(position) + 1, 0) FROM scan_pending_captures;",
        [],
        |row| row.get(0),
    )?)
}

fn insert_pending(connection: &Connection, capture: &PendingCapture, position: i64) -> Result<(), StorageError> {
    let [a, b, c, d, e, f, g, h] = corner_values(capture.detected);
    connection.execute(
        "INSERT INTO scan_pending_captures (file_id, folder_id, position, width, height, \
         top_left_x, top_left_y, top_right_x, top_right_y, bottom_right_x, bottom_right_y, bottom_left_x, bottom_left_y, \
         captured_at) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?12, ?13, ?14);",
        params![
            capture.file_id,
            capture.folder_id,
            position,
            capture.width,
            capture.height,
            a,
            b,
            c,
            d,
            e,
            f,
            g,
            h,
            capture.captured_at
        ],
    )?;
    Ok(())
}

pub struct FindOutline {
    pub luma: Vec<u8>,
    pub width: u32,
    pub height: u32,
    pub row_stride: u32,
}

#[derive(Debug, Clone, Copy, PartialEq)]
pub struct PreviewReading {
    pub outline: Option<Quad>,
    pub hints: FrameHints,
}

impl Command for FindOutline {
    const NAME: &'static str = "scan.capture.find_outline";
    type Output = PreviewReading;
}

pub(super) fn find_frame_outline(command: &FindOutline) -> Result<PreviewReading, CommandError> {
    let (luma, width, height, stride) = (&command.luma, command.width, command.height, command.row_stride);
    Ok(PreviewReading {
        outline: find_outline(luma, width, height, stride),
        hints: assess_frame(luma, width, height, stride),
    })
}

pub struct ReorderCaptures {
    pub file_ids: Vec<String>,
}

impl Command for ReorderCaptures {
    const NAME: &'static str = "scan.capture.reorder";
    type Output = Outcome<Vec<PendingCapture>>;
}

pub(super) fn reorder_captures(
    context: &ScanContext,
    command: ReorderCaptures,
) -> Result<Outcome<Vec<PendingCapture>>, CommandError> {
    if command.file_ids.len() > MAX_PAGES {
        return Ok(Err(Refusal::NotAPermutation));
    }
    let reordered = context.store.command::<ReorderCaptures, _>(|store| {
        store.transaction(|tx| {
            let mut current = {
                let mut statement = tx.prepare("SELECT file_id FROM scan_pending_captures WHERE state = 'live';")?;
                statement
                    .query_map([], |row| row.get::<_, String>(0))?
                    .collect::<Result<Vec<_>, _>>()?
            };
            let mut wanted = command.file_ids.clone();
            current.sort();
            wanted.sort();
            if current != wanted {
                return Ok(Err(Refusal::NotAPermutation));
            }
            let shift = next_position(tx)?;
            tx.execute(
                "UPDATE scan_pending_captures SET position = position + ?1;",
                params![shift],
            )?;
            for (position, id) in command.file_ids.iter().enumerate() {
                tx.execute(
                    "UPDATE scan_pending_captures SET position = ?1 WHERE file_id = ?2 AND state = 'live';",
                    params![i64::try_from(position).unwrap_or(i64::MAX), id],
                )?;
            }
            Ok(Ok(()))
        })
    })?;
    if let Err(refusal) = reordered {
        return Ok(Err(refusal));
    }
    Ok(Ok(pending_captures(context)?))
}

pub struct AddToDocument {
    pub document_id: String,
    pub pages: Vec<NewPage>,
}

impl Command for AddToDocument {
    const NAME: &'static str = "scan.capture.add_to_document";
    type Output = Outcome<Document>;
}

pub(super) fn add_to_document(
    context: &ScanContext,
    command: AddToDocument,
) -> Result<Outcome<Document>, CommandError> {
    if command.pages.is_empty() {
        return Ok(Err(Refusal::NoPages));
    }
    if command.pages.len() > MAX_PAGES {
        return Ok(Err(Refusal::TooManyPages));
    }
    let mut seen = std::collections::HashSet::new();
    let mut sizes = Vec::with_capacity(command.pages.len());
    for page in &command.pages {
        let size = match context.unclaimed_size::<AddToDocument>(&page.file_id)? {
            Some(size) => Some(size),
            None => context
                .store
                .command::<AddToDocument, _>(|store| pending_size(store.connection(), &page.file_id))?,
        };
        let Some((width, height)) = size.filter(|_| seen.insert(page.file_id.clone())) else {
            return Ok(Err(Refusal::ImageNotFound));
        };
        if page
            .corners
            .is_some_and(|corners| corners.validate(width, height).is_err())
        {
            return Ok(Err(Refusal::InvalidCorners));
        }
        sizes.push((width, height));
    }
    let follower = page_count_follower::<AddToDocument>(context)?;
    let added = context.store.command::<AddToDocument, _>(|store| {
        store.transaction(|tx| {
            let Some(document) = read_document(tx, &command.document_id)? else {
                return Ok(Err(Refusal::DocumentNotFound));
            };
            let count = usize::try_from(document.page_count).unwrap_or(usize::MAX);
            if count.saturating_add(command.pages.len()) > MAX_PAGES {
                return Ok(Err(Refusal::TooManyPages));
            }
            let start: i64 = tx.query_row(
                "SELECT coalesce(max(position) + 1, 0) FROM scan_pages WHERE document_id = ?1;",
                params![command.document_id],
                |row| row.get(0),
            )?;
            let start = usize::try_from(start).unwrap_or(usize::MAX);
            for (offset, (page, (width, height))) in command.pages.iter().zip(&sizes).enumerate() {
                insert_page(
                    tx,
                    &command.document_id,
                    start.saturating_add(offset),
                    page,
                    (*width, *height),
                )?;
                claim_pending(tx, &page.file_id)?;
            }
            tx.execute(
                "UPDATE scan_documents SET page_count = page_count + ?2, changed_at = ?3 WHERE id = ?1;",
                params![
                    command.document_id,
                    i64::try_from(command.pages.len()).unwrap_or(i64::MAX),
                    now()
                ],
            )?;
            follower.follow(
                tx,
                &command.document_id,
                count,
                count.saturating_add(command.pages.len()),
            )?;
            Ok(read_document(tx, &command.document_id)?.ok_or(Refusal::DocumentNotFound))
        })
    })?;
    if added.is_ok() {
        let claimed: Vec<String> = command.pages.into_iter().map(|p| p.file_id).collect();
        context.release_claimed::<AddToDocument>(&claimed)?;
    }
    Ok(added)
}
