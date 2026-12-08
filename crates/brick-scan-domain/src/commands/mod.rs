mod context;
mod document;
mod files;
mod folder;
mod import;
mod refusal;
mod rows;

use std::time::{SystemTime, UNIX_EPOCH};

use brick_engine::{CommandBus, CommandError};

pub use context::ScanContext;
pub use document::{
    CreateDocument, DeleteDocument, Document, DocumentDetail, DocumentKind, GetDocument, ListDocuments, MAX_PAGES,
    MAX_TITLE_CHARS, MoveDocument, NewPage, Page, RenameDocument,
};
pub use files::SweepFiles;
pub use folder::{
    CreateFolder, DeleteFolder, Folder, FolderDocuments, ListFolders, MAX_FOLDER_NAME_CHARS, RenameFolder,
};
pub use import::{ImportImage, ImportedImage};
pub use refusal::{Outcome, Refusal};

pub fn register(bus: &mut CommandBus, context: &ScanContext) -> Result<(), CommandError> {
    let c = context.clone();
    bus.register(move |command: CreateFolder| folder::create_folder(&c.store, command))?;
    let c = context.clone();
    bus.register(move |_: ListFolders| folder::list_folders(&c.store))?;
    let c = context.clone();
    bus.register(move |command: RenameFolder| folder::rename_folder(&c.store, command))?;
    let c = context.clone();
    bus.register(move |command: DeleteFolder| folder::delete_folder(&c, command))?;
    let c = context.clone();
    bus.register(move |command: ImportImage| import::import_image(&c, command))?;
    let c = context.clone();
    bus.register(move |command: CreateDocument| document::create_document(&c, command))?;
    let c = context.clone();
    bus.register(move |command: ListDocuments| document::list_documents(&c, command))?;
    let c = context.clone();
    bus.register(move |command: GetDocument| document::get_document(&c, command))?;
    let c = context.clone();
    bus.register(move |command: RenameDocument| document::rename_document(&c, command))?;
    let c = context.clone();
    bus.register(move |command: MoveDocument| document::move_document(&c, command))?;
    let c = context.clone();
    bus.register(move |command: DeleteDocument| document::delete_document(&c, command))?;
    let c = context.clone();
    bus.register(move |_: SweepFiles| files::sweep(&c))?;
    Ok(())
}

fn now() -> i64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map_or(0, |d| i64::try_from(d.as_secs()).unwrap_or(i64::MAX))
}
