use brick_engine::sql::{Connection, Error as SqlError, ErrorCode, OptionalExtension, params};
use brick_engine::{Command, CommandError, SharedStore, StorageError};
use uuid::Uuid;

use super::context::ScanContext;
use super::document::folder_exists;
use super::files::{orphan_document_files, remove_files};
use super::now;
use super::refusal::{Outcome, Refusal};

pub const MAX_FOLDER_NAME_CHARS: usize = 80;

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Folder {
    pub id: String,
    pub name: String,
    pub created_at: i64,
}

pub struct CreateFolder {
    pub name: String,
}

impl Command for CreateFolder {
    const NAME: &'static str = "scan.folder.create";
    type Output = Folder;
}

pub struct ListFolders;

impl Command for ListFolders {
    const NAME: &'static str = "scan.folder.list";
    type Output = Vec<Folder>;
}

pub struct RenameFolder {
    pub id: String,
    pub name: String,
}

impl Command for RenameFolder {
    const NAME: &'static str = "scan.folder.rename";
    type Output = Outcome<Folder>;
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum FolderDocuments {
    Delete,
    MoveOut,
}

pub struct DeleteFolder {
    pub id: String,
    pub documents: FolderDocuments,
}

impl Command for DeleteFolder {
    const NAME: &'static str = "scan.folder.delete";
    type Output = Outcome<()>;
}

const NAME_TAKEN: &str = "a folder with this name already exists";

fn folder_name<C: Command>(raw: &str) -> Result<String, CommandError> {
    let name = raw.trim();
    if name.is_empty() {
        return Err(CommandError::invalid::<C>("a folder needs a name"));
    }
    if name.chars().count() > MAX_FOLDER_NAME_CHARS {
        return Err(CommandError::invalid::<C>("a folder name is at most 80 characters"));
    }
    Ok(name.to_owned())
}

fn unless_name_taken<T>(result: Result<T, SqlError>) -> Result<Option<T>, StorageError> {
    match result {
        Ok(value) => Ok(Some(value)),
        Err(error) if error.sqlite_error_code() == Some(ErrorCode::ConstraintViolation) => Ok(None),
        Err(error) => Err(StorageError::from(error)),
    }
}

pub(super) fn create_folder(store: &SharedStore, command: CreateFolder) -> Result<Folder, CommandError> {
    let folder = Folder {
        id: Uuid::now_v7().to_string(),
        name: folder_name::<CreateFolder>(&command.name)?,
        created_at: now(),
    };
    let inserted = store.command::<CreateFolder, _>(|store| {
        unless_name_taken(store.connection().execute(
            "INSERT INTO scan_folders (id, name, created_at) VALUES (?1, ?2, ?3);",
            params![folder.id, folder.name, folder.created_at],
        ))
    })?;
    match inserted {
        Some(_) => Ok(folder),
        None => Err(CommandError::invalid::<CreateFolder>(NAME_TAKEN)),
    }
}

pub(super) fn list_folders(store: &SharedStore) -> Result<Vec<Folder>, CommandError> {
    store.command::<ListFolders, _>(|store| {
        let mut statement = store
            .connection()
            .prepare("SELECT id, name, created_at FROM scan_folders ORDER BY name COLLATE NOCASE;")?;
        let rows = statement
            .query_map([], |row| {
                Ok(Folder {
                    id: row.get(0)?,
                    name: row.get(1)?,
                    created_at: row.get(2)?,
                })
            })?
            .collect::<Result<Vec<_>, _>>()?;
        Ok(rows)
    })
}

pub(super) fn rename_folder(store: &SharedStore, command: RenameFolder) -> Result<Outcome<Folder>, CommandError> {
    let name = folder_name::<RenameFolder>(&command.name)?;
    let renamed = store.command::<RenameFolder, _>(|store| rename_row(store.connection(), &command.id, &name))?;
    match renamed {
        Some(Some(folder)) => Ok(Ok(folder)),
        Some(None) => Ok(Err(Refusal::FolderNotFound)),
        None => Err(CommandError::invalid::<RenameFolder>(NAME_TAKEN)),
    }
}

fn rename_row(connection: &Connection, id: &str, name: &str) -> Result<Option<Option<Folder>>, StorageError> {
    let created_at = unless_name_taken(
        connection
            .query_row(
                "UPDATE scan_folders SET name = ?2 WHERE id = ?1 RETURNING created_at;",
                params![id, name],
                |row| row.get::<_, i64>(0),
            )
            .optional(),
    )?;
    Ok(created_at.map(|created_at| {
        created_at.map(|created_at| Folder {
            id: id.to_owned(),
            name: name.to_owned(),
            created_at,
        })
    }))
}

pub(super) fn delete_folder(context: &ScanContext, command: DeleteFolder) -> Result<Outcome<()>, CommandError> {
    let DeleteFolder { id, documents } = command;
    let orphaned = context.store.command::<DeleteFolder, _>(|store| {
        store.transaction(|tx| {
            if !folder_exists(tx, &id)? {
                return Ok(Err(Refusal::FolderNotFound));
            }
            let mut orphaned = Vec::new();
            match documents {
                FolderDocuments::MoveOut => {
                    tx.execute(
                        "UPDATE scan_documents SET folder_id = NULL WHERE folder_id = ?1;",
                        params![id],
                    )?;
                }
                FolderDocuments::Delete => {
                    let mut statement = tx.prepare("SELECT id FROM scan_documents WHERE folder_id = ?1;")?;
                    let ids = statement
                        .query_map(params![id], |row| row.get::<_, String>(0))?
                        .collect::<Result<Vec<_>, _>>()?;
                    for document_id in ids {
                        orphaned.extend(orphan_document_files(tx, &document_id)?);
                        tx.execute("DELETE FROM scan_documents WHERE id = ?1;", params![document_id])?;
                    }
                }
            }
            tx.execute("DELETE FROM scan_folders WHERE id = ?1;", params![id])?;
            Ok(Ok(orphaned))
        })
    })?;
    match orphaned {
        Ok(ids) => {
            remove_files(context, &ids)?;
            Ok(Ok(()))
        }
        Err(refusal) => Ok(Err(refusal)),
    }
}
