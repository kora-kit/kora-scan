use brick_engine::sql::{Connection, params};
use brick_engine::{Command, CommandError, StorageError};
use brick_scan_imaging::{Adjustments, Finish, Quad, Trim, TrimProblem, straightened_size};

use super::context::ScanContext;
use super::document::{MAX_PAGES, Page, read_document, read_pages};
use super::page::{change_page, read_page, touch};
use super::refusal::{Outcome, Refusal};
use super::text::forget_page_text;

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum AdjustTarget {
    Page(String),
    Document(String),
}

pub struct SetAdjustments {
    pub target: AdjustTarget,
    pub adjustments: Adjustments,
}

impl Command for SetAdjustments {
    const NAME: &'static str = "scan.page.set_adjustments";
    type Output = Outcome<Vec<Page>>;
}

pub struct SetTrim {
    pub page_id: String,
    pub trim: Option<Trim>,
}

impl Command for SetTrim {
    const NAME: &'static str = "scan.page.set_trim";
    type Output = Outcome<Page>;
}

pub(super) fn store_finish(connection: &Connection, page_id: &str, finish: &Finish) -> Result<(), StorageError> {
    store_adjustments(connection, page_id, finish.adjustments)?;
    store_trim(connection, page_id, finish.trim.as_ref())
}

fn store_adjustments(connection: &Connection, page_id: &str, adjustments: Adjustments) -> Result<(), StorageError> {
    connection.execute(
        "UPDATE scan_pages SET brightness = ?2, contrast = ?3 WHERE id = ?1;",
        params![page_id, adjustments.brightness, adjustments.contrast],
    )?;
    Ok(())
}

fn store_trim(connection: &Connection, page_id: &str, trim: Option<&Trim>) -> Result<(), StorageError> {
    match trim.filter(|trim| !trim.is_whole()) {
        None => {
            connection.execute("DELETE FROM scan_page_trims WHERE page_id = ?1;", params![page_id])?;
        }
        Some(trim) => {
            connection.execute(
                "INSERT INTO scan_page_trims (page_id, x, y, width, height) VALUES (?1, ?2, ?3, ?4, ?5) \
                 ON CONFLICT (page_id) DO UPDATE SET x = excluded.x, y = excluded.y, \
                 width = excluded.width, height = excluded.height;",
                params![
                    page_id,
                    trim.x,
                    trim.y,
                    trim.width.min(1.0 - trim.x),
                    trim.height.min(1.0 - trim.y)
                ],
            )?;
        }
    }
    Ok(())
}

pub(super) fn trim_problem(page: &Page, corners: Option<&Quad>, trim: &Trim) -> Option<TrimProblem> {
    let (width, height) = straightened_size(page.width, page.height, corners);
    trim.validate(width, height).err()
}

pub(super) fn refit_trim(connection: &Connection, page: &Page, corners: Option<&Quad>) -> Result<(), StorageError> {
    match &page.finish.trim {
        Some(trim) if trim_problem(page, corners, trim).is_some() => store_trim(connection, &page.id, None),
        _ => Ok(()),
    }
}

pub(super) fn set_adjustments(
    context: &ScanContext,
    command: SetAdjustments,
) -> Result<Outcome<Vec<Page>>, CommandError> {
    context.store.command::<SetAdjustments, _>(|store| {
        store.transaction(|tx| match &command.target {
            AdjustTarget::Page(page_id) => {
                let Some(stored) = read_page(tx, page_id)? else {
                    return Ok(Err(Refusal::PageNotFound));
                };
                if stored.page.source_page.is_some() {
                    return Ok(Err(Refusal::ImportedPdfPage));
                }
                store_adjustments(tx, page_id, command.adjustments)?;
                touch(tx, &stored.document_id)?;
                Ok(read_page(tx, page_id)?
                    .map(|stored| vec![stored.page])
                    .ok_or(Refusal::PageNotFound))
            }
            AdjustTarget::Document(document_id) => {
                if read_document(tx, document_id)?.is_none() {
                    return Ok(Err(Refusal::DocumentNotFound));
                }
                let pages = read_pages(tx, document_id)?;
                let scanned: Vec<&Page> = pages
                    .iter()
                    .filter(|page| page.source_page.is_none())
                    .take(MAX_PAGES)
                    .collect();
                if scanned.is_empty() {
                    return Ok(Err(Refusal::ImportedPdfPage));
                }
                for page in scanned {
                    store_adjustments(tx, &page.id, command.adjustments)?;
                }
                touch(tx, document_id)?;
                Ok(Ok(read_pages(tx, document_id)?))
            }
        })
    })
}

pub(super) fn set_trim(context: &ScanContext, command: &SetTrim) -> Result<Outcome<Page>, CommandError> {
    change_page::<SetTrim>(context, &command.page_id, |tx, page| {
        if page.source_page.is_some() {
            return Ok(Err(Refusal::ImportedPdfPage));
        }
        if page.card.is_some() {
            return Ok(Err(Refusal::CardSheet));
        }
        let trim = command.trim.filter(|trim| !trim.is_whole());
        if let Some(problem) = trim
            .as_ref()
            .and_then(|trim| trim_problem(page, page.corners.as_ref(), trim))
        {
            return Ok(Err(match problem {
                TrimProblem::TooSmall => Refusal::TrimTooSmall,
                _ => Refusal::InvalidTrim,
            }));
        }
        if trim != page.finish.trim {
            store_trim(tx, &page.id, trim.as_ref())?;
            forget_page_text(tx, &page.id)?;
        }
        Ok(Ok(()))
    })
}
