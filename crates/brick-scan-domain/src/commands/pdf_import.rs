use std::fs::File;
use std::io::Read;

use brick_engine::files::{FileKey, FileSeal};
use brick_engine::sql::{Connection, OptionalExtension, params};
use brick_engine::{Command, CommandError, StorageError};
use brick_scan_pdf::{PageSize, PdfError, inspect, page_texts};
use uuid::Uuid;

use super::context::ScanContext;
use super::document::{Document, DocumentKind, document_title, folder_exists};
use super::files::insert_file;
use super::now;
use super::refusal::{Outcome, Refusal};
use crate::words::normalised;

pub const MAX_PDF_BYTES: u64 = 200 * 1024 * 1024;
pub const MAX_PDF_PAGES: usize = 500;
pub const PDF_PAGE_SIDE: u32 = 2000;
const PDF_FILE: &str = "pdf";

pub struct ImportPdf {
    pub path: String,
    pub folder_id: Option<String>,
    pub title: String,
}

impl Command for ImportPdf {
    const NAME: &'static str = "scan.pdf.import";
    type Output = Outcome<Document>;
}

pub(super) fn import_pdf(context: &ScanContext, command: ImportPdf) -> Result<Outcome<Document>, CommandError> {
    let Some(title) = document_title(&command.title) else {
        return Ok(Err(Refusal::InvalidTitle));
    };
    let bytes = match read_bounded(&command.path) {
        Ok(bytes) => bytes,
        Err(refusal) => return Ok(Err(refusal)),
    };
    Ok(store_pdfs::<ImportPdf>(context, vec![(command.folder_id, title, bytes)])?.map(|mut stored| stored.remove(0)))
}

pub(super) type NewPdf = (Option<String>, String, Vec<u8>);

pub(super) fn store_pdfs<C: Command>(
    context: &ScanContext,
    items: Vec<NewPdf>,
) -> Result<Outcome<Vec<Document>>, CommandError> {
    let mut prepared = Vec::with_capacity(items.len());
    for (folder_id, title, bytes) in items {
        let outline = match inspect(&bytes, MAX_PDF_PAGES) {
            Ok(outline) => outline,
            Err(error) => return Ok(Err(refusal_for(error))),
        };
        let time = now();
        let document = Document {
            id: Uuid::now_v7().to_string(),
            folder_id,
            title,
            kind: DocumentKind::ImportedPdf,
            page_count: u32::try_from(outline.pages.len()).unwrap_or(u32::MAX),
            created_at: time,
            changed_at: time,
            pinned_at: None,
            title_is_default: false,
        };
        let texts = page_texts(&bytes);
        prepared.push((document, outline.pages, bytes, texts));
    }
    let mut written: Vec<(String, FileSeal)> = Vec::with_capacity(prepared.len());
    for (_, _, bytes, _) in &prepared {
        let file_id = Uuid::now_v7().to_string();
        match context.files.write_bytes(&file_id, bytes) {
            Ok(seal) => written.push((file_id, seal)),
            Err(error) => {
                discard(context, &written);
                return Err(CommandError::failed::<C>(error.to_string()));
            }
        }
    }
    let stored = context.store.command::<C, _>(|store| {
        store.transaction(|tx| {
            for ((document, pages, _, texts), (file_id, seal)) in prepared.iter().zip(&written) {
                if let Some(folder_id) = &document.folder_id
                    && !folder_exists(tx, folder_id)?
                {
                    return Ok(Err(Refusal::FolderNotFound));
                }
                insert_file(tx, file_id, PDF_FILE, seal, "complete", document.created_at)?;
                insert_imported(tx, document, file_id, pages, texts)?;
            }
            Ok(Ok(()))
        })
    });
    match stored {
        Ok(Ok(())) => Ok(Ok(prepared.into_iter().map(|(document, _, _, _)| document).collect())),
        Ok(Err(refusal)) => {
            discard(context, &written);
            Ok(Err(refusal))
        }
        Err(error) => {
            discard(context, &written);
            Err(error)
        }
    }
}

