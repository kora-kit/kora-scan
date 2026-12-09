use std::collections::{HashMap, HashSet};
use std::sync::{Arc, Mutex, OnceLock, RwLock};

use brick_engine::files::FileStore;
use brick_engine::{Command, CommandError, SharedStore};
use brick_scan_ocr::{BundledRecogniser, Recogniser};

#[derive(Clone)]
pub struct ScanContext {
    pub store: SharedStore,
    pub files: FileStore,
    unclaimed: Arc<Mutex<HashMap<String, (u32, u32)>>>,
    working: Arc<Mutex<HashSet<(&'static str, String)>>>,
    recogniser: Arc<OnceLock<Option<Arc<dyn Recogniser>>>>,
    page_words: Arc<RwLock<Vec<String>>>,
}

impl ScanContext {
    pub fn new(store: SharedStore, files: FileStore) -> Self {
        Self {
            store,
            files,
            unclaimed: Arc::default(),
            working: Arc::default(),
            recogniser: Arc::default(),
            page_words: Arc::default(),
        }
    }

    pub(super) fn set_page_words<C: Command>(&self, words: Vec<String>) -> Result<(), CommandError> {
        *self
            .page_words
            .write()
            .map_err(|_| CommandError::failed::<C>("the page words are unavailable"))? = words;
        Ok(())
    }

    pub(super) fn page_words<C: Command>(&self) -> Result<Vec<String>, CommandError> {
        Ok(self
            .page_words
            .read()
            .map_err(|_| CommandError::failed::<C>("the page words are unavailable"))?
            .clone())
    }

    pub(super) fn recogniser<C: Command>(&self) -> Result<Arc<dyn Recogniser>, CommandError> {
        self.recogniser
            .get_or_init(|| {
                BundledRecogniser::load()
                    .ok()
                    .map(|loaded| Arc::new(loaded) as Arc<dyn Recogniser>)
            })
            .clone()
            .ok_or_else(|| CommandError::failed::<C>("the recogniser could not be loaded"))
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
