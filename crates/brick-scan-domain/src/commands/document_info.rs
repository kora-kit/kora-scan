use std::collections::BTreeSet;

use brick_engine::sql::{Connection, params};
use brick_engine::{Command, CommandError, StorageError};

use super::context::ScanContext;
use super::document::read_document;
use super::refusal::{Outcome, Refusal};

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct DocumentInfo {
    pub stored_bytes: u64,
    pub languages: Vec<String>,
    pub supported_languages: Vec<String>,
    pub recogniser_version: Option<String>,
    pub markings: u32,
}

pub struct GetDocumentInfo {
    pub document_id: String,
}

impl Command for GetDocumentInfo {
    const NAME: &'static str = "scan.document.info";
    type Output = Outcome<DocumentInfo>;
}

pub(super) fn document_info(
    context: &ScanContext,
    command: &GetDocumentInfo,
) -> Result<Outcome<DocumentInfo>, CommandError> {
    let supported_languages = context
        .recogniser::<GetDocumentInfo>()
        .map(|recogniser| recogniser.languages().iter().map(|&name| name.to_owned()).collect())
        .unwrap_or_default();
    context.store.command::<GetDocumentInfo, _>(|store| {
        let connection = store.connection();
        if read_document(connection, &command.document_id)?.is_none() {
            return Ok(Err(Refusal::DocumentNotFound));
        }
        Ok(Ok(DocumentInfo {
            stored_bytes: stored_bytes(connection, &command.document_id)?,
            languages: languages(connection, &command.document_id)?,
            supported_languages,
            recogniser_version: recogniser_version(connection, &command.document_id)?,
            markings: markings(connection, &command.document_id)?,
        }))
    })
}

fn stored_bytes(connection: &Connection, document_id: &str) -> Result<u64, StorageError> {
    let total: i64 = connection.query_row(
        "SELECT coalesce(sum(f.byte_size), 0) FROM scan_files f WHERE f.id IN ( \
         SELECT original_file_id FROM scan_pages WHERE document_id = ?1 \
         UNION SELECT rendered_file_id FROM scan_pages WHERE document_id = ?1 \
         UNION SELECT thumbnail_file_id FROM scan_pages WHERE document_id = ?1 \
         UNION SELECT source_pdf_file_id FROM scan_documents WHERE id = ?1 \
         UNION SELECT c.back_file_id FROM scan_card_sheets c JOIN scan_pages p ON p.id = c.page_id \
         WHERE p.document_id = ?1);",
        params![document_id],
        |row| row.get(0),
    )?;
    Ok(u64::try_from(total).unwrap_or(0))
}

fn languages(connection: &Connection, document_id: &str) -> Result<Vec<String>, StorageError> {
    let mut statement = connection.prepare(
        "SELECT DISTINCT t.language FROM scan_page_text t JOIN scan_pages p ON p.id = t.page_id \
         WHERE p.document_id = ?1;",
    )?;
    let stored = statement
        .query_map(params![document_id], |row| row.get::<_, String>(0))?
        .collect::<Result<Vec<_>, _>>()?;
    let names: BTreeSet<String> = stored
        .iter()
        .flat_map(|list| list.split(','))
        .map(str::trim)
        .filter(|name| !name.is_empty())
        .map(str::to_owned)
        .collect();
    Ok(names.into_iter().collect())
}

fn recogniser_version(connection: &Connection, document_id: &str) -> Result<Option<String>, StorageError> {
    connection
        .query_row(
            "SELECT max(t.recogniser_version) FROM scan_page_text t JOIN scan_pages p ON p.id = t.page_id \
         WHERE p.document_id = ?1;",
            params![document_id],
            |row| row.get(0),
        )
        .map_err(Into::into)
}

fn markings(connection: &Connection, document_id: &str) -> Result<u32, StorageError> {
    let count: i64 = connection.query_row(
        "SELECT count(*) FROM scan_markings m JOIN scan_pages p ON p.id = m.page_id WHERE p.document_id = ?1;",
        params![document_id],
        |row| row.get(0),
    )?;
    Ok(u32::try_from(count).unwrap_or(u32::MAX))
}
