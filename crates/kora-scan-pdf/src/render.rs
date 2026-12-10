use hayro::hayro_interpret::InterpreterSettings;
use hayro::vello_cpu::color::palette::css::WHITE;
use hayro::{PixmapSettings, RenderCache, RenderSettings, render};
use image::{Rgb, RgbImage};

use crate::PdfError;
use crate::outline::open;

const MAX_SIDE: u32 = 8192;

pub fn render_page(bytes: &[u8], index: usize, max_side: u32) -> Result<RgbImage, PdfError> {
    let pdf = open(bytes)?;
    let pages = pdf.pages();
    let page = pages.get(index).ok_or(PdfError::PageMissing { index })?;
    let (width, height) = page.render_dimensions();
    let longest = width.max(height);
    if !(longest.is_finite() && longest > 0.0) {
        return Err(PdfError::Damaged);
    }
    let side = max_side.clamp(1, MAX_SIDE);
    let scale = side as f32 / longest;
    let cache = RenderCache::new();
    let pixmap = render(
        page,
        &cache,
        &InterpreterSettings::default(),
        &RenderSettings::default(),
        &PixmapSettings {
            x_scale: scale,
            y_scale: scale,
            bg_color: WHITE,
        },
    );
    let (out_width, out_height) = (u32::from(pixmap.width()), u32::from(pixmap.height()));
    if out_width == 0 || out_height == 0 {
        return Err(PdfError::Damaged);
    }
    let pixels = pixmap.data_as_u8_slice();
    Ok(RgbImage::from_fn(out_width, out_height, |x, y| {
        let at = ((y * out_width + x) * 4) as usize;
        match pixels.get(at..at + 3) {
            Some(&[r, g, b]) => Rgb([r, g, b]),
            _ => Rgb([255, 255, 255]),
        }
    }))
}
