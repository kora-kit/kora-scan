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

pub fn stamp_turned(page: &mut RgbImage, mark: &RgbaImage, left: u32, top: u32, width: u32, height: u32, degrees: f64) {
    if width == 0 || height == 0 || !degrees.is_finite() {
        return;
    }
    let sized = resize(mark, width, height, FilterType::Triangle);
    let (sin, cos) = degrees.to_radians().sin_cos();
    let (half_w, half_h) = (f64::from(width) / 2.0, f64::from(height) / 2.0);
    let (centre_x, centre_y) = (f64::from(left) + half_w, f64::from(top) + half_h);
    let reach_x = (half_w * cos).abs() + (half_h * sin).abs();
    let reach_y = (half_w * sin).abs() + (half_h * cos).abs();
    let span = |centre: f64, reach: f64, limit: u32| {
        let first = (centre - reach).floor().max(0.0) as u32;
        let last = ((centre + reach).ceil().max(0.0) as u32).min(limit);
        first..last
    };
    for y in span(centre_y, reach_y, page.height()) {
        for x in span(centre_x, reach_x, page.width()) {
            let (dx, dy) = (f64::from(x) + 0.5 - centre_x, f64::from(y) + 0.5 - centre_y);
            let (u, v) = (dx * cos + dy * sin + half_w, -dx * sin + dy * cos + half_h);
            if u < 0.0 || v < 0.0 {
                continue;
            }
            let Some(ink) = sized.get_pixel_checked(u as u32, v as u32) else {
                continue;
            };
            let paper = page.get_pixel_mut(x, y);
            let alpha = u16::from(ink[3]);
            for channel in 0..3 {
                let blended = (u16::from(ink[channel]) * alpha + u16::from(paper[channel]) * (255 - alpha) + 127) / 255;
                paper[channel] = u8::try_from(blended).unwrap_or(u8::MAX);
            }
        }
    }
}
