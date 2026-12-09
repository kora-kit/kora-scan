use std::collections::{HashMap, HashSet};
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Arc, Mutex};

use brick_engine::files::FileStore;
use brick_engine::{Command, CommandError, SharedStore};

#[derive(Clone)]
pub struct ScanContext {
    pub store: SharedStore,
    pub files: FileStore,
    unclaimed: Arc<Mutex<HashMap<String, (u32, u32)>>>,
    working: Arc<Mutex<HashSet<(&'static str, String)>>>,
    unlocked: Arc<AtomicBool>,
}

impl ScanContext {
    pub fn new(store: SharedStore, files: FileStore) -> Self {
        Self {
            store,
            files,
            unclaimed: Arc::default(),
            working: Arc::default(),
            unlocked: Arc::default(),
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

    pub(super) fn set_unlocked(&self, granted: bool) {
        self.unlocked.store(granted, Ordering::Release);
    }

    pub(super) fn is_unlocked(&self) -> bool {
        self.unlocked.load(Ordering::Acquire)
    }

    pub(super) fn begin_work<C: Command>(&self, target: &str) -> Result<Option<Work>, CommandError> {
        let key = (C::NAME, target.to_owned());
        let inserted = self
            .working
            .lock()
            .map_err(|_| CommandError::failed::<C>("the work list is unavailable"))?
            .insert(key.clone());
        Ok(inserted.then(|| Work {
            working: Arc::clone(&self.working),
            key,
        }))
    }
}

pub(super) struct Work {
    working: Arc<Mutex<HashSet<(&'static str, String)>>>,
    key: (&'static str, String),
}

impl Drop for Work {
    fn drop(&mut self) {
        if let Ok(mut working) = self.working.lock() {
            working.remove(&self.key);
        }
    }
}
