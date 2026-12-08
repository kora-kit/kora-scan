use std::fs::File;
use std::io::Read;

use brick_engine::{Command, CommandError};
use brick_scan_imaging::{ImagingError, MAX_IMAGE_BYTES, Quad, decode, detect_page};
use uuid::Uuid;

use super::context::ScanContext;
use super::files::{ORIGINAL_IMAGE, insert_unclaimed};
use super::now;
use super::refusal::{Outcome, Refusal};

pub struct ImportImage {
    pub path: String,
}

#[derive(Debug, Clone, PartialEq)]
pub struct ImportedImage {
    pub file_id: String,
    pub width: u32,
    pub height: u32,
    pub detected: Option<Quad>,
}

impl Command for ImportImage {
    const NAME: &'static str = "scan.page.import";
    type Output = Outcome<ImportedImage>;
}

pub(super) fn import_image(
    context: &ScanContext,
    command: ImportImage,
) -> Result<Outcome<ImportedImage>, CommandError> {
    let bytes = match read_bounded(&command.path) {
        Ok(bytes) => bytes,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let image = match decode(&bytes) {
        Ok(image) => image,
        Err(error) => return Ok(Err(refusal_for(error))),
    };
    let detected = detect_page(&image);
    let file_id = Uuid::now_v7().to_string();
    let seal = context
        .files
        .write_bytes(&file_id, &bytes)
        .map_err(|error| CommandError::failed::<ImportImage>(error.to_string()))?;
    let stored = context.store.command::<ImportImage, _>(|store| {
        insert_unclaimed(store.connection(), &file_id, ORIGINAL_IMAGE, &seal, now())
    });
    if let Err(error) = stored {
        let _ = context.files.remove(&file_id);
        return Err(error);
    }
    context.hold_unclaimed::<ImportImage>(&file_id, image.dimensions())?;
    Ok(Ok(ImportedImage {
        file_id,
        width: image.width(),
        height: image.height(),
        detected,
    }))
}

fn read_bounded(path: &str) -> Result<Vec<u8>, Refusal> {
    let file = File::open(path).map_err(|_| Refusal::ImageNotFound)?;
    let metadata = file.metadata().map_err(|_| Refusal::ImageNotFound)?;
    if !metadata.is_file() {
        return Err(Refusal::ImageNotFound);
    }
    if metadata.len() > MAX_IMAGE_BYTES {
        return Err(Refusal::FileTooLarge);
    }
    let mut bytes = Vec::new();
    file.take(MAX_IMAGE_BYTES + 1)
        .read_to_end(&mut bytes)
        .map_err(|_| Refusal::DamagedImage)?;
    if u64::try_from(bytes.len()).unwrap_or(u64::MAX) > MAX_IMAGE_BYTES {
        return Err(Refusal::FileTooLarge);
    }
    Ok(bytes)
}

fn refusal_for(error: ImagingError) -> Refusal {
    match error {
        ImagingError::FileTooLarge { .. } => Refusal::FileTooLarge,
        ImagingError::TooManyPixels { .. } => Refusal::TooManyPixels,
        ImagingError::Unsupported => Refusal::UnsupportedImage,
        ImagingError::InvalidCorners(_) => Refusal::InvalidCorners,
        _ => Refusal::DamagedImage,
    }
}
