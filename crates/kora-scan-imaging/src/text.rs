use ab_glyph::{Font, FontRef, GlyphId, PxScale, ScaleFont, point};
use image::{Rgba, RgbaImage};

use crate::ImagingError;

pub const MAX_TEXT_CHARS: usize = 100;
pub const TEXT_INK_HEIGHT: u32 = 160;
const MAX_INK_WIDTH: f32 = 16_000.0;
pub const STAMP_FONT: &[u8] = include_bytes!("../assets/fonts/NotoSans-Regular.ttf");

pub fn render_text(text: &str, height: u32) -> Result<RgbaImage, ImagingError> {
    let text = text.trim();
    let count = text.chars().count();
    if count == 0 || count > MAX_TEXT_CHARS {
        return Err(ImagingError::BadTextLength);
    }
    let font = FontRef::try_from_slice(STAMP_FONT).map_err(|_| ImagingError::Encoding)?;
    let height = height.clamp(16, 512);
    let line = f32::from(u16::try_from(height).unwrap_or(512));
    let scaled = font.as_scaled(PxScale::from(line));
    let mut glyphs = Vec::with_capacity(count);
    let mut pen = 0.0_f32;
    let mut last: Option<GlyphId> = None;
    for character in text.chars() {
        let id = font.glyph_id(character);
        if id.0 == 0 || character.is_control() {
            return Err(ImagingError::UnsupportedCharacter);
        }
        if let Some(before) = last {
            pen += scaled.kern(before, id);
        }
        glyphs.push(id.with_scale_and_position(scaled.scale(), point(pen, scaled.ascent())));
        pen += scaled.h_advance(id);
        last = Some(id);
    }
    if !pen.is_finite() || pen > MAX_INK_WIDTH {
        return Err(ImagingError::BadTextLength);
    }
    let width = (pen.ceil() as u32).max(1);
    let mut ink = RgbaImage::from_pixel(width, height, Rgba([0, 0, 0, 0]));
    for glyph in glyphs {
        let Some(outline) = font.outline_glyph(glyph) else {
            continue;
        };
        let bounds = outline.px_bounds();
        outline.draw(|x, y, coverage| {
            let left = bounds.min.x + x as f32;
            let top = bounds.min.y + y as f32;
            if left < 0.0 || top < 0.0 {
                return;
            }
            let Some(pixel) = ink.get_pixel_mut_checked(left as u32, top as u32) else {
                return;
            };
            let alpha = (coverage.clamp(0.0, 1.0) * 255.0).round() as u8;
            pixel.0[3] = pixel.0[3].max(alpha);
        });
    }
    Ok(ink)
}
