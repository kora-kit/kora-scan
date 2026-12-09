use brick_engine::sql::params;
use brick_engine::{Command, CommandError};
use brick_scan_imaging::{MAX_IMAGE_BYTES, Quad, decode, detect_page, looks_written, rectify};

use super::context::ScanContext;
use super::now;
use super::refusal::{Outcome, Refusal};

pub const MAX_PHOTO_IDS: usize = 500;
pub const MAX_PHOTO_ID_CHARS: usize = 255;
pub const MIN_PHOTO_PAGE_FRACTION: f64 = 0.2;

pub struct CheckPhoto {
    pub image: Vec<u8>,
}

#[derive(Debug, Clone, PartialEq)]
pub struct PhotoCheck {
    pub corners: Option<Quad>,
    pub width: u32,
    pub height: u32,
    pub document: bool,
}

impl Command for CheckPhoto {
    const NAME: &'static str = "scan.finder.check";
    type Output = Outcome<PhotoCheck>;
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum PhotoMark {
    Imported,
    Dismissed,
}

pub struct MarkPhotos {
    pub photo_ids: Vec<String>,
    pub mark: PhotoMark,
}

impl Command for MarkPhotos {
    const NAME: &'static str = "scan.finder.mark";
    type Output = ();
}

pub struct KnownPhotos {
    pub photo_ids: Vec<String>,
}

impl Command for KnownPhotos {
    const NAME: &'static str = "scan.finder.known";
    type Output = Vec<String>;
}

pub struct ForgetPhotos;

impl Command for ForgetPhotos {
    const NAME: &'static str = "scan.finder.forget";
    type Output = u32;
}

pub(super) fn check(command: &CheckPhoto) -> Outcome<PhotoCheck> {
    if u64::try_from(command.image.len()).unwrap_or(u64::MAX) > MAX_IMAGE_BYTES {
        return Err(Refusal::DamagedImage);
    }
    let photo = decode(&command.image).map_err(|_| Refusal::DamagedImage)?;
    let (width, height) = photo.dimensions();
    let corners = detect_page(&photo)
        .filter(|quad| quad.area() >= MIN_PHOTO_PAGE_FRACTION * f64::from(width) * f64::from(height));
    let document = corners
        .as_ref()
        .and_then(|quad| rectify(&photo, quad).ok())
        .is_some_and(|page| looks_written(&page));
    Ok(PhotoCheck {
        corners,
        width,
        height,
        document,
    })
}

fn sound<C: Command>(photo_ids: &[String]) -> Result<(), CommandError> {
    if photo_ids.len() > MAX_PHOTO_IDS {
        return Err(CommandError::invalid::<C>("at most 500 photos at a time"));
    }
    if photo_ids
        .iter()
        .any(|id| id.is_empty() || id.chars().count() > MAX_PHOTO_ID_CHARS)
    {
        return Err(CommandError::invalid::<C>("a photo identifier is 1 to 255 characters"));
    }
    Ok(())
}

pub(super) fn mark(context: &ScanContext, command: &MarkPhotos) -> Result<(), CommandError> {
    sound::<MarkPhotos>(&command.photo_ids)?;
    let state = match command.mark {
        PhotoMark::Imported => "imported",
        PhotoMark::Dismissed => "dismissed",
    };
    context.store.command::<MarkPhotos, _>(|store| {
        store.transaction(|tx| {
            for id in &command.photo_ids {
                tx.execute(
                    "INSERT INTO scan_known_photos (photo_id, state, marked_at) VALUES (?1, ?2, ?3) \
                     ON CONFLICT (photo_id) DO UPDATE SET state = excluded.state, marked_at = excluded.marked_at;",
                    params![id, state, now()],
                )?;
            }
            Ok(())
        })
    })
}

pub(super) fn known(context: &ScanContext, command: &KnownPhotos) -> Result<Vec<String>, CommandError> {
    sound::<KnownPhotos>(&command.photo_ids)?;
    context.store.command::<KnownPhotos, _>(|store| {
        let mut statement = store
            .connection()
            .prepare("SELECT 1 FROM scan_known_photos WHERE photo_id = ?1;")?;
        let mut found = Vec::new();
        for id in &command.photo_ids {
            if statement.exists(params![id])? {
                found.push(id.clone());
            }
        }
        Ok(found)
    })
}

pub(super) fn forget(context: &ScanContext) -> Result<u32, CommandError> {
    context.store.command::<ForgetPhotos, _>(|store| {
        let cleared = store
            .connection()
            .execute("DELETE FROM scan_known_photos;", params![])?;
        Ok(u32::try_from(cleared).unwrap_or(u32::MAX))
    })
}
