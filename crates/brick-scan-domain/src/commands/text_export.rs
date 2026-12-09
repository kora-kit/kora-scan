use brick_engine::{Command, CommandError, JobContext};
use brick_scan_imaging::{encode_jpeg, fit_within};

use super::context::ScanContext;
use super::document::{Page, read_document, read_pages};
use super::export::{rendered, writable_destination, write_whole};
use super::refusal::{Outcome, Refusal};
use super::text::page_lines;
use crate::docx::{DocxImage, DocxPage, docx};

const MAX_MARKER_CHARS: usize = 80;
const WORD_IMAGE_SIDE: u32 = 1600;
const WORD_IMAGE_QUALITY: u8 = 80;

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct TextFile {
    pub path: String,
    pub page_count: u32,
    pub unread_pages: u32,
    pub byte_size: u64,
}

pub struct ExportPlainText {
    pub document_id: String,
    pub destination: String,
    pub page_marker: String,
    pub job: JobContext,
}

impl Command for ExportPlainText {
    const NAME: &'static str = "scan.text.export_plain";
    type Output = Outcome<TextFile>;
}

pub struct ExportWord {
    pub document_id: String,
    pub destination: String,
    pub with_images: bool,
    pub job: JobContext,
}

impl Command for ExportWord {
    const NAME: &'static str = "scan.text.export_word";
    type Output = Outcome<TextFile>;
}

type PageLines = (Page, Option<Vec<String>>);

fn load<C: Command>(context: &ScanContext, document_id: &str) -> Result<Option<Vec<PageLines>>, CommandError> {
    context.store.command::<C, _>(|store| {
        let connection = store.connection();
        if read_document(connection, document_id)?.is_none() {
            return Ok(None);
        }
        let mut loaded = Vec::new();
        for page in read_pages(connection, document_id)? {
            let lines = page_lines(connection, &page.id, page.quarter_turns)?
                .map(|lines| lines.into_iter().map(|line| line.text).collect());
            loaded.push((page, lines));
        }
        Ok(Some(loaded))
    })
}

fn written(destination: &std::path::Path, bytes: &[u8], pages: &[PageLines]) -> Outcome<TextFile> {
    write_whole(destination, bytes).map_err(|_| Refusal::ExportFailed)?;
    Ok(TextFile {
        path: destination.to_string_lossy().into_owned(),
        page_count: u32::try_from(pages.len()).unwrap_or(u32::MAX),
        unread_pages: u32::try_from(pages.iter().filter(|(_, lines)| lines.is_none()).count()).unwrap_or(u32::MAX),
        byte_size: u64::try_from(bytes.len()).unwrap_or(u64::MAX),
    })
}

pub(super) fn export_plain_text(
    context: &ScanContext,
    command: &ExportPlainText,
) -> Result<Outcome<TextFile>, CommandError> {
    let Some(destination) = writable_destination(&command.destination) else {
        return Ok(Err(Refusal::ExportFailed));
    };
    let Some(pages) = load::<ExportPlainText>(context, &command.document_id)? else {
        return Ok(Err(Refusal::DocumentNotFound));
    };
    let marker: String = command
        .page_marker
        .chars()
        .filter(|character| !character.is_control())
        .take(MAX_MARKER_CHARS)
        .collect();
    let total = u64::try_from(pages.len()).unwrap_or(u64::MAX);
    let mut text = String::new();
    for (number, (_, lines)) in (1_u64..).zip(&pages) {
        command.job.advance::<ExportPlainText>(number - 1, Some(total))?;
        if number > 1 {
            text.push('\n');
        }
        text.push_str(&marker.replace("{page}", &number.to_string()));
        text.push('\n');
        for line in lines.iter().flatten() {
            text.push_str(line);
            text.push('\n');
        }
    }
    command.job.advance::<ExportPlainText>(total, Some(total))?;
    Ok(written(&destination, text.as_bytes(), &pages))
}

pub(super) fn export_word(context: &ScanContext, command: &ExportWord) -> Result<Outcome<TextFile>, CommandError> {
    let Some(destination) = writable_destination(&command.destination) else {
        return Ok(Err(Refusal::ExportFailed));
    };
    let Some(pages) = load::<ExportWord>(context, &command.document_id)? else {
        return Ok(Err(Refusal::DocumentNotFound));
    };
    let total = u64::try_from(pages.len()).unwrap_or(u64::MAX);
    let mut sheets = Vec::with_capacity(pages.len());
    for (done, (page, lines)) in (0_u64..).zip(&pages) {
        command.job.advance::<ExportWord>(done, Some(total))?;
        let image = if command.with_images {
            let shown = match rendered::<ExportWord>(context, page)? {
                Ok(shown) => fit_within(&shown, WORD_IMAGE_SIDE),
                Err(refusal) => return Ok(Err(refusal)),
            };
            let jpeg = encode_jpeg(&shown, WORD_IMAGE_QUALITY)
                .map_err(|error| CommandError::failed::<ExportWord>(error.to_string()))?;
            Some(DocxImage {
                jpeg,
                width: shown.width(),
                height: shown.height(),
            })
        } else {
            None
        };
        sheets.push(DocxPage {
            lines: lines.clone().unwrap_or_default(),
            image,
        });
    }
    command.job.advance::<ExportWord>(total, Some(total))?;
    let Some(bytes) = docx(&sheets) else {
        return Ok(Err(Refusal::ExportFailed));
    };
    Ok(written(&destination, &bytes, &pages))
}
