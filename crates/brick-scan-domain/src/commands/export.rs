use std::fs;
use std::path::{Path, PathBuf};

use brick_engine::{Command, CommandError, JobContext};
use brick_scan_imaging::{encode_jpeg, fit_within, render_page};

use super::context::ScanContext;
use super::document::{read_document, read_pages};
use super::page::load_original;
use super::refusal::{Outcome, Refusal};
use crate::pdf::{Paper, PdfBuilder};

pub const EXPORT_MAX_SIDE: u32 = 3000;
pub const EXPORT_QUALITY: u8 = 85;
const PRODUCER: &str = concat!("Brick Scan ", env!("CARGO_PKG_VERSION"));

pub struct ExportPdf {
    pub document_id: String,
    pub paper: String,
    pub destination: String,
    pub job: JobContext,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ExportedFile {
    pub path: String,
    pub page_count: u32,
    pub byte_size: u64,
}

impl Command for ExportPdf {
    const NAME: &'static str = "scan.pdf.export";
    type Output = Outcome<ExportedFile>;
}

pub(super) fn export_pdf(context: &ScanContext, command: ExportPdf) -> Result<Outcome<ExportedFile>, CommandError> {
    let Some(paper) = Paper::from_name(&command.paper) else {
        return Ok(Err(Refusal::UnknownPaper));
    };
    let Some(destination) = writable_destination(&command.destination) else {
        return Ok(Err(Refusal::ExportFailed));
    };
    let Some(_work) = context.begin_work::<ExportPdf>(&command.document_id)? else {
        return Ok(Err(Refusal::Busy));
    };
    let loaded = context.store.command::<ExportPdf, _>(|store| {
        let connection = store.connection();
        Ok(match read_document(connection, &command.document_id)? {
            Some(document) => Some((document, read_pages(connection, &command.document_id)?)),
            None => None,
        })
    })?;
    let Some((document, pages)) = loaded else {
        return Ok(Err(Refusal::DocumentNotFound));
    };
    let total = u64::try_from(pages.len()).unwrap_or(u64::MAX);
    let mut builder = PdfBuilder::new(paper);
    for (done, page) in (0_u64..).zip(&pages) {
        command.job.advance::<ExportPdf>(done, Some(total))?;
        let original = match load_original::<ExportPdf>(context, &page.id)? {
            Ok((_, original)) => original,
            Err(refusal) => return Ok(Err(refusal)),
        };
        let Ok(rendered) = render_page(&original, page.corners.as_ref(), page.look, page.quarter_turns) else {
            return Ok(Err(Refusal::InvalidCorners));
        };
        let image = fit_within(&rendered, EXPORT_MAX_SIDE);
        let jpeg = encode_jpeg(&image, EXPORT_QUALITY).map_err(|e| CommandError::failed::<ExportPdf>(e.to_string()))?;
        builder.add_jpeg_page(&jpeg, image.width(), image.height());
    }
    command.job.advance::<ExportPdf>(total, Some(total))?;
    let bytes = builder.finish(&document.title, PRODUCER);
    if write_whole(&destination, &bytes).is_err() {
        return Ok(Err(Refusal::ExportFailed));
    }
    Ok(Ok(ExportedFile {
        path: destination.to_string_lossy().into_owned(),
        page_count: u32::try_from(pages.len()).unwrap_or(u32::MAX),
        byte_size: u64::try_from(bytes.len()).unwrap_or(u64::MAX),
    }))
}

fn writable_destination(destination: &str) -> Option<PathBuf> {
    let path = Path::new(destination);
    let parent = path.parent()?;
    (path.is_absolute() && path.file_name().is_some() && parent.is_dir() && !path.exists()).then(|| path.to_path_buf())
}

fn write_whole(destination: &Path, bytes: &[u8]) -> std::io::Result<()> {
    let mut partial = destination.as_os_str().to_owned();
    partial.push(".partial");
    let partial = PathBuf::from(partial);
    let written = fs::write(&partial, bytes).and_then(|()| fs::rename(&partial, destination));
    if written.is_err() {
        let _ = fs::remove_file(&partial);
    }
    written
}
