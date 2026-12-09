use std::collections::HashSet;

use brick_engine::sql::{Connection, OptionalExtension, params};
use brick_engine::{Command, CommandError, StorageError};

use super::context::ScanContext;
use super::document::{DOCUMENT_COLUMNS, document_from, folder_exists};
use super::now;
use super::refusal::{Outcome, Refusal};
use super::trash::Restored;

pub const MAX_BATCH_DOCUMENTS: usize = 10_000;

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct MovedDocument {
    pub id: String,
    pub previous_folder_id: Option<String>,
}

pub struct MoveDocuments {
    pub ids: Vec<String>,
    pub folder_id: Option<String>,
}

impl Command for MoveDocuments {
    const NAME: &'static str = "scan.document.move_many";
    type Output = Outcome<Vec<MovedDocument>>;
}

pub struct DeleteDocuments {
    pub ids: Vec<String>,
}

impl Command for DeleteDocuments {
    const NAME: &'static str = "scan.document.delete_many";
    type Output = Outcome<u32>;
}

pub struct RestoreDocuments {
    pub ids: Vec<String>,
}

impl Command for RestoreDocuments {
    const NAME: &'static str = "scan.trash.restore_many";
    type Output = Outcome<Vec<Restored>>;
}

fn distinct<C: Command>(ids: Vec<String>) -> Result<Vec<String>, CommandError> {
    if ids.is_empty() || ids.len() > MAX_BATCH_DOCUMENTS {
        return Err(CommandError::invalid::<C>("document count out of range"));
    }
    let mut seen = HashSet::new();
    Ok(ids.into_iter().filter(|id| seen.insert(id.clone())).collect())
}

fn live_folder(connection: &Connection, id: &str) -> Result<Option<Option<String>>, StorageError> {
    Ok(connection
        .query_row(
            "SELECT folder_id FROM scan_documents WHERE id = ?1 AND deleted_at IS NULL;",
            params![id],
            |row| row.get(0),
        )
        .optional()?)
}

fn deleted_from(connection: &Connection, id: &str) -> Result<Option<Option<String>>, StorageError> {
    Ok(connection
        .query_row(
            "SELECT deleted_from_folder_id FROM scan_documents WHERE id = ?1 AND deleted_at IS NOT NULL;",
            params![id],
            |row| row.get(0),
        )
        .optional()?)
}

pub(super) fn move_documents(
    context: &ScanContext,
    command: MoveDocuments,
) -> Result<Outcome<Vec<MovedDocument>>, CommandError> {
    let ids = distinct::<MoveDocuments>(command.ids)?;
    let target = command.folder_id;
    context.store.command::<MoveDocuments, _>(|store| {
        store.transaction(|tx| {
            if let Some(folder) = &target
                && !folder_exists(tx, folder)?
            {
                return Ok(Err(Refusal::FolderNotFound));
            }
            let mut moved = Vec::with_capacity(ids.len());
            for id in &ids {
                let Some(previous) = live_folder(tx, id)? else {
                    return Ok(Err(Refusal::DocumentNotFound));
                };
                moved.push(MovedDocument {
                    id: id.clone(),
                    previous_folder_id: previous,
                });
            }
            let time = now();
            for entry in &moved {
                if entry.previous_folder_id != target {
                    tx.execute(
                        "UPDATE scan_documents SET folder_id = ?2, changed_at = ?3 WHERE id = ?1;",
                        params![entry.id, target, time],
                    )?;
                }
            }
            Ok(Ok(moved))
        })
    })
}

pub(super) fn delete_documents(context: &ScanContext, command: DeleteDocuments) -> Result<Outcome<u32>, CommandError> {
    let ids = distinct::<DeleteDocuments>(command.ids)?;
    context.store.command::<DeleteDocuments, _>(|store| {
        store.transaction(|tx| {
            for id in &ids {
                if live_folder(tx, id)?.is_none() {
                    return Ok(Err(Refusal::DocumentNotFound));
                }
            }
            let time = now();
            let mut count = 0_u32;
            for id in &ids {
                count = count.saturating_add(u32::try_from(tx.execute(
                    "UPDATE scan_documents SET deleted_at = ?2, deleted_from_folder_id = folder_id, folder_id = NULL \
                     WHERE id = ?1 AND deleted_at IS NULL;",
                    params![id, time],
                )?)
                .unwrap_or(0));
            }
            Ok(Ok(count))
        })
    })
}

pub(super) fn restore_documents(
    context: &ScanContext,
    command: RestoreDocuments,
) -> Result<Outcome<Vec<Restored>>, CommandError> {
    let ids = distinct::<RestoreDocuments>(command.ids)?;
    context.store.command::<RestoreDocuments, _>(|store| {
        store.transaction(|tx| {
            let mut origins = Vec::with_capacity(ids.len());
            for id in &ids {
                let Some(from) = deleted_from(tx, id)? else {
                    return Ok(Err(Refusal::DocumentNotFound));
                };
                let folder = match &from {
                    Some(folder) if folder_exists(tx, folder)? => Some(folder.clone()),
                    _ => None,
                };
                origins.push((id, from.is_some() && folder.is_none(), folder));
            }
            let mut restored = Vec::with_capacity(origins.len());
            for (id, folder_missing, folder) in origins {
                tx.execute(
                    "UPDATE scan_documents SET deleted_at = NULL, deleted_from_folder_id = NULL, folder_id = ?2 \
                     WHERE id = ?1;",
                    params![id, folder],
                )?;
                let document = tx.query_row(
                    &format!("SELECT {DOCUMENT_COLUMNS} FROM scan_documents WHERE id = ?1;"),
                    params![id],
                    document_from,
                )?;
                restored.push(Restored {
                    document,
                    folder_missing,
                });
            }
            Ok(Ok(restored))
        })
    })
}
