pub mod api;
mod commands;
#[allow(
    unsafe_code,
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::panic,
    clippy::unreachable,
    clippy::wildcard_imports,
    clippy::cognitive_complexity
)]
#[rustfmt::skip]
mod frb_generated;
mod schema;

pub use commands::{
    CreateFolder, DeleteFolder, Folder, FolderDocuments, ListFolders, MAX_FOLDER_NAME_CHARS, RenameFolder, register,
};
pub use schema::SCAN_SCHEMA;