fn discard(context: &ScanContext, written: &[(String, FileSeal)]) {
    for (file_id, _) in written {
        let _ = context.files.remove(file_id);
    }
}

fn insert_imported(
    connection: &Connection,
    document: &Document,
    file_id: &str,
    pages: &[PageSize],
    texts: &[String],
) -> Result<(), StorageError> {
    connection.execute(
        "INSERT INTO scan_documents (id, folder_id, title, kind, source_pdf_file_id, page_count, created_at, changed_at) \
         VALUES (?1, ?2, ?3, 'imported_pdf', ?4, ?5, ?6, ?7);",
        params![
            document.id,
            document.folder_id,
            document.title,
            file_id,
            document.page_count,
            document.created_at,
            document.changed_at
        ],
    )?;
    for (position, size) in pages.iter().enumerate() {
        let (width, height) = pixel_size(*size);
        let index = i64::try_from(position).unwrap_or(i64::MAX);
        let page_id = Uuid::now_v7().to_string();
        connection.execute(
            "INSERT INTO scan_pages (id, document_id, position, source_page_index, width, height) \
             VALUES (?1, ?2, ?3, ?3, ?4, ?5);",
            params![page_id, document.id, index, width, height],
        )?;
        let own = texts.get(position).map(|text| normalised(text)).unwrap_or_default();
        if !own.is_empty() {
            connection.execute(
                "INSERT INTO scan_search (document_id, page_id, source, normalised_text) VALUES (?1, ?2, 'pdf', ?3);",
                params![document.id, page_id, own],
            )?;
        }
    }
    Ok(())
}

pub(super) fn pixel_size(size: PageSize) -> (u32, u32) {
    let longest = size.width.max(size.height);
    let scale = PDF_PAGE_SIDE as f32 / longest;
    let side = |points: f32| ((points * scale).round() as u32).clamp(1, PDF_PAGE_SIDE);
    (side(size.width), side(size.height))
}

fn read_bounded(path: &str) -> Result<Vec<u8>, Refusal> {
    let file = File::open(path).map_err(|_| Refusal::ImageNotFound)?;
    let metadata = file.metadata().map_err(|_| Refusal::ImageNotFound)?;
    if !metadata.is_file() {
        return Err(Refusal::ImageNotFound);
    }
    if metadata.len() > MAX_PDF_BYTES {
        return Err(Refusal::PdfTooLarge);
    }
    let mut bytes = Vec::new();
    file.take(MAX_PDF_BYTES + 1)
        .read_to_end(&mut bytes)
        .map_err(|_| Refusal::DamagedPdf)?;
    if u64::try_from(bytes.len()).unwrap_or(u64::MAX) > MAX_PDF_BYTES {
        return Err(Refusal::PdfTooLarge);
    }
    Ok(bytes)
}

pub(super) fn refusal_for(error: PdfError) -> Refusal {
    match error {
        PdfError::NotPdf => Refusal::UnsupportedPdf,
        PdfError::Protected => Refusal::ProtectedPdf,
        PdfError::TooManyPages { .. } => Refusal::PdfTooManyPages,
        _ => Refusal::DamagedPdf,
    }
}

pub(super) fn source_pdf<C: Command>(
    context: &ScanContext,
    document_id: &str,
) -> Result<Outcome<Vec<u8>>, CommandError> {
    let stored = context.store.command::<C, _>(|store| {
        Ok(store
            .connection()
            .query_row(
                "SELECT f.id, f.file_key FROM scan_documents d JOIN scan_files f ON f.id = d.source_pdf_file_id \
                 WHERE d.id = ?1;",
                params![document_id],
                |row| Ok((row.get::<_, String>(0)?, row.get::<_, Vec<u8>>(1)?)),
            )
            .optional()?)
    })?;
    let Some((file_id, key)) = stored else {
        return Ok(Err(Refusal::DamagedPdf));
    };
    let key = FileKey::from_bytes(&key).map_err(|error| CommandError::failed::<C>(error.to_string()))?;
    Ok(context
        .files
        .read_to_vec(&file_id, &key)
        .map_err(|_| Refusal::DamagedPdf))
}
