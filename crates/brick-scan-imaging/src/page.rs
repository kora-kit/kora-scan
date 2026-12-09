use image::RgbImage;

use crate::erase::{EraseStroke, fill_erased};
use crate::error::ImagingError;
use crate::flatten::{Surface, flatten};
use crate::geometry::Quad;
use crate::look::{Look, render_look};
use crate::rectify::rectify;
use crate::rotate::rotate_quarter_turns;
use crate::size::{PageSize, fit_to_size};

#[derive(Debug, Clone, PartialEq, Default)]
pub struct Retouch {
    pub surface: Option<Surface>,
    pub erase: Vec<EraseStroke>,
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
    Ok(rotate_quarter_turns(&render_look(&straight, look), quarter_turns))
}
