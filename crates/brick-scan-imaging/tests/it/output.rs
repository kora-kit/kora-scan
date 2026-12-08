use brick_scan_imaging::{RgbImage, decode, encode_jpeg, fit_within};
use image::Rgb;

fn gradient(width: u32, height: u32) -> RgbImage {
    RgbImage::from_fn(width, height, |x, y| Rgb([(x % 256) as u8, (y % 256) as u8, 128]))
}

#[test]
fn fitting_bounds_the_longest_side_and_keeps_the_shape() {
    let fitted = fit_within(&gradient(3000, 2000), 600);
    assert_eq!(fitted.dimensions(), (600, 400));
    assert_eq!(fit_within(&gradient(300, 200), 600).dimensions(), (300, 200));
}

#[test]
fn an_encoded_preview_decodes_to_the_same_size_and_close_colours() {
    let image = gradient(64, 48);
    let decoded = decode(&encode_jpeg(&image, 90).unwrap()).unwrap();
    assert_eq!(decoded.dimensions(), (64, 48));
    let worst = image
        .pixels()
        .zip(decoded.pixels())
        .flat_map(|(a, b)| a.0.into_iter().zip(b.0).map(|(x, y)| x.abs_diff(y)))
        .max()
        .unwrap();
    assert!(worst < 24, "worst channel difference {worst}");
}
