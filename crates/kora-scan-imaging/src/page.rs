use image::RgbImage;

use crate::adjust::Adjustments;
use crate::erase::{EraseStroke, fill_erased};
use crate::error::ImagingError;
use crate::flatten::{Surface, flatten};
use crate::geometry::Quad;
use crate::look::{Look, render_adjusted_look};
use crate::rectify::rectify;
use crate::rotate::rotate_quarter_turns;
use crate::size::{PageSize, fit_to_size};
use crate::trim::{Trim, trim_page};

#[derive(Debug, Clone, PartialEq, Default)]
pub struct Retouch {
    pub surface: Option<Surface>,
    pub erase: Vec<EraseStroke>,
}

#[derive(Debug, Clone, Copy, PartialEq, Default)]
pub struct Finish {
    pub adjustments: Adjustments,
    pub trim: Option<Trim>,
}

pub fn straighten(original: &RgbImage, corners: Option<&Quad>) -> Result<RgbImage, ImagingError> {
    match corners {
        Some(corners) => rectify(original, corners),
        None => Ok(original.clone()),
    }
}

pub fn render_page(
    original: &RgbImage,
    corners: Option<&Quad>,
    look: Look,
    quarter_turns: u8,
    size: Option<PageSize>,
    retouch: &Retouch,
) -> Result<RgbImage, ImagingError> {
    render_finished(
        original,
        corners,
        look,
        quarter_turns,
        size,
        retouch,
        &Finish::default(),
    )
}

pub fn render_finished(
    original: &RgbImage,
    corners: Option<&Quad>,
    look: Look,
    quarter_turns: u8,
    size: Option<PageSize>,
    retouch: &Retouch,
    finish: &Finish,
) -> Result<RgbImage, ImagingError> {
    let prepared = prepare_page(original, corners, size, retouch)?;
    let looked = render_adjusted_look(&prepared, look, finish.adjustments);
    Ok(finish_page(&looked, finish.trim.as_ref(), quarter_turns))
}

pub fn prepare_page(
    original: &RgbImage,
    corners: Option<&Quad>,
    size: Option<PageSize>,
    retouch: &Retouch,
) -> Result<RgbImage, ImagingError> {
    let straight = straighten(original, corners)?;
    let straight = match &retouch.surface {
        Some(surface) => flatten(&straight, surface),
        None => straight,
    };
    let mut straight = match size {
        Some(size) => fit_to_size(&straight, size),
        None => straight,
    };
    fill_erased(&mut straight, &retouch.erase);
    Ok(straight)
}

pub fn finish_page(looked: &RgbImage, trim: Option<&Trim>, quarter_turns: u8) -> RgbImage {
    match trim {
        Some(trim) if !trim.is_whole() => rotate_quarter_turns(&trim_page(looked, trim), quarter_turns),
        _ => rotate_quarter_turns(looked, quarter_turns),
    }
}
