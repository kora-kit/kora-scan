use std::fs::File;
use std::io::Read;

use brick_engine::{Command, CommandError};
use brick_scan_imaging::STAMP_FONT;
use brick_scan_pdf::{PdfError, SheetSize, typeset};

use super::context::ScanContext;
use super::document::{Document, document_title};
use super::pdf_import::store_pdfs;
use super::refusal::{Outcome, Refusal};
use crate::pdf::Paper;
use crate::text_blocks::{decode_text, markdown_blocks, plain_blocks};

pub const MAX_TEXT_FILE_BYTES: u64 = 1024 * 1024;

pub struct ImportText {
    pub path: String,
    pub folder_id: Option<String>,
    pub title: String,
    pub paper: String,
    pub markdown: bool,
}

impl Command for ImportText {
    const NAME: &'static str = "scan.text_file.import";
    type Output = Outcome<Document>;
}

pub(super) fn import_text(context: &ScanContext, command: ImportText) -> Result<Outcome<Document>, CommandError> {
    let Some(title) = document_title(&command.title) else {
        return Ok(Err(Refusal::InvalidTitle));
    };
    let size = match Paper::from_name(&command.paper) {
        Some(Paper::A4) => SheetSize::A4,
        Some(Paper::Letter) => SheetSize::Letter,
        _ => return Ok(Err(Refusal::UnknownPaper)),
    };
    let pdf = match text_pdf(&command.path, size, command.markdown) {
        Ok(pdf) => pdf,
        Err(refusal) => return Ok(Err(refusal)),
    };
    Ok(store_pdfs::<ImportText>(context, vec![(command.folder_id, title, pdf)])?.map(|mut stored| stored.remove(0)))
}

fn text_pdf(path: &str, size: SheetSize, markdown: bool) -> Result<Vec<u8>, Refusal> {
    let text = decode_text(&read_bounded(path)?).ok_or(Refusal::TextFileNotText)?;
    let blocks = if markdown {
        markdown_blocks(&text)
    } else {
        plain_blocks(&text)
    };
    if blocks.is_empty() {
        return Err(Refusal::TextFileEmpty);
    }
    typeset(&blocks, size, STAMP_FONT).map_err(|error| match error {
        PdfError::UnsupportedText => Refusal::TextFileCharacters,
        PdfError::TooManyPages { .. } => Refusal::TextFileTooLong,
        PdfError::TableTooLarge => Refusal::TextFileTable,
        PdfError::NoPages => Refusal::TextFileEmpty,
        _ => Refusal::ExportFailed,
    })
}

fn read_bounded(path: &str) -> Result<Vec<u8>, Refusal> {
    let file = File::open(path).map_err(|_| Refusal::ImageNotFound)?;
    let metadata = file.metadata().map_err(|_| Refusal::ImageNotFound)?;
    if !metadata.is_file() {
        return Err(Refusal::ImageNotFound);
    }
    if metadata.len() > MAX_TEXT_FILE_BYTES {
        return Err(Refusal::TextFileTooLarge);
    }
    let mut bytes = Vec::new();
    file.take(MAX_TEXT_FILE_BYTES + 1)
        .read_to_end(&mut bytes)
        .map_err(|_| Refusal::TextFileNotText)?;
    if u64::try_from(bytes.len()).unwrap_or(u64::MAX) > MAX_TEXT_FILE_BYTES {
        return Err(Refusal::TextFileTooLarge);
    }
    Ok(bytes)
}
