use std::fs;
use std::path::PathBuf;

use brick_engine::{Command, CommandError, JobContext};
use brick_scan_imaging::{PageStack, encode_jpeg};

use super::context::ScanContext;
use super::document::{read_document, read_pages};
use super::export::{EXPORT_QUALITY, chosen_pages, empty_folder, rendered_marked, safe_base_name};
use super::refusal::{Outcome, Refusal};

pub const LONG_IMAGE_MAX_HEIGHT: u32 = 16_384;
pub const LONG_IMAGE_MIN_WIDTH: u32 = 480;
pub const LONG_IMAGE_MAX_WIDTH: u32 = 1440;
const GAP_FRACTION: u32 = 40;

pub struct ExportLongImage {
    pub document_id: String,
    pub page_ids: Option<Vec<String>>,
    pub gap: bool,
    pub width: u32,
    pub folder: String,
    pub base_name: String,
    pub job: JobContext,
}

impl Command for ExportLongImage {
    const NAME: &'static str = "scan.export.long_image";
    type Output = Outcome<LongImageFile>;
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct LongImageFile {
    pub path: String,
    pub width: u32,
    pub height: u32,
    pub page_count: u32,
}

pub(super) fn export_long_image(
    context: &ScanContext,
    command: &ExportLongImage,
) -> Result<Outcome<LongImageFile>, CommandError> {
    if !(LONG_IMAGE_MIN_WIDTH..=LONG_IMAGE_MAX_WIDTH).contains(&command.width) {
        return Err(CommandError::invalid::<ExportLongImage>(
            "the width is outside the supported range",
        ));
    }
    let folder = PathBuf::from(&command.folder);
    if !empty_folder(&folder) || !safe_base_name(&command.base_name) {
        return Ok(Err(Refusal::ExportFailed));
    }
    let Some(_work) = context.begin_work::<ExportLongImage>(&command.document_id)? else {
        return Ok(Err(Refusal::Busy));
    };
    let pages = context.store.command::<ExportLongImage, _>(|store| {
        let connection = store.connection();
        Ok(match read_document(connection, &command.document_id)? {
            Some(_) => Some(read_pages(connection, &command.document_id)?),
            None => None,
        })
    })?;
    let Some(pages) = pages else {
        return Ok(Err(Refusal::DocumentNotFound));
    };
    let chosen = match chosen_pages(pages, command.page_ids.as_deref()) {
        Ok(chosen) if chosen.is_empty() => return Ok(Err(Refusal::NoPages)),
        Ok(chosen) => chosen,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let total = u64::try_from(chosen.len()).unwrap_or(u64::MAX);
    let gap = if command.gap { command.width / GAP_FRACTION } else { 0 };
    let mut stack = PageStack::new(command.width, gap, LONG_IMAGE_MAX_HEIGHT);
    for (done, page) in (0_u64..).zip(&chosen) {
        command.job.advance::<ExportLongImage>(done, Some(total))?;
        let image = match rendered_marked::<ExportLongImage>(context, page)? {
            Ok(image) => image,
            Err(refusal) => return Ok(Err(refusal)),
        };
        if !stack.push(&image) {
            return Ok(Err(Refusal::LongImageTooTall));
        }
    }
    command.job.advance::<ExportLongImage>(total, Some(total))?;
    let height = stack.height();
    let Some(image) = stack.finish() else {
        return Err(CommandError::failed::<ExportLongImage>(
            "the picture could not be put together",
        ));
    };
    let bytes =
        encode_jpeg(&image, EXPORT_QUALITY).map_err(|e| CommandError::failed::<ExportLongImage>(e.to_string()))?;
    let target = folder.join(format!("{}.jpg", command.base_name));
    if fs::write(&target, &bytes).is_err() {
        let _ = fs::remove_file(&target);
        return Ok(Err(Refusal::ExportFailed));
    }
    Ok(Ok(LongImageFile {
        path: target.to_string_lossy().into_owned(),
        width: command.width,
        height,
        page_count: u32::try_from(chosen.len()).unwrap_or(u32::MAX),
    }))
}
