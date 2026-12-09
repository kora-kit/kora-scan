use brick_engine::files::FileSeal;
use brick_engine::sql::{Connection, params};
use brick_engine::{Command, CommandError, StorageError};

use super::context::ScanContext;

pub(super) const ORIGINAL_IMAGE: &str = "original_image";

pub struct SweepFiles;

impl Command for SweepFiles {
    const NAME: &'static str = "scan.storage.sweep";
    type Output = usize;
}

pub(super) fn insert_unclaimed(
    connection: &Connection,
    id: &str,
    kind: &str,
    seal: &FileSeal,
    now: i64,
) -> Result<(), StorageError> {
    insert_file(connection, id, kind, seal, "orphaned", now)
}

pub(super) fn insert_file(
    connection: &Connection,
    id: &str,
    kind: &str,
    seal: &FileSeal,
    state: &str,
    now: i64,
) -> Result<(), StorageError> {
    let size = i64::try_from(seal.size).unwrap_or(i64::MAX);
    connection.execute(
        "INSERT INTO scan_files (id, kind, byte_size, file_key, ciphertext_sha256, state, created_at) \
         VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7);",
        params![
            id,
            kind,
            size,
            seal.key.as_bytes().as_slice(),
            seal.ciphertext_sha256,
            state,
            now
        ],
    )?;
    Ok(())
}

pub(super) fn orphan_document_files(connection: &Connection, document_id: &str) -> Result<Vec<String>, StorageError> {
    let mut statement = connection.prepare(
        "SELECT original_file_id FROM scan_pages WHERE document_id = ?1 \
         UNION SELECT rendered_file_id FROM scan_pages WHERE document_id = ?1 \
         UNION SELECT thumbnail_file_id FROM scan_pages WHERE document_id = ?1 \
         UNION SELECT source_pdf_file_id FROM scan_documents WHERE id = ?1 \
         UNION SELECT c.back_file_id FROM scan_card_sheets c JOIN scan_pages p ON p.id = c.page_id \
         WHERE p.document_id = ?1;",
    )?;
    let ids = statement
        .query_map(params![document_id], |row| row.get::<_, Option<String>>(0))?
        .collect::<Result<Vec<_>, _>>()?
        .into_iter()
        .flatten()
        .collect::<Vec<_>>();
    for id in &ids {
        connection.execute("UPDATE scan_files SET state = 'orphaned' WHERE id = ?1;", params![id])?;
    }
    Ok(ids)
}

pub(super) fn remove_files(context: &ScanContext, ids: &[String]) -> Result<usize, CommandError> {
    let mut removed = 0;
    for id in ids {
        if context.files.remove(id).is_err() || context.cache.remove(id).is_err() {
            continue;
        }
        removed += context.store.command::<SweepFiles, _>(|store| {
            Ok(store.connection().execute(
                "DELETE FROM scan_files WHERE id = ?1 AND state <> 'complete';",
                params![id],
            )?)
        })?;
    }
    Ok(removed)
}

pub(super) fn sweep(context: &ScanContext) -> Result<usize, CommandError> {
    context
        .files
        .remove_partials()
        .map_err(|error| CommandError::failed::<SweepFiles>(error.to_string()))?;
    let ids = context.store.command::<SweepFiles, _>(|store| {
        let mut statement = store
            .connection()
            .prepare("SELECT id FROM scan_files WHERE state IN ('writing', 'orphaned');")?;
        let ids = statement
            .query_map([], |row| row.get::<_, String>(0))?
            .collect::<Result<Vec<_>, _>>()?;
        Ok(ids)
    })?;
    remove_files(context, &ids)
}
