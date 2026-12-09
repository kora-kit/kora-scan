use brick_engine::files::FileKey;
use brick_engine::sql::params;
use brick_engine::{Command, CommandError, JobContext};
use uuid::Uuid;

use super::context::ScanContext;
use super::document::{read_document, read_pages};
use super::export::{FULL_SIZE, Layout, pdf_bytes_at};
use super::files::{insert_unclaimed, remove_files};
use super::now;
use super::refusal::{Outcome, Refusal};
use crate::pdf::Paper;

const PRINT_FILE: &str = "pdf";

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct PrintFile {
    pub file_id: String,
    pub page_count: u32,
    pub byte_size: u64,
}

pub struct PreparePrint {
    pub document_id: String,
    pub paper: String,
    pub job: JobContext,
}

impl Command for PreparePrint {
    const NAME: &'static str = "scan.pdf.prepare_print";
    type Output = Outcome<PrintFile>;
}

pub struct TakePrint {
    pub file_id: String,
}

impl Command for TakePrint {
    const NAME: &'static str = "scan.pdf.take_print";
    type Output = Outcome<Vec<u8>>;
}

pub(super) fn prepare_print(context: &ScanContext, command: PreparePrint) -> Result<Outcome<PrintFile>, CommandError> {
    let Some(paper) = Paper::from_name(&command.paper) else {
        return Ok(Err(Refusal::UnknownPaper));
    };
    let loaded = context.store.command::<PreparePrint, _>(|store| {
        let connection = store.connection();
        Ok(match read_document(connection, &command.document_id)? {
            Some(document) => Some((document, read_pages(connection, &command.document_id)?)),
            None => None,
        })
    })?;
    let Some((document, pages)) = loaded else {
        return Ok(Err(Refusal::DocumentNotFound));
    };
    let total = u64::try_from(pages.len()).unwrap_or(u64::MAX);
    let layout = Layout {
        paper,
        text: false,
        markings: true,
    };
    let made = pdf_bytes_at::<PreparePrint>(context, &document, &pages, layout, FULL_SIZE, |done| {
        command.job.advance::<PreparePrint>(done, Some(total))
    })?;
    let bytes = match made {
        Ok(bytes) => bytes,
        Err(refusal) => return Ok(Err(refusal)),
    };
    command.job.advance::<PreparePrint>(total, Some(total))?;
    let file_id = Uuid::now_v7().to_string();
    let Ok(seal) = context.files.write_bytes(&file_id, &bytes) else {
        return Ok(Err(Refusal::ExportFailed));
    };
    let stored = context
        .store
        .command::<PreparePrint, _>(|store| insert_unclaimed(store.connection(), &file_id, PRINT_FILE, &seal, now()));
    if let Err(error) = stored {
        context.files.remove(&file_id).ok();
        return Err(error);
    }
    Ok(Ok(PrintFile {
        file_id,
        page_count: u32::try_from(pages.len()).unwrap_or(u32::MAX),
        byte_size: u64::try_from(bytes.len()).unwrap_or(u64::MAX),
    }))
}

pub(super) fn take_print(context: &ScanContext, command: TakePrint) -> Result<Outcome<Vec<u8>>, CommandError> {
    let key = context.store.command::<TakePrint, _>(|store| {
        let mut statement = store
            .connection()
            .prepare("SELECT file_key FROM scan_files WHERE id = ?1 AND kind = ?2 AND state = 'orphaned';")?;
        let mut rows = statement.query_map(params![command.file_id, PRINT_FILE], |row| row.get::<_, Vec<u8>>(0))?;
        Ok(rows.next().transpose()?)
    })?;
    let Some(key) = key else {
        return Ok(Err(Refusal::PrintFileNotFound));
    };
    let key = FileKey::from_bytes(&key).map_err(|error| CommandError::failed::<TakePrint>(error.to_string()))?;
    let bytes = context.files.read_to_vec(&command.file_id, &key).ok();
    remove_files(context, std::slice::from_ref(&command.file_id))?;
    Ok(bytes.ok_or(Refusal::PrintFileNotFound))
}
