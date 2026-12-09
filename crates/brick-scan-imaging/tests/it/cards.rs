use brick_scan_imaging::{PageSize, RgbImage, compose_card_sheet};
use image::Rgb;

const DOTS_PER_MM: f64 = 300.0 / 25.4;

fn bounds(sheet: &RgbImage, colour: [u8; 3]) -> Option<(u32, u32, u32, u32)> {
    let mut found: Option<(u32, u32, u32, u32)> = None;
    for (x, y, pixel) in sheet.enumerate_pixels() {
        if pixel.0.iter().zip(colour).all(|(a, b)| a.abs_diff(b) < 8) {
            found = Some(match found {
                None => (x, y, x, y),
                Some((l, t, r, b)) => (l.min(x), t.min(y), r.max(x), b.max(y)),
            });
        }
    }
    found
}

fn millimetres(dots: u32) -> f64 {
    f64::from(dots) / DOTS_PER_MM
}

#[test]
fn both_sides_print_at_card_size_front_above_back() {
    let front = RgbImage::from_pixel(640, 400, Rgb([200, 30, 30]));
    let back = RgbImage::from_pixel(1200, 760, Rgb([30, 30, 200]));
    let sheet = compose_card_sheet(&front, Some(&back), PageSize::A4);
    assert!((millimetres(sheet.width()) - 210.0).abs() < 0.2);
    assert!((millimetres(sheet.height()) - 297.0).abs() < 0.2);
    let (fl, ft, fr, fb) = bounds(&sheet, [200, 30, 30]).unwrap();
    let (bl, bt, br, bb) = bounds(&sheet, [30, 30, 200]).unwrap();
    for (l, t, r, b) in [(fl, ft, fr, fb), (bl, bt, br, bb)] {
        assert!((millimetres(r - l + 1) - 85.6).abs() < 0.3, "{l} {r}");
        assert!((millimetres(b - t + 1) - 53.98).abs() < 0.3, "{t} {b}");
        assert!(l.abs_diff(sheet.width() - 1 - r) <= 1);
    }
    assert!(bt > fb);
}

#[test]
fn an_upright_card_stays_upright_and_a_missing_back_leaves_paper() {
    let front = RgbImage::from_pixel(400, 640, Rgb([20, 120, 20]));
    let sheet = compose_card_sheet(&front, None, PageSize::Letter);
    assert!((millimetres(sheet.width()) - 215.9).abs() < 0.2);
    let (l, t, r, b) = bounds(&sheet, [20, 120, 20]).unwrap();
    assert!((millimetres(r - l + 1) - 53.98).abs() < 0.3);
    assert!((millimetres(b - t + 1) - 85.6).abs() < 0.3);
    assert!(
        sheet
            .enumerate_pixels()
            .filter(|(_, y, _)| *y > b + 1)
            .all(|(_, _, p)| p.0 == [255, 255, 255])
    );
}
