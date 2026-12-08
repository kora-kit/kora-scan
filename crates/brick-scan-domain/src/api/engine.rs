use std::path::Path;

use brick_engine::{Engine, EngineError, StorageKey};
use flutter_rust_bridge::frb;

use crate::commands::{CreateFolder, Folder, ListFolders, register};
use crate::schema::SCAN_SCHEMA;

#[derive(Debug, Clone)]
pub struct ScanFailure {
    pub code: String,
    pub message: String,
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

    #[frb(sync)]
    pub fn command_names(&self) -> Vec<String> {
        self.engine.command_names().into_iter().map(str::to_owned).collect()
    }
}
