use brick_engine::files::FileKey;
use brick_engine::sql::{OptionalExtension, params};
use brick_engine::{Command, CommandError};
use brick_scan_imaging::decode;

use super::context::ScanContext;
use super::files::remove_files;
use super::page::preview;
use super::refusal::{Outcome, Refusal};

pub struct PreviewCapture {
    pub file_id: String,
    pub max_side: u32,
}

impl Command for PreviewCapture {
    const NAME: &'static str = "scan.capture.preview";
    type Output = Outcome<Vec<u8>>;
}

pub struct DiscardCaptures {
    pub file_ids: Vec<String>,
}

impl Command for DiscardCaptures {
    const NAME: &'static str = "scan.capture.discard";
    type Output = Outcome<()>;
}

pub(super) fn preview_capture(
    context: &ScanContext,
    command: PreviewCapture,
) -> Result<Outcome<Vec<u8>>, CommandError> {
    if context.unclaimed_size::<PreviewCapture>(&command.file_id)?.is_none() {
        return Ok(Err(Refusal::ImageNotFound));
    }
    let key = context.store.command::<PreviewCapture, _>(|store| {
        Ok(store
            .connection()
            .query_row(
                "SELECT file_key FROM scan_files WHERE id = ?1;",
                params![command.file_id],
                |row| row.get::<_, Vec<u8>>(0),
            )
            .optional()?)
    })?;
    let Some(key) = key else {
        return Ok(Err(Refusal::ImageNotFound));
    };
    let key = FileKey::from_bytes(&key).map_err(|error| CommandError::failed::<PreviewCapture>(error.to_string()))?;
    let Ok(bytes) = context.files.read_to_vec(&command.file_id, &key) else {
        return Ok(Err(Refusal::DamagedImage));
    };
    let Ok(image) = decode(&bytes) else {
        return Ok(Err(Refusal::DamagedImage));
    };
    Ok(Ok(preview::<PreviewCapture>(&image, command.max_side)?))
}

pub(super) fn discard_captures(context: &ScanContext, command: DiscardCaptures) -> Result<Outcome<()>, CommandError> {
    for id in &command.file_ids {
        if context.unclaimed_size::<DiscardCaptures>(id)?.is_none() {
            return Ok(Err(Refusal::ImageNotFound));
        }
    }
    context.release_claimed::<DiscardCaptures>(&command.file_ids)?;
    remove_files(context, &command.file_ids)?;
    Ok(Ok(()))
}
