use image::RgbImage;

use crate::error::ImagingError;
use crate::geometry::Quad;
use crate::look::{Look, render_look};
use crate::rectify::rectify;
use crate::rotate::rotate_quarter_turns;
use crate::size::{PageSize, fit_to_size};

pub fn render_page(
    original: &RgbImage,
    corners: Option<&Quad>,
    look: Look,
    quarter_turns: u8,
    size: Option<PageSize>,
) -> Result<RgbImage, ImagingError> {
    let straight = match corners {
        Some(corners) => rectify(original, corners)?,
        None => original.clone(),
    };
    let straight = match size {
        Some(size) => fit_to_size(&straight, size),
        None => straight,
    };
    Ok(rotate_quarter_turns(&render_look(&straight, look), quarter_turns))
}
