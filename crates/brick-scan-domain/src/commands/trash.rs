use brick_engine::sql::{Connection, OptionalExtension, params};
use brick_engine::{Command, CommandError, StorageError};

use super::context::ScanContext;
use super::document::{DOCUMENT_COLUMNS, Document, document_from, folder_exists};
use super::files::{orphan_document_files, remove_files};
use super::refusal::{Outcome, Refusal};
use super::text::forget_lost_text;

pub const KEEP_DELETED_DAYS: i64 = 30;
const DAY: i64 = 24 * 60 * 60;

#[derive(Debug, Clone, PartialEq)]
pub struct DeletedDocument {
    pub document: Document,
    pub deleted_at: i64,
    pub days_left: u32,
}

#[derive(Debug, Clone, PartialEq)]
pub struct Restored {
    pub document: Document,
    pub folder_missing: bool,
}

pub struct ListDeleted {
    pub now: i64,
}

impl Command for ListDeleted {
    const NAME: &'static str = "scan.trash.list";
    type Output = Vec<DeletedDocument>;
}

pub struct RestoreDeleted {
    pub id: String,
}

impl Command for RestoreDeleted {
    const NAME: &'static str = "scan.trash.restore";
    type Output = Outcome<Restored>;
}

pub struct PurgeDeleted {
    pub id: Option<String>,
}

impl Command for PurgeDeleted {
    const NAME: &'static str = "scan.trash.purge";
    type Output = Outcome<u32>;
}

pub struct PurgeExpired {
    pub now: i64,
}

impl Command for PurgeExpired {
    const NAME: &'static str = "scan.trash.purge_expired";
    type Output = u32;
}

pub(super) fn list_deleted(context: &ScanContext, command: &ListDeleted) -> Result<Vec<DeletedDocument>, CommandError> {
    let time = command.now;
    context.store.command::<ListDeleted, _>(|store| {
        let mut statement = store.connection().prepare(&format!(
            "SELECT {DOCUMENT_COLUMNS}, deleted_at FROM scan_documents WHERE deleted_at IS NOT NULL \
             ORDER BY deleted_at DESC, id DESC;"
        ))?;
        let listed = statement
            .query_map([], |row| {
                let deleted_at: i64 = row.get(9)?;
                Ok(DeletedDocument {
                    document: document_from(row)?,
                    deleted_at,
                    days_left: days_left(deleted_at, time),
                })
            })?
            .collect::<Result<Vec<_>, _>>()?;
        Ok(listed)
    })
}

fn days_left(deleted_at: i64, time: i64) -> u32 {
    let remaining = deleted_at.saturating_add(KEEP_DELETED_DAYS * DAY).saturating_sub(time);
    let remaining = u64::try_from(remaining).unwrap_or(0);
    u32::try_from(remaining.div_ceil(DAY.unsigned_abs())).unwrap_or(u32::MAX)
}

pub(super) fn restore_deleted(
    context: &ScanContext,
    command: &RestoreDeleted,
) -> Result<Outcome<Restored>, CommandError> {
    context.store.command::<RestoreDeleted, _>(|store| {
        store.transaction(|tx| {
            let from: Option<Option<String>> = tx
                .query_row(
                    "SELECT deleted_from_folder_id FROM scan_documents WHERE id = ?1 AND deleted_at IS NOT NULL;",
                    params![command.id],
                    |row| row.get(0),
                )
                .optional()?;
            let Some(from) = from else {
                return Ok(Err(Refusal::DocumentNotFound));
            };
            let had_folder = from.is_some();
            let folder = match from {
                Some(folder) if folder_exists(tx, &folder)? => Some(folder),
                _ => None,
            };
            tx.execute(
                "UPDATE scan_documents SET deleted_at = NULL, deleted_from_folder_id = NULL, folder_id = ?2 \
                 WHERE id = ?1;",
                params![command.id, folder],
            )?;
            let document = tx.query_row(
                &format!("SELECT {DOCUMENT_COLUMNS} FROM scan_documents WHERE id = ?1;"),
                params![command.id],
                document_from,
            )?;
            Ok(Ok(Restored {
                document,
                folder_missing: had_folder && folder.is_none(),
            }))
        })
    })
}

pub(super) fn purge_deleted(context: &ScanContext, command: &PurgeDeleted) -> Result<Outcome<u32>, CommandError> {
    let chosen = context.store.command::<PurgeDeleted, _>(|store| {
        let connection = store.connection();
        let ids = deleted_ids(connection)?;
        Ok(match &command.id {
            None => Ok(ids),
            Some(id) if ids.contains(id) => Ok(vec![id.clone()]),
            Some(_) => Err(Refusal::DocumentNotFound),
        })
    })?;
    match chosen {
        Ok(ids) => remove_for_good::<PurgeDeleted>(context, &ids).map(Ok),
        Err(refusal) => Ok(Err(refusal)),
    }
}

pub(super) fn purge_expired(context: &ScanContext, command: &PurgeExpired) -> Result<u32, CommandError> {
    let cutoff = command.now.saturating_sub(KEEP_DELETED_DAYS * DAY);
    let ids = context.store.command::<PurgeExpired, _>(|store| {
        let mut statement = store
            .connection()
            .prepare("SELECT id FROM scan_documents WHERE deleted_at IS NOT NULL AND deleted_at <= ?1;")?;
        let ids = statement
            .query_map(params![cutoff], |row| row.get(0))?
            .collect::<Result<Vec<String>, _>>()?;
        Ok(ids)
    })?;
    remove_for_good::<PurgeExpired>(context, &ids)
}

fn deleted_ids(connection: &Connection) -> Result<Vec<String>, StorageError> {
    let mut statement = connection.prepare("SELECT id FROM scan_documents WHERE deleted_at IS NOT NULL;")?;
    let ids = statement
        .query_map([], |row| row.get(0))?
        .collect::<Result<Vec<String>, _>>()?;
    Ok(ids)
}

fn remove_for_good<C: Command>(context: &ScanContext, ids: &[String]) -> Result<u32, CommandError> {
    let orphaned = context.store.command::<C, _>(|store| {
        store.transaction(|tx| {
            let mut orphaned = Vec::new();
            for id in ids {
                orphaned.extend(orphan_document_files(tx, id)?);
                tx.execute(
                    "DELETE FROM scan_documents WHERE id = ?1 AND deleted_at IS NOT NULL;",
                    params![id],
                )?;
            }
            forget_lost_text(tx)?;
            Ok(orphaned)
        })
    })?;
    remove_files(context, &orphaned)?;
    Ok(u32::try_from(ids.len()).unwrap_or(u32::MAX))
}
