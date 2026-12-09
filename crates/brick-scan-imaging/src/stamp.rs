use image::imageops::{FilterType, resize};
use image::{RgbImage, RgbaImage};

pub fn stamp(page: &mut RgbImage, mark: &RgbaImage, left: u32, top: u32, width: u32, height: u32) {
    if width == 0 || height == 0 {
        return;
    }
    let sized = resize(mark, width, height, FilterType::Triangle);
    for (x, y, ink) in sized.enumerate_pixels() {
        let Some(paper) = page.get_pixel_mut_checked(left + x, top + y) else {
            continue;
        };
        let alpha = u16::from(ink[3]);
        for channel in 0..3 {
            let blended = (u16::from(ink[channel]) * alpha + u16::from(paper[channel]) * (255 - alpha) + 127) / 255;
            paper[channel] = u8::try_from(blended).unwrap_or(u8::MAX);
        }
    }
}
