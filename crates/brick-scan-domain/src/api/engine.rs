use std::path::Path;

use brick_engine::files::FileStore;
use brick_engine::{Command, Engine, EngineError, StorageKey};
use flutter_rust_bridge::frb;

use crate::api::types::{
    ScanCorners, ScanDocument, ScanDocumentDetail, ScanFailure, ScanFolder, ScanImportedImage, ScanNewPage,
};
use crate::commands::{
    CreateDocument, CreateFolder, DeleteDocument, DeleteFolder, FolderDocuments, GetDocument, ImportImage,
    ListDocuments, ListFolders, MoveDocument, NewPage, Outcome, RenameDocument, RenameFolder, ScanContext, SweepFiles,
    register,
};
use crate::schema::SCAN_SCHEMA;

const FILES_FOLDER: &str = "scan-files";

#[frb(opaque)]
pub struct ScanEngine {
    engine: Engine,
}

impl ScanEngine {
    pub fn open(database_path: String, key: Vec<u8>) -> Result<ScanEngine, ScanFailure> {
        let key = StorageKey::from_bytes(&key).map_err(EngineError::from)?;
        let database = Path::new(&database_path);
        let files_root = database.parent().unwrap_or(Path::new(".")).join(FILES_FOLDER);
        let files = FileStore::open(files_root).map_err(EngineError::from)?;
        let engine = Engine::builder()
            .schema(SCAN_SCHEMA)
            .commands(move |bus, store| register(bus, &ScanContext::new(store.clone(), files)))
            .open(database, &key)?;
        engine.dispatch(SweepFiles)?;
        Ok(Self { engine })
    }

    fn outcome<C: Command<Output = Outcome<T>>, T>(&self, command: C) -> Result<T, ScanFailure> {
        Ok(self.engine.dispatch(command)??)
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
        Ok(self.outcome(RenameFolder { id, name })?.into())
    }

    pub fn delete_folder(&self, id: String, delete_documents: bool) -> Result<(), ScanFailure> {
        let documents = if delete_documents {
            FolderDocuments::Delete
        } else {
            FolderDocuments::MoveOut
        };
        self.outcome(DeleteFolder { id, documents })
    }

    pub fn import_image(&self, path: String) -> Result<ScanImportedImage, ScanFailure> {
        Ok(self.outcome(ImportImage { path })?.into())
    }

    pub fn create_document(
        &self,
        folder_id: Option<String>,
        title: String,
        pages: Vec<ScanNewPage>,
    ) -> Result<ScanDocument, ScanFailure> {
        let pages = pages
            .into_iter()
            .map(NewPage::try_from)
            .collect::<Result<Vec<_>, _>>()?;
        Ok(self
            .outcome(CreateDocument {
                folder_id,
                title,
                pages,
            })?
            .into())
    }

    pub fn list_documents(&self, folder_id: Option<String>) -> Result<Vec<ScanDocument>, ScanFailure> {
        Ok(self
            .outcome(ListDocuments { folder_id })?
            .into_iter()
            .map(ScanDocument::from)
            .collect())
    }

    pub fn get_document(&self, id: String) -> Result<ScanDocumentDetail, ScanFailure> {
        Ok(self.outcome(GetDocument { id })?.into())
    }

    pub fn rename_document(&self, id: String, title: String) -> Result<ScanDocument, ScanFailure> {
        Ok(self.outcome(RenameDocument { id, title })?.into())
    }

    pub fn move_document(&self, id: String, folder_id: Option<String>) -> Result<ScanDocument, ScanFailure> {
        Ok(self.outcome(MoveDocument { id, folder_id })?.into())
    }

    pub fn delete_document(&self, id: String) -> Result<(), ScanFailure> {
        self.outcome(DeleteDocument { id })
    }

    #[frb(sync)]
    pub fn default_corners(width: u32, height: u32) -> ScanCorners {
        brick_scan_imaging::Quad::default_corners(width, height).into()
    }

    #[frb(sync)]
    pub fn command_names(&self) -> Vec<String> {
        self.engine.command_names().into_iter().map(str::to_owned).collect()
    }
}
