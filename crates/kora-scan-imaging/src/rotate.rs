use image::RgbImage;
use image::imageops::{rotate90, rotate180, rotate270};

pub fn rotate_quarter_turns(image: &RgbImage, turns: u8) -> RgbImage {
    match turns % 4 {
        1 => rotate90(image),
        2 => rotate180(image),
        3 => rotate270(image),
        _ => image.clone(),
    }
}
