use std::collections::{HashMap, HashSet};
use std::sync::{Arc, Mutex, OnceLock, RwLock};

use brick_engine::files::FileStore;
use brick_engine::{Command, CommandError, SharedStore};
use brick_scan_imaging::RgbImage;
use brick_scan_ocr::{BundledRecogniser, Recogniser};

const MAX_KEPT_PREVIEWS: usize = 48;

struct LookSource {
    page_id: String,
    stamp: u64,
    image: Arc<RgbImage>,
}

#[derive(Clone)]
pub struct ScanContext {
    pub store: SharedStore,
    pub files: FileStore,
    pub cache: FileStore,
    unclaimed: Arc<Mutex<HashMap<String, (u32, u32)>>>,
    working: Arc<Mutex<HashSet<(&'static str, String)>>>,
    capture_previews: Arc<Mutex<HashMap<String, Vec<u8>>>>,
    recogniser: Arc<OnceLock<Option<Arc<dyn Recogniser>>>>,
    page_words: Arc<RwLock<Vec<String>>>,
    look_source: Arc<Mutex<Option<LookSource>>>,
}

impl ScanContext {
    pub fn new(store: SharedStore, files: FileStore, cache: FileStore) -> Self {
        Self {
            store,
            files,
            cache,
            unclaimed: Arc::default(),
            working: Arc::default(),
            capture_previews: Arc::default(),
            recogniser: Arc::default(),
            page_words: Arc::default(),
            look_source: Arc::default(),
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

    pub(super) fn keep_capture_preview(&self, file_id: &str, jpeg: Vec<u8>) {
        if let Ok(mut previews) = self.capture_previews.lock() {
            if previews.len() >= MAX_KEPT_PREVIEWS {
                previews.clear();
            }
            previews.insert(file_id.to_owned(), jpeg);
        }
    }

    pub(super) fn capture_preview(&self, file_id: &str) -> Option<Vec<u8>> {
        self.capture_previews.lock().ok()?.get(file_id).cloned()
    }

    pub(super) fn forget_capture_previews(&self, file_ids: &[String]) {
        if let Ok(mut previews) = self.capture_previews.lock() {
            for id in file_ids {
                previews.remove(id);
            }
        }
    }

    pub(super) fn look_source(&self, page_id: &str, stamp: u64) -> Option<Arc<RgbImage>> {
        self.look_source
            .lock()
            .ok()?
            .as_ref()
            .filter(|kept| kept.page_id == page_id && kept.stamp == stamp)
            .map(|kept| Arc::clone(&kept.image))
    }

    pub(super) fn keep_look_source(&self, page_id: &str, stamp: u64, image: Arc<RgbImage>) {
        if let Ok(mut kept) = self.look_source.lock() {
            *kept = Some(LookSource {
                page_id: page_id.to_owned(),
                stamp,
                image,
            });
        }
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
