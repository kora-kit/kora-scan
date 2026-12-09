use brick_engine::files::FileKey;
use brick_engine::sql::{Connection, OptionalExtension, params};
use brick_engine::{Command, CommandError, JobContext, StorageError};
use brick_scan_pdf::{PickedPage, assemble};
use uuid::Uuid;

use super::card::{Card, CardBack};
use super::carry::{Keeps, carry, carry_to_documents, keep_all};
use super::context::ScanContext;
use super::document::{
    Document, DocumentKind, MAX_PAGES, NewPage, Page, document_title, folder_exists, insert_document, insert_page,
    read_document, read_pages,
};
use super::export::pdf_bytes;
use super::files::{ORIGINAL_IMAGE, insert_unclaimed, remove_files};
use super::now;
use super::pdf_import::{MAX_PDF_PAGES, refusal_for, store_pdfs};
use super::refusal::{Outcome, Refusal};
use super::retouch::stored_retouch;
use crate::pdf::Paper;
use crate::ranges::PageRange;

pub struct MergeDocuments {
    pub document_ids: Vec<String>,
    pub folder_id: Option<String>,
    pub title: String,
    pub job: JobContext,
}

impl Command for MergeDocuments {
    const NAME: &'static str = "scan.pdf.merge";
    type Output = Outcome<Document>;
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SplitPart {
    pub range: PageRange,
    pub title: String,
}

pub struct SplitDocument {
    pub document_id: String,
    pub parts: Vec<SplitPart>,
    pub job: JobContext,
}

impl Command for SplitDocument {
    const NAME: &'static str = "scan.pdf.split";
    type Output = Outcome<Vec<Document>>;
}

struct Planned {
    title: String,
    folder_id: Option<String>,
    pages: Vec<Page>,
}

pub(super) struct Built {
    pub(super) document: Document,
    pub(super) from: Vec<Page>,
    pub(super) pages: Vec<(NewPage, (u32, u32))>,
}

pub(super) fn merge_documents(
    context: &ScanContext,
    command: MergeDocuments,
) -> Result<Outcome<Document>, CommandError> {
    if command.document_ids.len() < 2 {
        return Ok(Err(Refusal::TooFewDocuments));
    }
    let Some(title) = document_title(&command.title) else {
        return Ok(Err(Refusal::InvalidTitle));
    };
    let sources = context.store.command::<MergeDocuments, _>(|store| {
        let connection = store.connection();
        if let Some(folder_id) = &command.folder_id
            && !folder_exists(connection, folder_id)?
        {
            return Ok(Err(Refusal::FolderNotFound));
        }
        let mut documents = Vec::new();
        for id in &command.document_ids {
            let Some(document) = read_document(connection, id)? else {
                return Ok(Err(Refusal::DocumentNotFound));
            };
            let pages = read_pages(connection, id)?;
            documents.push((document, pages));
        }
        Ok(Ok(documents))
    })?;
    let documents = match sources {
        Ok(documents) => documents,
        Err(refusal) => return Ok(Err(refusal)),
    };
    if documents.iter().any(|(_, pages)| has_pdf_pages(pages)) {
        return merge_as_pdf(context, &command.job, documents, command.folder_id, title);
    }
    let pages: Vec<Page> = documents.into_iter().flat_map(|(_, pages)| pages).collect();
    if pages.len() > MAX_PAGES {
        return Ok(Err(Refusal::TooManyPages));
    }
    let plan = vec![Planned {
        title,
        folder_id: command.folder_id,
        pages,
    }];
    Ok(build::<MergeDocuments>(context, &command.job, plan)?.map(|mut built| built.remove(0)))
}

pub(super) fn split_document(
    context: &ScanContext,
    command: SplitDocument,
) -> Result<Outcome<Vec<Document>>, CommandError> {
    if command.parts.is_empty() {
        return Ok(Err(Refusal::InvalidRange));
    }
    let source = context.store.command::<SplitDocument, _>(|store| {
        let connection = store.connection();
        Ok(match read_document(connection, &command.document_id)? {
            Some(document) => Some((document, read_pages(connection, &command.document_id)?)),
            None => None,
        })
    })?;
    let Some((document, pages)) = source else {
        return Ok(Err(Refusal::DocumentNotFound));
    };
    let count = u32::try_from(pages.len()).unwrap_or(u32::MAX);
    if has_pdf_pages(&pages) {
        return split_as_pdf(context, &command.job, &document, &pages, command.parts);
    }
    let mut plan = Vec::with_capacity(command.parts.len());
    for part in command.parts {
        let PageRange { first, last } = part.range;
        if first < 1 || first > last || last > count {
            return Ok(Err(Refusal::InvalidRange));
        }
        let Some(title) = document_title(&part.title) else {
            return Ok(Err(Refusal::InvalidTitle));
        };
        let wanted = usize::try_from(first - 1).unwrap_or(usize::MAX)..usize::try_from(last).unwrap_or(usize::MAX);
        plan.push(Planned {
            title,
            folder_id: document.folder_id.clone(),
            pages: pages.get(wanted).map(<[Page]>::to_vec).unwrap_or_default(),
        });
    }
    build::<SplitDocument>(context, &command.job, plan)
}

fn build<C: Command>(
    context: &ScanContext,
    job: &JobContext,
    plan: Vec<Planned>,
) -> Result<Outcome<Vec<Document>>, CommandError> {
    let mut copied = Vec::new();
    let result = copy_all::<C>(context, job, plan, &mut copied);
    let stored = match result {
        Ok(Ok(built)) => store_all::<C>(context, &built, &keep_all).map(|outcome| outcome.map(|()| built)),
        Ok(Err(refusal)) => Ok(Err(refusal)),
        Err(error) => Err(error),
    };
    if !matches!(stored, Ok(Ok(_))) {
        remove_files(context, &copied)?;
    }
    Ok(stored?.map(|built| built.into_iter().map(|b| b.document).collect()))
}

fn copy_all<C: Command>(
    context: &ScanContext,
    job: &JobContext,
    plan: Vec<Planned>,
    copied: &mut Vec<String>,
) -> Result<Outcome<Vec<Built>>, CommandError> {
    let total = plan.iter().map(|p| p.pages.len()).sum::<usize>();
    let total = u64::try_from(total).unwrap_or(u64::MAX);
    let mut done = 0_u64;
    let mut built = Vec::with_capacity(plan.len());
    let time = now();
    for planned in plan {
        let mut pages = Vec::with_capacity(planned.pages.len());
        for page in &planned.pages {
            job.advance::<C>(done, Some(total))?;
            let Some(new) = copy_page::<C>(context, page, copied)? else {
                return Ok(Err(Refusal::ImageNotFound));
            };
            pages.push((new, (page.width, page.height)));
            done += 1;
        }
        built.push(Built {
            document: Document {
                id: Uuid::now_v7().to_string(),
                folder_id: planned.folder_id,
                title: planned.title,
                kind: DocumentKind::Scanned,
                page_count: u32::try_from(pages.len()).unwrap_or(u32::MAX),
                created_at: time,
                changed_at: time,
                pinned_at: None,
                title_is_default: false,
            },
            pages,
            from: planned.pages,
        });
    }
    job.advance::<C>(total, Some(total))?;
    Ok(Ok(built))
}

pub(super) fn copy_original<C: Command>(
    context: &ScanContext,
    page_id: &str,
    copied: &mut Vec<String>,
) -> Result<Option<String>, CommandError> {
    let source = context
        .store
        .command::<C, _>(|store| original_of(store.connection(), page_id))?;
    let Some((file_id, key)) = source else {
        return Ok(None);
    };
    copy_file::<C>(context, &file_id, &key, copied)
}

fn copy_file<C: Command>(
    context: &ScanContext,
    file_id: &str,
    key: &[u8],
    copied: &mut Vec<String>,
) -> Result<Option<String>, CommandError> {
    let key = FileKey::from_bytes(key).map_err(|e| CommandError::failed::<C>(e.to_string()))?;
    let Ok(bytes) = context.files.read_to_vec(file_id, &key) else {
        return Ok(None);
    };
    let copy = Uuid::now_v7().to_string();
    let seal = context
        .files
        .write_bytes(&copy, &bytes)
        .map_err(|e| CommandError::failed::<C>(e.to_string()))?;
    copied.push(copy.clone());
    context
        .store
        .command::<C, _>(|store| insert_unclaimed(store.connection(), &copy, ORIGINAL_IMAGE, &seal, now()))?;
    Ok(Some(copy))
}

pub(super) fn copy_page<C: Command>(
    context: &ScanContext,
    page: &Page,
    copied: &mut Vec<String>,
) -> Result<Option<NewPage>, CommandError> {
    let Some(file_id) = copy_original::<C>(context, &page.id, copied)? else {
        return Ok(None);
    };
    let card = match &page.card {
        None => None,
        Some(card) => {
            let back = match &card.back {
                None => None,
                Some(back) => {
                    let key = context
                        .store
                        .command::<C, _>(|store| file_key(store.connection(), &back.file_id))?;
                    let Some(key) = key else {
                        return Ok(None);
                    };
                    let Some(copy) = copy_file::<C>(context, &back.file_id, &key, copied)? else {
                        return Ok(None);
                    };
                    Some(CardBack {
                        file_id: copy,
                        ..back.clone()
                    })
                }
            };
            Some(Card {
                paper: card.paper,
                back,
            })
        }
    };
    Ok(Some(NewPage {
        file_id,
        corners: page.corners,
        look: page.look,
        quarter_turns: page.quarter_turns,
        page_size: page.page_size,
        card,
        retouch: context
            .store
            .command::<C, _>(|store| stored_retouch(store.connection(), &page.id))?,
        finish: page.finish,
    }))
}

fn file_key(connection: &Connection, file_id: &str) -> Result<Option<Vec<u8>>, StorageError> {
    Ok(connection
        .query_row(
            "SELECT file_key FROM scan_files WHERE id = ?1;",
            params![file_id],
            |row| row.get(0),
        )
        .optional()?)
}

pub(super) fn original_of(connection: &Connection, page_id: &str) -> Result<Option<(String, Vec<u8>)>, StorageError> {
    let mut statement = connection.prepare(
        "SELECT f.id, f.file_key FROM scan_pages p JOIN scan_files f ON f.id = p.original_file_id \
         WHERE p.id = ?1;",
    )?;
    let mut rows = statement.query_map(params![page_id], |row| Ok((row.get(0)?, row.get(1)?)))?;
    Ok(rows.next().transpose()?)
}

pub(super) fn store_all<C: Command>(
    context: &ScanContext,
    built: &[Built],
    keeps: Keeps<'_>,
) -> Result<Outcome<()>, CommandError> {
    context.store.command::<C, _>(|store| {
        store.transaction(|tx| {
            for item in built {
                if let Some(folder_id) = &item.document.folder_id
                    && !folder_exists(tx, folder_id)?
                {
                    return Ok(Err(Refusal::FolderNotFound));
                }
                insert_document(tx, &item.document)?;
                for (position, (page, size)) in item.pages.iter().enumerate() {
                    let id = insert_page(tx, &item.document.id, position, page, *size)?;
                    if let Some(from) = item.from.get(position) {
                        carry(tx, from, &id, page.quarter_turns, keeps)?;
                    }
                }
            }
            Ok(Ok(()))
        })
    })
}

fn has_pdf_pages(pages: &[Page]) -> bool {
    pages.iter().any(|page| page.source_page.is_some())
}

fn whole_pdf<C: Command>(
    context: &ScanContext,
    document: &Document,
    pages: &[Page],
) -> Result<Outcome<Vec<u8>>, CommandError> {
    pdf_bytes::<C>(context, document, pages, Paper::FitImage, |_| Ok(()))
}

fn merge_as_pdf(
    context: &ScanContext,
    job: &JobContext,
    documents: Vec<(Document, Vec<Page>)>,
    folder_id: Option<String>,
    title: String,
) -> Result<Outcome<Document>, CommandError> {
    let total = u64::try_from(documents.len()).unwrap_or(u64::MAX);
    let mut sources = Vec::with_capacity(documents.len());
    let mut picks = Vec::new();
    for (done, (document, pages)) in (0_u64..).zip(&documents) {
        job.advance::<MergeDocuments>(done, Some(total))?;
        let bytes = match whole_pdf::<MergeDocuments>(context, document, pages)? {
            Ok(bytes) => bytes,
            Err(refusal) => return Ok(Err(refusal)),
        };
        let source = sources.len();
        picks.extend((0..pages.len()).map(|index| PickedPage {
            source,
            index,
            quarter_turns: 0,
        }));
        sources.push(bytes);
    }
    if picks.len() > MAX_PDF_PAGES {
        return Ok(Err(Refusal::PdfTooManyPages));
    }
    let borrowed: Vec<&[u8]> = sources.iter().map(Vec::as_slice).collect();
    let merged = match assemble(&borrowed, &picks) {
        Ok(merged) => merged,
        Err(error) => return Ok(Err(refusal_for(error))),
    };
    job.advance::<MergeDocuments>(total, Some(total))?;
    let stored = match store_pdfs::<MergeDocuments>(context, vec![(folder_id, title, merged)])? {
        Ok(mut stored) => stored.remove(0),
        Err(refusal) => return Ok(Err(refusal)),
    };
    let from: Vec<&Page> = documents.iter().flat_map(|(_, pages)| pages).collect();
    carry_to_documents::<MergeDocuments>(context, &[(&stored, from)], &keep_all)?;
    Ok(Ok(stored))
}

fn split_as_pdf(
    context: &ScanContext,
    job: &JobContext,
    document: &Document,
    pages: &[Page],
    parts: Vec<SplitPart>,
) -> Result<Outcome<Vec<Document>>, CommandError> {
    let count = u32::try_from(pages.len()).unwrap_or(u32::MAX);
    let mut wanted = Vec::with_capacity(parts.len());
    for part in parts {
        let PageRange { first, last } = part.range;
        if first < 1 || first > last || last > count {
            return Ok(Err(Refusal::InvalidRange));
        }
        let Some(title) = document_title(&part.title) else {
            return Ok(Err(Refusal::InvalidTitle));
        };
        wanted.push((title, first, last));
    }
    let total = u64::try_from(wanted.len()).unwrap_or(u64::MAX);
    job.advance::<SplitDocument>(0, Some(total))?;
    let whole = match whole_pdf::<SplitDocument>(context, document, pages)? {
        Ok(bytes) => bytes,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let mut items = Vec::with_capacity(wanted.len());
    let mut ranges = Vec::with_capacity(wanted.len());
    for (done, (title, first, last)) in (0_u64..).zip(wanted) {
        ranges.push(usize::try_from(first - 1).unwrap_or(usize::MAX)..usize::try_from(last).unwrap_or(usize::MAX));
        job.advance::<SplitDocument>(done, Some(total))?;
        let picks: Vec<PickedPage> = (first..=last)
            .map(|number| PickedPage {
                source: 0,
                index: usize::try_from(number - 1).unwrap_or(usize::MAX),
                quarter_turns: 0,
            })
            .collect();
        match assemble(&[&whole], &picks) {
            Ok(bytes) => items.push((document.folder_id.clone(), title, bytes)),
            Err(error) => return Ok(Err(refusal_for(error))),
        }
    }
    job.advance::<SplitDocument>(total, Some(total))?;
    let stored = match store_pdfs::<SplitDocument>(context, items)? {
        Ok(stored) => stored,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let made: Vec<(&Document, Vec<&Page>)> = stored
        .iter()
        .zip(ranges)
        .map(|(document, range)| (document, pages.get(range).unwrap_or_default().iter().collect()))
        .collect();
    carry_to_documents::<SplitDocument>(context, &made, &keep_all)?;
    Ok(Ok(stored))
}
