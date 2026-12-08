use image::RgbImage;

use crate::error::ImagingError;
use crate::geometry::Quad;
use crate::look::{Look, render_look};
use crate::rectify::rectify;
use crate::rotate::rotate_quarter_turns;

pub fn render_page(
    original: &RgbImage,
    corners: Option<&Quad>,
    look: Look,
    quarter_turns: u8,
) -> Result<RgbImage, ImagingError> {
    let straight = match corners {
        Some(corners) => rectify(original, corners)?,
        None => original.clone(),
    };
    Ok(rotate_quarter_turns(&render_look(&straight, look), quarter_turns))
}
