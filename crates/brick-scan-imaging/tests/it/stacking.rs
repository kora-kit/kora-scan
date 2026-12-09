use brick_scan_imaging::{PageStack, RgbImage};
use image::Rgb;

fn flat(width: u32, height: u32, shade: u8) -> RgbImage {
    RgbImage::from_pixel(width, height, Rgb([shade, shade, shade]))
}

#[test]
fn pages_stack_in_order_at_one_width_with_paper_between_them() {
    let mut stack = PageStack::new(100, 10, 1000);
    assert!(stack.push(&flat(200, 100, 20)));
    assert!(stack.push(&flat(50, 100, 90)));
    let image = stack.finish().unwrap();
    assert_eq!(image.dimensions(), (100, 50 + 10 + 200));
    assert_eq!(image.get_pixel(50, 25).0, [20, 20, 20]);
    assert_eq!(image.get_pixel(50, 55).0, [255, 255, 255]);
    assert_eq!(image.get_pixel(50, 160).0, [90, 90, 90]);
}

#[test]
fn a_page_that_would_pass_the_height_limit_is_refused_and_changes_nothing() {
    let mut stack = PageStack::new(100, 0, 150);
    assert!(stack.push(&flat(100, 100, 20)));
    assert!(!stack.push(&flat(100, 51, 90)));
    assert_eq!(stack.height(), 100);
    assert!(stack.push(&flat(100, 50, 90)));
    assert_eq!(stack.finish().unwrap().dimensions(), (100, 150));
}
