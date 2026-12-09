use brick_engine::sql::{Connection, OptionalExtension, params};
use brick_engine::{Command, CommandError, StorageError};
use brick_scan_imaging::{Finish, PageSize, Retouch};

use super::card::{Card, CardBack};
use super::context::ScanContext;
use super::document::{MAX_PAGES, NewPage, Page, insert_page, read_document, read_pages};
use super::files::remove_files;
use super::page::{orphan_unused, place_pages};
use super::refusal::{Outcome, Refusal};
use super::text::forget_lost_text;
use super::titles::page_count_follower;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum CardLayout {
    OneSheet,
    SidePerPage,
}

pub struct SetCardLayout {
    pub document_id: String,
    pub layout: CardLayout,
    pub paper: PageSize,
}

impl Command for SetCardLayout {
    const NAME: &'static str = "scan.document.set_card_layout";
    type Output = Outcome<Vec<Page>>;
}

struct Replaced {
    order: Vec<String>,
    dropped: Vec<String>,
}

fn is_sheet(page: &Page) -> bool {
    page.card.as_ref().is_some_and(|card| card.back.is_some())
}

fn is_side(page: &Page) -> bool {
    page.card.is_none() && page.source_page.is_none() && page.page_size == Some(PageSize::IdCard)
}

fn original_file(connection: &Connection, page_id: &str) -> Result<Option<String>, StorageError> {
    Ok(connection
        .query_row(
            "SELECT original_file_id FROM scan_pages WHERE id = ?1;",
            params![page_id],
            |row| row.get::<_, Option<String>>(0),
        )
        .optional()?
        .flatten())
}

fn page_files(connection: &Connection, page_id: &str) -> Result<Vec<String>, StorageError> {
    let mut statement = connection.prepare(
        "SELECT original_file_id FROM scan_pages WHERE id = ?1 \
         UNION SELECT rendered_file_id FROM scan_pages WHERE id = ?1 \
         UNION SELECT thumbnail_file_id FROM scan_pages WHERE id = ?1 \
         UNION SELECT back_file_id FROM scan_card_sheets WHERE page_id = ?1;",
    )?;
    let files = statement
        .query_map(params![page_id], |row| row.get::<_, Option<String>>(0))?
        .collect::<Result<Vec<_>, _>>()?;
    Ok(files.into_iter().flatten().collect())
}

fn side_page(page: &Page, file_id: String, corners: Option<brick_scan_imaging::Quad>) -> NewPage {
    NewPage {
        file_id,
        corners,
        look: page.look,
        quarter_turns: 0,
        page_size: Some(PageSize::IdCard),
        card: None,
        retouch: Retouch::default(),
        finish: Finish {
            adjustments: page.finish.adjustments,
            trim: None,
        },
    }
}

fn split_sheets(connection: &Connection, document_id: &str, pages: &[Page]) -> Result<Outcome<Replaced>, StorageError> {
    let sheets = pages.iter().filter(|page| is_sheet(page)).count();
    if sheets == 0 {
        return Ok(Err(Refusal::NoCardBack));
    }
    if pages.len() + sheets > MAX_PAGES {
        return Ok(Err(Refusal::TooManyPages));
    }
    let mut next = pages.len();
    let mut replaced = Replaced {
        order: Vec::with_capacity(pages.len() + sheets),
        dropped: Vec::with_capacity(sheets),
    };
    for page in pages {
        let back = page.card.as_ref().and_then(|card| card.back.as_ref());
        let (Some(back), Some(front_file)) = (back, original_file(connection, &page.id)?) else {
            replaced.order.push(page.id.clone());
            continue;
        };
        let front = side_page(page, front_file, page.corners);
        let other = side_page(page, back.file_id.clone(), back.corners);
        replaced.order.push(insert_page(
            connection,
            document_id,
            next,
            &front,
            (page.width, page.height),
        )?);
        replaced.order.push(insert_page(
            connection,
            document_id,
            next + 1,
            &other,
            (back.width, back.height),
        )?);
        next += 2;
        replaced.dropped.push(page.id.clone());
    }
    Ok(Ok(replaced))
}

