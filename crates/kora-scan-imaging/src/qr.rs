use image::RgbImage;
use rqrr::PreparedImage;

use crate::raster::luminance;

pub const MAX_CODES: usize = 16;
pub const MAX_CODE_CHARS: usize = 4096;
const MAX_SCAN_SIDE: u32 = 2400;

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum FoundCode {
    Text(String),
    Unreadable,
}

pub fn find_codes(page: &RgbImage) -> Vec<FoundCode> {
    let page = crate::encode::fit_within(page, MAX_SCAN_SIDE);
    let (width, height) = (page.width() as usize, page.height() as usize);
    let mut prepared = PreparedImage::prepare_from_greyscale(width, height, |x, y| {
        let (x, y) = (
            u32::try_from(x).unwrap_or(u32::MAX),
            u32::try_from(y).unwrap_or(u32::MAX),
        );
        page.get_pixel_checked(x, y).map_or(255, |p| luminance(p.0))
    });
    prepared
        .detect_grids()
        .into_iter()
        .take(MAX_CODES)
        .map(|grid| match grid.decode() {
            Ok((_, text)) => FoundCode::Text(bounded(&text)),
            Err(_) => FoundCode::Unreadable,
        })
        .collect()
}

fn bounded(text: &str) -> String {
    text.chars()
        .filter(|c| !c.is_control() || matches!(c, '\n' | '\t'))
        .take(MAX_CODE_CHARS)
        .collect()
}
