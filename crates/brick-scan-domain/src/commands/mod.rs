mod folder;

use std::time::{SystemTime, UNIX_EPOCH};

use brick_engine::{CommandBus, CommandError, SharedStore};

pub use folder::{
    CreateFolder, DeleteFolder, Folder, FolderDocuments, ListFolders, MAX_FOLDER_NAME_CHARS, RenameFolder,
};

pub fn register(bus: &mut CommandBus, store: &SharedStore) -> Result<(), CommandError> {
    let s = store.clone();
    bus.register(move |command: CreateFolder| folder::create_folder(&s, command))?;
    let s = store.clone();
    bus.register(move |_: ListFolders| folder::list_folders(&s))?;
    let s = store.clone();
    bus.register(move |command: RenameFolder| folder::rename_folder(&s, command))?;
    let s = store.clone();
    bus.register(move |command: DeleteFolder| folder::delete_folder(&s, command))?;
    Ok(())
}

fn now() -> i64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map_or(0, |d| i64::try_from(d.as_secs()).unwrap_or(i64::MAX))
}