fn join_sides(
    connection: &Connection,
    document_id: &str,
    pages: &[Page],
    paper: PageSize,
) -> Result<Outcome<Replaced>, StorageError> {
    let mut next = pages.len();
    let mut replaced = Replaced {
        order: Vec::with_capacity(pages.len()),
        dropped: Vec::new(),
    };
    let mut rest = pages;
    while let Some((page, after)) = rest.split_first() {
        rest = after;
        let pair = after.first().filter(|other| is_side(page) && is_side(other));
        let files = match pair {
            Some(other) => original_file(connection, &page.id)?.zip(original_file(connection, &other.id)?),
            None => None,
        };
        let (Some(other), Some((front_file, back_file))) = (pair, files) else {
            replaced.order.push(page.id.clone());
            continue;
        };
        let sheet = NewPage {
            file_id: front_file,
            corners: page.corners,
            look: page.look,
            quarter_turns: 0,
            page_size: None,
            card: Some(Card {
                paper,
                back: Some(CardBack {
                    file_id: back_file,
                    width: other.width,
                    height: other.height,
                    corners: other.corners,
                }),
            }),
            retouch: Retouch::default(),
            finish: Finish {
                adjustments: page.finish.adjustments,
                trim: None,
            },
        };
        replaced.order.push(insert_page(
            connection,
            document_id,
            next,
            &sheet,
            (page.width, page.height),
        )?);
        next += 1;
        replaced.dropped.push(page.id.clone());
        replaced.dropped.push(other.id.clone());
        rest = after.get(1..).unwrap_or_default();
    }
    if replaced.dropped.is_empty() {
        return Ok(Err(Refusal::NoCardSides));
    }
    Ok(Ok(replaced))
}

pub(super) fn set_card_layout(
    context: &ScanContext,
    command: SetCardLayout,
) -> Result<Outcome<Vec<Page>>, CommandError> {
    if !matches!(command.paper, PageSize::A4 | PageSize::Letter) {
        return Ok(Err(Refusal::UnknownPaper));
    }
    let follower = page_count_follower::<SetCardLayout>(context)?;
    let document_id = command.document_id.as_str();
    let outcome = context.store.command::<SetCardLayout, _>(|store| {
        store.transaction(|tx| {
            if read_document(tx, document_id)?.is_none() {
                return Ok(Err(Refusal::DocumentNotFound));
            }
            let pages = read_pages(tx, document_id)?;
            let already = match command.layout {
                CardLayout::OneSheet => pages.iter().any(is_sheet) && !pages.windows(2).any(|w| w.iter().all(is_side)),
                CardLayout::SidePerPage => {
                    !pages.iter().any(is_sheet) && pages.windows(2).any(|w| w.iter().all(is_side))
                }
            };
            if already {
                return Ok(Ok((Vec::new(), pages)));
            }
            let replaced = match command.layout {
                CardLayout::OneSheet => join_sides(tx, document_id, &pages, command.paper)?,
                CardLayout::SidePerPage => split_sheets(tx, document_id, &pages)?,
            };
            let replaced = match replaced {
                Ok(replaced) => replaced,
                Err(refusal) => return Ok(Err(refusal)),
            };
            let mut files = Vec::new();
            for page_id in &replaced.dropped {
                files.extend(page_files(tx, page_id)?);
                tx.execute("DELETE FROM scan_pages WHERE id = ?1;", params![page_id])?;
            }
            forget_lost_text(tx)?;
            let files = orphan_unused(tx, files)?;
            place_pages(tx, document_id, &replaced.order)?;
            tx.execute(
                "UPDATE scan_documents SET page_count = ?2 WHERE id = ?1;",
                params![document_id, i64::try_from(replaced.order.len()).unwrap_or(i64::MAX)],
            )?;
            follower.follow(tx, document_id, pages.len(), replaced.order.len())?;
            Ok(Ok((files, read_pages(tx, document_id)?)))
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
