use crate::commands::DocumentInfo;

#[derive(Debug, Clone)]
pub struct ScanDocumentInfo {
    pub stored_bytes: u64,
    pub languages: Vec<String>,
    pub supported_languages: Vec<String>,
    pub recogniser_version: Option<String>,
    pub markings: u32,
}

impl From<DocumentInfo> for ScanDocumentInfo {
    fn from(info: DocumentInfo) -> Self {
        Self {
            stored_bytes: info.stored_bytes,
            languages: info.languages,
            supported_languages: info.supported_languages,
            recogniser_version: info.recogniser_version,
            markings: info.markings,
        }
    }
}
