use std::path::Path;

use brick_engine::{Engine, EngineError, StorageKey};
use flutter_rust_bridge::frb;

use crate::commands::{CreateFolder, DeleteFolder, Folder, FolderDocuments, ListFolders, RenameFolder, register};
use crate::schema::SCAN_SCHEMA;

#[derive(Debug, Clone)]
pub struct ScanFailure {
    pub code: String,
    pub message: String,
}

impl ScanFailure {
    fn folder_not_found() -> Self {
        Self {
            code: "scan.folder.not_found".to_owned(),
            message: "no folder has this id".to_owned(),
        }
    }
}

impl From<EngineError> for ScanFailure {
    fn from(error: EngineError) -> Self {
        Self {
            code: error.code().to_owned(),
            message: error.to_string(),
        }
    }
}

#[derive(Debug, Clone)]
pub struct ScanFolder {
    pub id: String,
    pub name: String,
    pub created_at: i64,
}

impl From<Folder> for ScanFolder {
    fn from(folder: Folder) -> Self {
        Self {
            id: folder.id,
            name: folder.name,
            created_at: folder.created_at,
        }
    }
}

#[frb(opaque)]
pub struct ScanEngine {
    engine: Engine,
}

impl ScanEngine {
    pub fn open(database_path: String, key: Vec<u8>) -> Result<ScanEngine, ScanFailure> {
        let key = StorageKey::from_bytes(&key).map_err(EngineError::from)?;
        let engine = Engine::builder()
            .schema(SCAN_SCHEMA)
            .commands(register)
            .open(Path::new(&database_path), &key)?;
        Ok(Self { engine })
    }

    pub fn create_folder(&self, name: String) -> Result<ScanFolder, ScanFailure> {
        Ok(self.engine.dispatch(CreateFolder { name })?.into())
    }

    pub fn list_folders(&self) -> Result<Vec<ScanFolder>, ScanFailure> {
        Ok(self
            .engine
            .dispatch(ListFolders)?
            .into_iter()
            .map(ScanFolder::from)
            .collect())
    }

    pub fn rename_folder(&self, id: String, name: String) -> Result<ScanFolder, ScanFailure> {
        self.engine
            .dispatch(RenameFolder { id, name })?
            .map(ScanFolder::from)
            .ok_or_else(ScanFailure::folder_not_found)
    }

    pub fn delete_folder(&self, id: String, delete_documents: bool) -> Result<(), ScanFailure> {
        let documents = if delete_documents {
            FolderDocuments::Delete
        } else {
            FolderDocuments::MoveOut
        };
        let deleted = self.engine.dispatch(DeleteFolder { id, documents })?;
        if deleted {
            Ok(())
        } else {
            Err(ScanFailure::folder_not_found())
        }
    }

    #[frb(sync)]
    pub fn command_names(&self) -> Vec<String> {
        self.engine.command_names().into_iter().map(str::to_owned).collect()
    }
}
