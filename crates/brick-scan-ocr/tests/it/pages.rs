use brick_scan_imaging::render_text;
use image::{Rgb, RgbImage, imageops};

pub fn page(width: u32, height: u32, lines: &[(&str, u32, i64, i64)]) -> RgbImage {
    let mut page = RgbImage::from_pixel(width, height, Rgb([255, 255, 255]));
    for (text, size, x, y) in lines {
        let ink = render_text(text, *size).unwrap();
        let mut dark = RgbImage::from_pixel(ink.width(), ink.height(), Rgb([255, 255, 255]));
        for (px, py, pixel) in ink.enumerate_pixels() {
            let shade = 255 - pixel[3];
            dark.put_pixel(px, py, Rgb([shade, shade, shade]));
        }
        imageops::overlay(&mut page, &dark, *x, *y);
    }
    page
}
