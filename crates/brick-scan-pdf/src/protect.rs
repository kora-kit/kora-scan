use std::collections::BTreeMap;
use std::sync::Arc;

use lopdf::encryption::crypt_filters::{Aes256CryptFilter, CryptFilter};
use lopdf::{Document, EncryptionState, EncryptionVersion, Permissions};

use crate::PdfError;

pub const MAX_PASSWORD_BYTES: usize = 127;

pub fn protect(bytes: &[u8], password: &str, file_key: &[u8; 32]) -> Result<Vec<u8>, PdfError> {
    if password.is_empty() || password.len() > MAX_PASSWORD_BYTES {
        return Err(PdfError::BadPassword);
    }
    let mut document = Document::load_mem(bytes).map_err(|_| PdfError::Damaged)?;
    if document.is_encrypted() {
        return Err(PdfError::Protected);
    }
    let filter: Arc<dyn CryptFilter> = Arc::new(Aes256CryptFilter);
    let state = EncryptionState::try_from(EncryptionVersion::V5 {
        encrypt_metadata: true,
        crypt_filters: BTreeMap::from([(b"StdCF".to_vec(), filter)]),
        file_encryption_key: file_key,
        stream_filter: b"StdCF".to_vec(),
        string_filter: b"StdCF".to_vec(),
        owner_password: password,
        user_password: password,
        permissions: Permissions::all(),
    })
    .map_err(|_| PdfError::Damaged)?;
    document.encrypt(&state).map_err(|_| PdfError::Damaged)?;
    let mut out = Vec::new();
    document.save_to(&mut out).map_err(|_| PdfError::Damaged)?;
    Ok(out)
}
