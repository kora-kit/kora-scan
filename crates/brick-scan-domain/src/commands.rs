use std::time::{SystemTime, UNIX_EPOCH};

use brick_engine::sql::{ErrorCode, params};
use brick_engine::{Command, CommandBus, CommandError, SharedStore, StorageError};
use uuid::Uuid;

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

pub fn register(bus: &mut CommandBus, store: &SharedStore) -> Result<(), CommandError> {
    let s = store.clone();
    bus.register(move |command: CreateFolder| create_folder(&s, command))?;
    let s = store.clone();
    bus.register(move |_: ListFolders| list_folders(&s))?;
    Ok(())
}

fn create_folder(store: &SharedStore, command: CreateFolder) -> Result<Folder, CommandError> {
    let name = command.name.trim().to_owned();
    if name.is_empty() {
        return Err(CommandError::invalid::<CreateFolder>("a folder needs a name"));
    }
    if name.chars().count() > MAX_FOLDER_NAME_CHARS {
        return Err(CommandError::invalid::<CreateFolder>(
            "a folder name is at most 80 characters",
        ));
    }
    let folder = Folder {
        id: Uuid::now_v7().to_string(),
        name,
        created_at: now(),
    };
    let inserted = store.command::<CreateFolder, _>(|store| {
        match store.connection().execute(
            "INSERT INTO scan_folders (id, name, created_at) VALUES (?1, ?2, ?3);",
            params![folder.id, folder.name, folder.created_at],
        ) {
            Ok(_) => Ok(true),
            Err(error) if error.sqlite_error_code() == Some(ErrorCode::ConstraintViolation) => Ok(false),
            Err(error) => Err(StorageError::from(error)),
        }
    })?;
    if inserted {
        Ok(folder)
    } else {
        Err(CommandError::invalid::<CreateFolder>(
            "a folder with this name already exists",
        ))
    }
}

fn list_folders(store: &SharedStore) -> Result<Vec<Folder>, CommandError> {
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

fn now() -> i64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map_or(0, |d| i64::try_from(d.as_secs()).unwrap_or(i64::MAX))
}
