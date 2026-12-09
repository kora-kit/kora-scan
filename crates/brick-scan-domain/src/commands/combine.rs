use brick_engine::files::FileKey;
use brick_engine::sql::{Connection, params};
use brick_engine::{Command, CommandError, JobContext, StorageError};
use uuid::Uuid;

use super::context::ScanContext;
use super::document::{
    Document, DocumentKind, MAX_PAGES, NewPage, Page, document_title, folder_exists, insert_document, insert_page,
    read_document, read_pages,
};
use super::files::{ORIGINAL_IMAGE, insert_unclaimed, remove_files};
use super::now;
use super::refusal::{Outcome, Refusal};
use crate::ranges::PageRange;

pub struct SetUnlock {
    pub granted: bool,
}

impl Command for SetUnlock {
    const NAME: &'static str = "scan.unlock.set";
    type Output = ();
}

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
    pub(super) pages: Vec<(NewPage, (u32, u32))>,
}

pub(super) fn set_unlock(context: &ScanContext, command: SetUnlock) -> Result<(), CommandError> {
    context.set_unlocked(command.granted);
    Ok(())
}

pub(super) fn merge_documents(
    context: &ScanContext,
    command: MergeDocuments,
) -> Result<Outcome<Document>, CommandError> {
    if !context.is_unlocked() {
        return Ok(Err(Refusal::NeedsUnlock));
    }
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
        let mut pages = Vec::new();
        for id in &command.document_ids {
            if read_document(connection, id)?.is_none() {
                return Ok(Err(Refusal::DocumentNotFound));
            }
            pages.extend(read_pages(connection, id)?);
        }
        Ok(Ok(pages))
    })?;
    let pages = match sources {
        Ok(pages) => pages,
        Err(refusal) => return Ok(Err(refusal)),
    };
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
    if !context.is_unlocked() {
        return Ok(Err(Refusal::NeedsUnlock));
    }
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
        Ok(Ok(built)) => store_all::<C>(context, &built).map(|outcome| outcome.map(|()| built)),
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
            let Some(file_id) = copy_original::<C>(context, &page.id, copied)? else {
                return Ok(Err(Refusal::ImageNotFound));
            };
            pages.push((
                NewPage {
                    file_id,
                    corners: page.corners,
                    look: page.look,
                    quarter_turns: page.quarter_turns,
                },
                (page.width, page.height),
            ));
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
            },
            pages,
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
    let key = FileKey::from_bytes(&key).map_err(|e| CommandError::failed::<C>(e.to_string()))?;
    let Ok(bytes) = context.files.read_to_vec(&file_id, &key) else {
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

pub(super) fn original_of(connection: &Connection, page_id: &str) -> Result<Option<(String, Vec<u8>)>, StorageError> {
    let mut statement = connection.prepare(
        "SELECT f.id, f.file_key FROM scan_pages p JOIN scan_files f ON f.id = p.original_file_id \
         WHERE p.id = ?1;",
    )?;
    let mut rows = statement.query_map(params![page_id], |row| Ok((row.get(0)?, row.get(1)?)))?;
    Ok(rows.next().transpose()?)
}

pub(super) fn store_all<C: Command>(context: &ScanContext, built: &[Built]) -> Result<Outcome<()>, CommandError> {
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
                    insert_page(tx, &item.document.id, position, page, *size)?;
                }
            }
            Ok(Ok(()))
        })
    })
}
