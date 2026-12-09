use std::sync::Arc;

use brick_engine::{Command, CommandError};
use brick_scan_imaging::{
    Adjustments, Finish, Look, RgbImage, encode_png, finish_look, finish_page, fit_within, look_base, prepare_page,
};

use super::card::render_whole;
use super::context::ScanContext;
use super::document::Page;
use super::page::{load_original, read_page};
use super::refusal::{Outcome, Refusal};
use super::render_cache::page_stamp;
use super::retouch::stored_retouch;

pub const MAX_LOOK_PREVIEW_SIDE: u32 = 2048;

pub struct PreviewLook {
    pub page_id: String,
    pub look: Look,
    pub adjustments: Option<Adjustments>,
    pub max_side: u32,
}

impl Command for PreviewLook {
    const NAME: &'static str = "scan.page.preview_look";
    type Output = Outcome<LookPreview>;
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct LookPreview {
    pub image: Vec<u8>,
    pub ink_threshold: Option<u8>,
}

pub(super) fn preview_look(context: &ScanContext, command: PreviewLook) -> Result<Outcome<LookPreview>, CommandError> {
    let side = command.max_side.clamp(1, MAX_LOOK_PREVIEW_SIDE);
    let found = context.store.command::<PreviewLook, _>(|store| {
        let connection = store.connection();
        let Some(stored) = read_page(connection, &command.page_id)? else {
            return Ok(None);
        };
        Ok(Some((stored.page, page_stamp(connection, &command.page_id)?)))
    })?;
    let Some((page, stamp)) = found else {
        return Ok(Err(Refusal::PageNotFound));
    };
    if page.source_page.is_some() {
        return Ok(Err(Refusal::ImportedPdfPage));
    }
    let shown = if page.card.is_some() {
        card_sheet(context, &page, &command, side)?
    } else {
        scanned_page(context, &page, stamp, &command, side)?
    };
    let (image, ink_threshold) = match shown {
        Ok(shown) => shown,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let image = encode_png(&image).map_err(|error| CommandError::failed::<PreviewLook>(error.to_string()))?;
    Ok(Ok(LookPreview { image, ink_threshold }))
}

type Shown = (RgbImage, Option<u8>);

fn card_sheet(
    context: &ScanContext,
    page: &Page,
    command: &PreviewLook,
    side: u32,
) -> Result<Outcome<Shown>, CommandError> {
    let Some(adjustments) = command.adjustments else {
        return Ok(Err(Refusal::CardSheet));
    };
    let original = match load_original::<PreviewLook>(context, &page.id)? {
        Ok((_, original)) => original,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let finish = Finish {
        adjustments,
        trim: page.finish.trim,
    };
    let sheet = render_whole::<PreviewLook>(context, page, &original, command.look, page.quarter_turns, finish)?;
    Ok(sheet.map(|sheet| (fit_within(&sheet, side), None)))
}

fn scanned_page(
    context: &ScanContext,
    page: &Page,
    stamp: u64,
    command: &PreviewLook,
    side: u32,
) -> Result<Outcome<Shown>, CommandError> {
    let source = match source(context, page, stamp)? {
        Ok(source) => source,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let base = look_base(&fit_within(&source, side), command.look);
    let (looked, ink_threshold) = match command.adjustments {
        Some(adjustments) => (finish_look(&base, adjustments), None),
        None => (base.tones, base.ink_threshold),
    };
    Ok(Ok((
        finish_page(&looked, page.finish.trim.as_ref(), page.quarter_turns),
        ink_threshold,
    )))
}

fn source(context: &ScanContext, page: &Page, stamp: u64) -> Result<Outcome<Arc<RgbImage>>, CommandError> {
    if let Some(kept) = context.look_source(&page.id, stamp) {
        return Ok(Ok(kept));
    }
    let original = match load_original::<PreviewLook>(context, &page.id)? {
        Ok((_, original)) => original,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let retouch = context
        .store
        .command::<PreviewLook, _>(|store| stored_retouch(store.connection(), &page.id))?;
    let Ok(prepared) = prepare_page(&original, page.corners.as_ref(), page.page_size, &retouch) else {
        return Ok(Err(Refusal::InvalidCorners));
    };
    let kept = Arc::new(fit_within(&prepared, MAX_LOOK_PREVIEW_SIDE));
    context.keep_look_source(&page.id, stamp, Arc::clone(&kept));
    Ok(Ok(kept))
}
