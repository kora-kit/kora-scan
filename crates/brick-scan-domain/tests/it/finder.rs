use std::io::Cursor;

use brick_scan_domain::MAX_PHOTO_IDS;
use brick_scan_imaging::render_text;
use image::{ImageFormat, Rgb, RgbImage, imageops};

use crate::documents::stored_files;
use crate::open;

fn encoded(photo: &RgbImage) -> Vec<u8> {
    let mut bytes = Cursor::new(Vec::new());
    photo.write_to(&mut bytes, ImageFormat::Png).unwrap();
    bytes.into_inner()
}

fn sheet(lines: &[&str]) -> RgbImage {
    let mut page = RgbImage::from_pixel(600, 800, Rgb([244, 242, 236]));
    for (row, text) in lines.iter().enumerate() {
        let ink = render_text(text, 30).unwrap();
        let mut dark = RgbImage::from_pixel(ink.width(), ink.height(), Rgb([244, 242, 236]));
        for (x, y, pixel) in ink.enumerate_pixels() {
            let shade = 244 - (u16::from(pixel[3]) * 215 / 255) as u8;
            dark.put_pixel(x, y, Rgb([shade, shade, shade]));
        }
        imageops::overlay(&mut page, &dark, 50, 70 + 80 * i64::try_from(row).unwrap());
    }
    page
}

fn on_a_desk(page: &RgbImage) -> RgbImage {
    let mut photo = RgbImage::from_fn(1000, 1200, |x, y| {
        let grain = ((x * 7 + y * 13) % 11) as u8;
        Rgb([52 + grain, 40 + grain, 34 + grain])
    });
    imageops::overlay(&mut photo, page, 200, 200);
    photo
}

fn scene() -> RgbImage {
    RgbImage::from_fn(1000, 1200, |x, y| {
        let sky = y < 500;
        let hill = (f64::from(x) / 90.0).sin() * 60.0 + 520.0 > f64::from(y);
        let grain = ((x * 5 + y * 3) % 17) as u8;
        Rgb(if sky || hill {
            [120 + grain, 160 + grain, 215]
        } else {
            [60 + grain, 120 + grain, 50]
        })
    })
}

const LETTER: [&str; 8] = [
    "Dear tenant, the yearly rent",
    "statement is attached below.",
    "Please check every line and",
    "return the signed copy to us",
    "before the end of the month.",
    "Questions can be sent to the",
    "office on any working day.",
    "With kind regards, the agency",
];

#[test]
fn a_photo_of_a_written_sheet_is_proposed_and_scenes_and_blank_sheets_are_not() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let before = stored_files(&dir);
    let found = engine.check_photo(encoded(&on_a_desk(&sheet(&LETTER)))).unwrap();
    assert!(found.document);
    assert_eq!((found.width, found.height), (1000, 1200));
    let corners = found.corners.unwrap();
    assert!((corners.top_left_x - 200.0).abs() < 25.0 && (corners.top_left_y - 200.0).abs() < 25.0);
    assert!((corners.bottom_right_x - 800.0).abs() < 25.0 && (corners.bottom_right_y - 1000.0).abs() < 25.0);
    assert!(!engine.check_photo(encoded(&scene())).unwrap().document);
    let blank = engine.check_photo(encoded(&on_a_desk(&sheet(&[])))).unwrap();
    assert!(blank.corners.is_some() && !blank.document);
    let small = on_a_desk(&imageops::thumbnail(&sheet(&LETTER), 150, 200));
    assert!(!engine.check_photo(encoded(&small)).unwrap().document);
    assert_eq!(
        engine.check_photo(b"not a picture".to_vec()).unwrap_err().code,
        "scan.image.damaged"
    );
    assert_eq!(stored_files(&dir), before);
}

#[test]
fn marked_photos_are_known_until_the_memory_is_cleared() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let ids = |names: &[&str]| names.iter().map(|name| (*name).to_owned()).collect::<Vec<_>>();
    engine.mark_photos(ids(&["a", "b"]), false).unwrap();
    engine.mark_photos(ids(&["b", "c"]), true).unwrap();
    assert_eq!(
        engine.known_photos(ids(&["d", "c", "a", "b"])).unwrap(),
        ["c", "a", "b"]
    );
    drop(engine);
    let engine = open(&dir, 1).unwrap();
    assert_eq!(engine.known_photos(ids(&["a", "x"])).unwrap(), ["a"]);
    assert_eq!(engine.forget_photos().unwrap(), 3);
    assert!(engine.known_photos(ids(&["a", "b", "c"])).unwrap().is_empty());
    assert_eq!(engine.forget_photos().unwrap(), 0);
}

#[test]
fn too_many_or_unusable_photo_identifiers_are_rejected_and_nothing_is_marked() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let many: Vec<String> = (0..=MAX_PHOTO_IDS).map(|n| format!("photo-{n}")).collect();
    for bad in [many.clone(), vec![String::new()], vec!["x".repeat(256)]] {
        assert_eq!(
            engine.mark_photos(bad.clone(), false).unwrap_err().code,
            "command.invalid_input"
        );
        assert_eq!(engine.known_photos(bad).unwrap_err().code, "command.invalid_input");
    }
    assert!(engine.known_photos(many[..MAX_PHOTO_IDS].to_vec()).unwrap().is_empty());
}
