use std::collections::HashMap;

use brick_engine::sql::{Connection, Error as SqlError, ErrorCode, OptionalExtension, params};
use brick_engine::{Command, CommandError, SharedStore, StorageError};
use uuid::Uuid;

use super::context::ScanContext;
use super::document::folder_exists;

use super::now;
use super::refusal::{Outcome, Refusal};

pub const MAX_FOLDER_NAME_CHARS: usize = 80;
pub const MAX_FOLDER_DEPTH: u32 = 8;

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Folder {
    pub id: String,
    pub name: String,
    pub created_at: i64,
    pub parent_id: Option<String>,
    pub depth: u32,
    pub document_count: u32,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum FolderLevel {
    Every,
    Top,
    Inside(String),
}

pub struct CreateFolder {
    pub name: String,
    pub parent_id: Option<String>,
}

impl Command for CreateFolder {
    const NAME: &'static str = "scan.folder.create";
    type Output = Outcome<Folder>;
}

pub struct ListFolders {
    pub level: FolderLevel,
}

impl Command for ListFolders {
    const NAME: &'static str = "scan.folder.list";
    type Output = Outcome<Vec<Folder>>;
}

pub struct RenameFolder {
    pub id: String,
    pub name: String,
}

impl Command for RenameFolder {
    const NAME: &'static str = "scan.folder.rename";
    type Output = Outcome<Folder>;
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct MovedFolder {
    pub folder: Folder,
    pub previous_parent_id: Option<String>,
}

pub struct MoveFolder {
    pub id: String,
    pub parent_id: Option<String>,
}

impl Command for MoveFolder {
    const NAME: &'static str = "scan.folder.move";
    type Output = Outcome<MovedFolder>;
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

const MAX_WALK: u32 = 64;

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

struct Row {
    id: String,
    name: String,
    created_at: i64,
    parent_id: Option<String>,
}

pub(super) struct Tree {
    rows: Vec<Row>,
    parents: HashMap<String, Option<String>>,
    own_counts: HashMap<String, u32>,
}

impl Tree {
    pub(super) fn load(connection: &Connection) -> Result<Self, StorageError> {
        let mut statement = connection
            .prepare("SELECT id, name, created_at, parent_id FROM scan_folders ORDER BY name COLLATE NOCASE, id;")?;
        let rows = statement
            .query_map([], |row| {
                Ok(Row {
                    id: row.get(0)?,
                    name: row.get(1)?,
                    created_at: row.get(2)?,
                    parent_id: row.get(3)?,
                })
            })?
            .collect::<Result<Vec<_>, _>>()?;
        let mut counting = connection.prepare(
            "SELECT folder_id, count(*) FROM scan_documents \
             WHERE folder_id IS NOT NULL AND deleted_at IS NULL GROUP BY folder_id;",
        )?;
        let own_counts = counting
            .query_map([], |row| Ok((row.get::<_, String>(0)?, row.get::<_, u32>(1)?)))?
            .collect::<Result<HashMap<_, _>, _>>()?;
        let parents = rows.iter().map(|r| (r.id.clone(), r.parent_id.clone())).collect();
        Ok(Self {
            rows,
            parents,
            own_counts,
        })
    }

    pub(super) fn contains(&self, id: &str) -> bool {
        self.parents.contains_key(id)
    }

    pub(super) fn depth(&self, id: &str) -> u32 {
        let mut depth = 0;
        let mut current = Some(id.to_owned());
        while let Some(at) = current {
            if depth >= MAX_WALK {
                break;
            }
            depth += 1;
            current = self.parents.get(&at).cloned().flatten();
        }
        depth
    }

    pub(super) fn is_within(&self, id: &str, ancestor: &str) -> bool {
        let mut current = Some(id.to_owned());
        let mut steps = 0;
        while let Some(at) = current {
            if at == ancestor {
                return true;
            }
            steps += 1;
            if steps > MAX_WALK {
                return false;
            }
            current = self.parents.get(&at).cloned().flatten();
        }
        false
    }

    pub(super) fn subtree(&self, root: &str) -> Vec<String> {
        self.rows
            .iter()
            .filter(|r| self.is_within(&r.id, root))
            .map(|r| r.id.clone())
            .collect()
    }

    fn height(&self, root: &str) -> u32 {
        let base = self.depth(root);
        self.subtree(root)
            .iter()
            .map(|id| self.depth(id).saturating_sub(base).saturating_add(1))
            .max()
            .unwrap_or(1)
    }

    fn folder(&self, row: &Row) -> Folder {
        let document_count = self
            .subtree(&row.id)
            .iter()
            .map(|id| self.own_counts.get(id).copied().unwrap_or(0))
            .fold(0_u32, u32::saturating_add);
        Folder {
            id: row.id.clone(),
            name: row.name.clone(),
            created_at: row.created_at,
            parent_id: row.parent_id.clone(),
            depth: self.depth(&row.id),
            document_count,
        }
    }

    pub(super) fn folders(&self, level: &FolderLevel) -> Vec<Folder> {
        self.rows
            .iter()
            .filter(|r| match level {
                FolderLevel::Every => true,
                FolderLevel::Top => r.parent_id.is_none(),
                FolderLevel::Inside(parent) => r.parent_id.as_deref() == Some(parent.as_str()),
            })
            .map(|r| self.folder(r))
            .collect()
    }

    fn find(&self, id: &str) -> Option<Folder> {
        self.rows.iter().find(|r| r.id == id).map(|r| self.folder(r))
    }
}

pub(super) fn read_folder(connection: &Connection, id: &str) -> Result<Option<Folder>, StorageError> {
    Ok(Tree::load(connection)?.find(id))
}

fn name_taken(
    connection: &Connection,
    parent_id: Option<&str>,
    name: &str,
    except: &str,
) -> Result<bool, StorageError> {
    Ok(connection
        .query_row(
            "SELECT 1 FROM scan_folders WHERE ifnull(parent_id, '') = ifnull(?1, '') \
             AND name = ?2 COLLATE NOCASE AND id <> ?3;",
            params![parent_id, name, except],
            |_| Ok(()),
        )
        .optional()?
        .is_some())
}

pub(super) fn create_folder(store: &SharedStore, command: CreateFolder) -> Result<Outcome<Folder>, CommandError> {
    let name = folder_name::<CreateFolder>(&command.name)?;
    let id = Uuid::now_v7().to_string();
    store.command::<CreateFolder, _>(|store| {
        store.transaction(|tx| {
            if let Some(parent) = &command.parent_id {
                let tree = Tree::load(tx)?;
                if !tree.contains(parent) {
                    return Ok(Err(Refusal::FolderNotFound));
                }
                if tree.depth(parent) >= MAX_FOLDER_DEPTH {
                    return Ok(Err(Refusal::FolderTooDeep));
                }
            }
            let inserted = unless_name_taken(tx.execute(
                "INSERT INTO scan_folders (id, name, created_at, parent_id) VALUES (?1, ?2, ?3, ?4);",
                params![id, name, now(), command.parent_id],
            ))?;
            if inserted.is_none() {
                return Ok(Err(Refusal::FolderNameTaken));
            }
            Ok(read_folder(tx, &id)?.ok_or(Refusal::FolderNotFound))
        })
    })
}

pub(super) fn all_folders(store: &SharedStore) -> Result<Vec<Folder>, CommandError> {
    store.command::<ListFolders, _>(|store| Ok(Tree::load(store.connection())?.folders(&FolderLevel::Every)))
}

pub(super) fn list_folders(store: &SharedStore, command: &ListFolders) -> Result<Outcome<Vec<Folder>>, CommandError> {
    store.command::<ListFolders, _>(|store| {
        let tree = Tree::load(store.connection())?;
        if let FolderLevel::Inside(parent) = &command.level
            && !tree.contains(parent)
        {
            return Ok(Err(Refusal::FolderNotFound));
        }
        Ok(Ok(tree.folders(&command.level)))
    })
}

pub(super) fn rename_folder(store: &SharedStore, command: RenameFolder) -> Result<Outcome<Folder>, CommandError> {
    let name = folder_name::<RenameFolder>(&command.name)?;
    store.command::<RenameFolder, _>(|store| {
        store.transaction(|tx| {
            let renamed = unless_name_taken(tx.execute(
                "UPDATE scan_folders SET name = ?2 WHERE id = ?1;",
                params![command.id, name],
            ))?;
            match renamed {
                None => Ok(Err(Refusal::FolderNameTaken)),
                Some(0) => Ok(Err(Refusal::FolderNotFound)),
                Some(_) => Ok(read_folder(tx, &command.id)?.ok_or(Refusal::FolderNotFound)),
            }
        })
    })
}

pub(super) fn move_folder(store: &SharedStore, command: MoveFolder) -> Result<Outcome<MovedFolder>, CommandError> {
    let MoveFolder { id, parent_id } = command;
    store.command::<MoveFolder, _>(|store| {
        store.transaction(|tx| {
            let tree = Tree::load(tx)?;
            let Some(folder) = tree.find(&id) else {
                return Ok(Err(Refusal::FolderNotFound));
            };
            let target_depth = match &parent_id {
                None => 0,
                Some(parent) if !tree.contains(parent) => return Ok(Err(Refusal::FolderNotFound)),
                Some(parent) if tree.is_within(parent, &id) => return Ok(Err(Refusal::FolderIntoItself)),
                Some(parent) => tree.depth(parent),
            };
            if target_depth.saturating_add(tree.height(&id)) > MAX_FOLDER_DEPTH {
                return Ok(Err(Refusal::FolderTooDeep));
            }
            let previous_parent_id = folder.parent_id.clone();
            if previous_parent_id == parent_id {
                return Ok(Ok(MovedFolder {
                    folder,
                    previous_parent_id,
                }));
            }
            if name_taken(tx, parent_id.as_deref(), &folder.name, &id)? {
                return Ok(Err(Refusal::FolderNameTaken));
            }
            tx.execute(
                "UPDATE scan_folders SET parent_id = ?2 WHERE id = ?1;",
                params![id, parent_id],
            )?;
            Ok(read_folder(tx, &id)?
                .map(|folder| MovedFolder {
                    folder,
                    previous_parent_id,
                })
                .ok_or(Refusal::FolderNotFound))
        })
    })
}

pub(super) fn delete_folder(context: &ScanContext, command: DeleteFolder) -> Result<Outcome<()>, CommandError> {
    let DeleteFolder { id, documents } = command;
    context.store.command::<DeleteFolder, _>(|store| {
        store.transaction(|tx| {
            if !folder_exists(tx, &id)? {
                return Ok(Err(Refusal::FolderNotFound));
            }
            let tree = Tree::load(tx)?;
            match documents {
                FolderDocuments::MoveOut => move_contents_up(tx, &tree, &id),
                FolderDocuments::Delete => delete_with_contents(tx, &tree, &id),
            }
        })
    })
}

fn move_contents_up(tx: &Connection, tree: &Tree, id: &str) -> Result<Outcome<()>, StorageError> {
    let parent = tree.parents.get(id).cloned().flatten();
    let children = tree.folders(&FolderLevel::Inside(id.to_owned()));
    for child in &children {
        if name_taken(tx, parent.as_deref(), &child.name, id)? {
            return Ok(Err(Refusal::FolderNameTaken));
        }
    }
    tx.execute("UPDATE scan_folders SET name = id WHERE id = ?1;", params![id])?;
    tx.execute(
        "UPDATE scan_folders SET parent_id = ?2 WHERE parent_id = ?1;",
        params![id, parent],
    )?;
    tx.execute(
        "UPDATE scan_documents SET folder_id = ?2 WHERE folder_id = ?1;",
        params![id, parent],
    )?;
    tx.execute("DELETE FROM scan_folders WHERE id = ?1;", params![id])?;
    Ok(Ok(()))
}

fn delete_with_contents(tx: &Connection, tree: &Tree, id: &str) -> Result<Outcome<()>, StorageError> {
    let mut doomed = tree.subtree(id);
    doomed.sort_by_key(|folder| std::cmp::Reverse(tree.depth(folder)));
    let time = now();
    for folder in &doomed {
        tx.execute(
            "UPDATE scan_documents SET deleted_at = ?2, deleted_from_folder_id = folder_id, folder_id = NULL \
             WHERE folder_id = ?1;",
            params![folder, time],
        )?;
    }
    for folder in &doomed {
        tx.execute("DELETE FROM scan_folders WHERE id = ?1;", params![folder])?;
    }
    Ok(Ok(()))
}
