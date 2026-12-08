use std::collections::HashMap;
use std::sync::{Arc, Mutex};

use brick_engine::files::FileStore;
use brick_engine::{Command, CommandError, SharedStore};

#[derive(Clone)]
pub struct ScanContext {
    pub store: SharedStore,
    pub files: FileStore,
    unclaimed: Arc<Mutex<HashMap<String, (u32, u32)>>>,
}

impl ScanContext {
    pub fn new(store: SharedStore, files: FileStore) -> Self {
        Self {
            store,
            files,
            unclaimed: Arc::default(),
        }
    }

    pub(super) fn hold_unclaimed<C: Command>(&self, file_id: &str, size: (u32, u32)) -> Result<(), CommandError> {
        self.unclaimed
            .lock()
            .map_err(|_| CommandError::failed::<C>("the import list is unavailable"))?
            .insert(file_id.to_owned(), size);
        Ok(())
    }

    pub(super) fn unclaimed_size<C: Command>(&self, file_id: &str) -> Result<Option<(u32, u32)>, CommandError> {
        Ok(self
            .unclaimed
            .lock()
            .map_err(|_| CommandError::failed::<C>("the import list is unavailable"))?
            .get(file_id)
            .copied())
    }

    pub(super) fn release_claimed<C: Command>(&self, file_ids: &[String]) -> Result<(), CommandError> {
        let mut unclaimed = self
            .unclaimed
            .lock()
            .map_err(|_| CommandError::failed::<C>("the import list is unavailable"))?;
        for id in file_ids {
            unclaimed.remove(id);
        }
        Ok(())
    }
}
