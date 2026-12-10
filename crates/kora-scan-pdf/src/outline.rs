use hayro::hayro_syntax::{LoadPdfError, Pdf};

use crate::PdfError;

const MAGIC: &[u8] = b"%PDF-";
const MAGIC_WINDOW: usize = 1024;
const ENCRYPT_KEY: &[u8] = b"/Encrypt";

#[derive(Debug, Clone, Copy, PartialEq)]
pub struct PageSize {
    pub width: f32,
    pub height: f32,
}

#[derive(Debug, Clone, PartialEq)]
pub struct PdfOutline {
    pub pages: Vec<PageSize>,
}

pub fn inspect(bytes: &[u8], max_pages: usize) -> Result<PdfOutline, PdfError> {
    let pdf = open(bytes)?;
    let pages = pdf.pages();
    if pages.len() > max_pages {
        return Err(PdfError::TooManyPages {
            pages: pages.len(),
            limit: max_pages,
        });
    }
    if pages.is_empty() {
        return Err(PdfError::NoPages);
    }
    let sizes = pages
        .iter()
        .map(|page| {
            let (width, height) = page.render_dimensions();
            PageSize { width, height }
        })
        .collect::<Vec<_>>();
    if sizes
        .iter()
        .any(|size| !(size.width.is_finite() && size.height.is_finite() && size.width > 0.0 && size.height > 0.0))
    {
        return Err(PdfError::Damaged);
    }
    Ok(PdfOutline { pages: sizes })
}

pub(crate) fn open(bytes: &[u8]) -> Result<Pdf, PdfError> {
    let head = &bytes[..bytes.len().min(MAGIC_WINDOW)];
    if !head.windows(MAGIC.len()).any(|window| window == MAGIC) {
        return Err(PdfError::NotPdf);
    }
    if names_encryption(bytes) {
        return Err(PdfError::Protected);
    }
    match Pdf::new(bytes.to_vec()) {
        Ok(pdf) => Ok(pdf),
        Err(LoadPdfError::Decryption(_)) => Err(PdfError::Protected),
        Err(_) => Err(PdfError::Damaged),
    }
}

fn names_encryption(bytes: &[u8]) -> bool {
    bytes
        .windows(ENCRYPT_KEY.len() + 1)
        .any(|window| window.starts_with(ENCRYPT_KEY) && window.last().is_some_and(|next| ends_name(*next)))
}

fn ends_name(byte: u8) -> bool {
    byte.is_ascii_whitespace() || matches!(byte, b'<' | b'/' | b'[' | b'(' | b'>')
}
