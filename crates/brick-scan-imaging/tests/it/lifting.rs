use std::io::Cursor;

use brick_scan_imaging::{
    ImagingError, InkColour, LiftRegion, LiftedInk, MAX_LIFT_SIDE, RgbImage, decode, decode_upright, lift_ink,
};
use image::{DynamicImage, ImageFormat, Rgb};

const WIDTH: u32 = 480;
const HEIGHT: u32 = 320;
const BLACK_PEN: [u8; 3] = [28, 28, 34];
const BLUE_PEN: [u8; 3] = [52, 78, 176];

struct Noise(u32);

impl Noise {
    fn next(&mut self, spread: i32) -> i32 {
        self.0 = self.0.wrapping_mul(1_664_525).wrapping_add(1_013_904_223);
        ((self.0 >> 16) as i32).rem_euclid(2 * spread + 1) - spread
    }
}

fn sheet(shade: impl Fn(u32, u32) -> f32) -> RgbImage {
    let mut noise = Noise(7);
    RgbImage::from_fn(WIDTH, HEIGHT, |x, y| {
        let level = (shade(x, y) + noise.next(3) as f32).clamp(0.0, 255.0) as u8;
        Rgb([level, level, level.saturating_sub(4)])
    })
}

fn white(_: u32, _: u32) -> f32 {
    238.0
}

fn uneven(x: u32, y: u32) -> f32 {
    let lit = 205.0 - 70.0 * x as f32 / WIDTH as f32;
    let across = (x as f32 + y as f32 * 0.6 - 300.0) / 6.0;
    lit * (1.0 - 0.38 * across.clamp(0.0, 1.0))
}

fn scribble(left: f32, top: f32) -> Vec<(f32, f32)> {
    (0..=120)
        .map(|step| {
            let t = step as f32 / 120.0;
            (left + 150.0 * t, top + 30.0 + 26.0 * (t * 15.0).sin())
        })
        .collect()
}

fn write(sheet: &mut RgbImage, path: &[(f32, f32)], radius: f32, pen: [u8; 3], strength: f32) {
    for (x, y, pixel) in sheet.enumerate_pixels_mut() {
        let cover = (radius + 0.5 - distance(path, x as f32 + 0.5, y as f32 + 0.5)).clamp(0.0, 1.0) * strength;
        if cover > 0.0 {
            let shadow = f32::from(pixel[0]) / 238.0;
            for channel in 0..3 {
                let inked = f32::from(pen[channel]) * shadow;
                pixel[channel] = (f32::from(pixel[channel]) * (1.0 - cover) + inked * cover) as u8;
            }
        }
    }
}

fn distance(path: &[(f32, f32)], x: f32, y: f32) -> f32 {
    path.windows(2)
        .map(|pair| {
            let ((ax, ay), (bx, by)) = (pair[0], pair[1]);
            let (dx, dy) = (bx - ax, by - ay);
            let t = (((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy).max(1e-6)).clamp(0.0, 1.0);
            (x - ax - t * dx).hypot(y - ay - t * dy)
        })
        .fold(f32::INFINITY, f32::min)
}

fn signed(shade: impl Fn(u32, u32) -> f32, pen: [u8; 3]) -> RgbImage {
    let mut page = sheet(shade);
    write(&mut page, &scribble(160.0, 120.0), 2.5, pen, 1.0);
    page
}

fn lift(page: &RgbImage) -> LiftedInk {
    lift_ink(page, 0.5, LiftRegion::WHOLE, InkColour::Black).unwrap()
}

fn pixel_box(lifted: &LiftedInk) -> (f32, f32, f32, f32) {
    let r = lifted.region;
    (
        r.left * WIDTH as f32,
        r.top * HEIGHT as f32,
        r.right * WIDTH as f32,
        r.bottom * HEIGHT as f32,
    )
}

fn assert_tight_around_the_scribble(lifted: &LiftedInk) {
    let (left, top, right, bottom) = pixel_box(lifted);
    assert!((140.0..=158.0).contains(&left), "left {left}");
    assert!((312.0..=330.0).contains(&right), "right {right}");
    assert!((105.0..=122.0).contains(&top), "top {top}");
    assert!((178.0..=196.0).contains(&bottom), "bottom {bottom}");
    assert_eq!(lifted.ink.width(), (right - left).round() as u32);
    assert_eq!(lifted.ink.height(), (bottom - top).round() as u32);
}

fn solid(lifted: &LiftedInk) -> usize {
    lifted.ink.pixels().filter(|p| p[3] > 200).count()
}

#[test]
fn dark_strokes_on_white_come_out_as_ink_on_nothing_cropped_to_the_strokes() {
    let lifted = lift(&signed(white, BLACK_PEN));
    assert_tight_around_the_scribble(&lifted);
    let ink = &lifted.ink;
    for (x, y) in [(0, 0), (ink.width() - 1, 0), (0, ink.height() - 1)] {
        assert_eq!(ink.get_pixel(x, y)[3], 0);
    }
    assert!(solid(&lifted) > 500);
    let clear = ink.pixels().filter(|p| p[3] == 0).count();
    assert!(clear > solid(&lifted) * 4);
    assert!(ink.pixels().any(|p| p[3] > 20 && p[3] < 235));
}

#[test]
fn uneven_light_and_a_shadow_across_the_strokes_leave_only_the_strokes() {
    let lit = lift(&signed(white, BLACK_PEN));
    let shaded = lift(&signed(uneven, BLACK_PEN));
    assert_tight_around_the_scribble(&shaded);
    let (lit, shaded) = (solid(&lit) as f32, solid(&shaded) as f32);
    assert!(shaded > lit * 0.8 && shaded < lit * 1.25, "{shaded} against {lit}");
}

#[test]
fn a_blue_pen_is_lifted_and_takes_the_chosen_ink_colour() {
    let page = signed(white, BLUE_PEN);
    for colour in [InkColour::Black, InkColour::Blue] {
        let lifted = lift_ink(&page, 0.5, LiftRegion::WHOLE, colour).unwrap();
        assert_tight_around_the_scribble(&lifted);
        assert!(solid(&lifted) > 500);
        let [red, green, blue] = colour.rgb();
        assert!(lifted.ink.pixels().all(|p| [p[0], p[1], p[2]] == [red, green, blue]));
    }
    assert_ne!(InkColour::Black.rgb(), InkColour::Blue.rgb());
}

#[test]
fn specks_away_from_the_strokes_are_dropped() {
    let mut page = signed(white, BLACK_PEN);
    for (x, y) in [(30, 30), (440, 40), (60, 280), (420, 290), (240, 20)] {
        page.put_pixel(x, y, Rgb(BLACK_PEN));
        page.put_pixel(x + 1, y, Rgb(BLACK_PEN));
    }
    assert_tight_around_the_scribble(&lift(&page));
}

#[test]
fn a_page_without_strokes_is_refused() {
    for page in [sheet(white), sheet(uneven)] {
        for strength in [0.0, 0.5, 1.0] {
            assert_eq!(
                lift_ink(&page, strength, LiftRegion::WHOLE, InkColour::Black),
                Err(ImagingError::NoInk)
            );
        }
    }
}

#[test]
fn more_strength_picks_up_fainter_strokes() {
    let mut page = signed(white, BLACK_PEN);
    write(&mut page, &scribble(160.0, 210.0), 2.5, BLACK_PEN, 0.22);
    let bottom_at = |strength| {
        let lifted = lift_ink(&page, strength, LiftRegion::WHOLE, InkColour::Black).unwrap();
        pixel_box(&lifted).3
    };
    assert!(bottom_at(0.1) < 200.0);
    assert!(bottom_at(0.95) > 260.0);
}

#[test]
fn a_region_keeps_only_the_strokes_inside_it() {
    let mut page = sheet(white);
    write(&mut page, &scribble(20.0, 120.0), 2.5, BLACK_PEN, 1.0);
    write(&mut page, &scribble(290.0, 120.0), 2.5, BLACK_PEN, 1.0);
    assert!(lift(&page).region.right > 0.85);
    let half = LiftRegion {
        right: 0.5,
        ..LiftRegion::WHOLE
    };
    let lifted = lift_ink(&page, 0.5, half, InkColour::Black).unwrap();
    assert!(lifted.region.right < 0.42 && lifted.region.left < 0.06);
}

#[test]
fn values_out_of_range_are_refused() {
    let page = signed(white, BLACK_PEN);
    for strength in [f32::NAN, -0.1, 1.1, f32::INFINITY] {
        assert_eq!(
            lift_ink(&page, strength, LiftRegion::WHOLE, InkColour::Black),
            Err(ImagingError::InvalidLift)
        );
    }
    let region = |left, right| LiftRegion {
        left,
        right,
        ..LiftRegion::WHOLE
    };
    for bad in [
        region(0.6, 0.4),
        region(f32::NAN, 1.0),
        region(-0.2, 1.0),
        region(0.5, 0.501),
    ] {
        assert_eq!(
            lift_ink(&page, 0.5, bad, InkColour::Black),
            Err(ImagingError::InvalidLift)
        );
    }
}

#[test]
fn a_large_photo_gives_ink_no_larger_than_the_working_size() {
    let page = signed(white, BLACK_PEN);
    let large = image::imageops::resize(&page, WIDTH * 5, HEIGHT * 5, image::imageops::FilterType::Triangle);
    let lifted = lift(&large);
    assert!(lifted.ink.width() <= MAX_LIFT_SIDE && lifted.ink.height() <= MAX_LIFT_SIDE);
    let across = (lifted.region.right - lifted.region.left) * WIDTH as f32;
    assert!((155.0..=185.0).contains(&across), "across {across}");
}

fn jpeg_turned(page: &RgbImage, orientation: u8) -> Vec<u8> {
    let mut plain = Cursor::new(Vec::new());
    DynamicImage::ImageRgb8(page.clone())
        .write_to(&mut plain, ImageFormat::Jpeg)
        .unwrap();
    let plain = plain.into_inner();
    let mut exif = b"Exif\0\0MM\0\x2A\0\0\0\x08\0\x01\x01\x12\0\x03\0\0\0\x01\0".to_vec();
    exif.extend([orientation, 0, 0, 0, 0, 0, 0]);
    let mut bytes = plain[..2].to_vec();
    bytes.extend([0xFF, 0xE1]);
    bytes.extend(u16::try_from(exif.len() + 2).unwrap().to_be_bytes());
    bytes.extend(exif);
    bytes.extend(&plain[2..]);
    bytes
}

#[test]
fn a_photo_marked_as_turned_is_stood_upright() {
    let page = signed(white, BLACK_PEN);
    let turned = jpeg_turned(&page, 6);
    assert_eq!(decode(&turned).unwrap().dimensions(), (HEIGHT, WIDTH));
    assert_eq!(decode_upright(&turned).unwrap().dimensions(), (HEIGHT, WIDTH));
    let upright = jpeg_turned(&page, 1);
    assert_eq!(decode_upright(&upright).unwrap().dimensions(), (WIDTH, HEIGHT));
}
