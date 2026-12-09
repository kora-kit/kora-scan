use std::fs;
use std::path::{Path, PathBuf};

use brick_scan_domain::api::signing::{ScanDrawing, ScanInkRegion};
use brick_scan_domain::api::types::{ScanNewPage, ScanPlacement};
use image::{Rgb, RgbImage, RgbaImage};

use crate::documents::page_png;
use crate::open;
use crate::signatures::scribble;

const WIDTH: u32 = 400;
const HEIGHT: u32 = 260;

fn paper(x: u32) -> u8 {
    (225 - x / 8) as u8
}

fn photo(dir: &Path, name: &str, signed: bool) -> String {
    let mut sheet = RgbImage::from_fn(WIDTH, HEIGHT, |x, _| Rgb([paper(x); 3]));
    if signed {
        for step in 0..600 {
            let t = step as f32 / 600.0;
            let (x, y) = (120.0 + 160.0 * t, 130.0 + 30.0 * (t * 14.0).sin());
            for (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1), (2, 1), (1, 2), (2, 2)] {
                sheet.put_pixel(x as u32 + dx, y as u32 + dy, Rgb([40, 44, 70]));
            }
        }
    }
    let path: PathBuf = dir.join(name);
    sheet.save(&path).unwrap();
    path.to_string_lossy().into_owned()
}

fn rgba(png: &[u8]) -> RgbaImage {
    image::load_from_memory(png).unwrap().to_rgba8()
}

#[test]
fn lifting_shows_the_ink_alone_and_keeps_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let path = photo(dir.path(), "signed.png", true);
    let lifted = engine.lift_signature(path, 0.5, "black".into(), None).unwrap();
    let ink = rgba(&lifted.png);
    assert_eq!((ink.width(), ink.height()), (lifted.width, lifted.height));
    assert!(lifted.width < WIDTH / 2 + 40 && lifted.height < HEIGHT / 2);
    assert_eq!(ink.get_pixel(0, 0)[3], 0);
    assert!(ink.pixels().any(|p| p[3] == 255));
    let region = lifted.region;
    assert!(region.left > 0.2 && region.right < 0.8 && region.top > 0.2 && region.bottom < 0.8);
    assert!(engine.list_signatures().unwrap().is_empty());
}

#[test]
fn a_narrower_region_lifts_less_of_the_photo() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let path = photo(dir.path(), "signed.png", true);
    let whole = engine.lift_signature(path.clone(), 0.5, "black".into(), None).unwrap();
    let region = ScanInkRegion {
        left: 0.0,
        top: 0.0,
        right: 0.5,
        bottom: 1.0,
    };
    let half = engine.lift_signature(path, 0.5, "black".into(), Some(region)).unwrap();
    assert!(half.width < whole.width);
    assert!(half.region.right <= 0.5);
}

#[test]
fn an_imported_signature_is_kept_and_signs_a_page_like_a_drawn_one() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let path = photo(dir.path(), "signed.png", true);
    let saved = engine.import_signature(path.clone(), 0.5, "blue".into(), None).unwrap();
    let listed = engine.list_signatures().unwrap();
    assert_eq!(listed.len(), 1);
    assert_eq!(listed[0].id, saved.id);
    let ink = rgba(&engine.render_signature(saved.id.clone()).unwrap());
    assert_eq!((ink.width(), ink.height()), (saved.width, saved.height));
    let lifted = engine.lift_signature(path, 0.5, "blue".into(), None).unwrap();
    assert_eq!(rgba(&lifted.png), ink);
    let page = page_png(dir.path(), "page", 200);
    let imported = engine.import_image(page.to_string_lossy().into_owned()).unwrap();
    let source = engine
        .create_document(
            None,
            "Lease".into(),
            vec![ScanNewPage {
                file_id: imported.file_id,
                corners: None,
                look: "original".into(),
                quarter_turns: 0,
            }],
        )
        .unwrap();
    let page_id = engine.get_document(source.id.clone()).unwrap().pages[0].id.clone();
    let before = engine.render_page(page_id.clone(), 64).unwrap();
    let signed = engine
        .place_signatures(
            engine.new_ticket(),
            source.id,
            vec![ScanPlacement {
                page_id,
                signature_id: Some(saved.id),
                text: None,
                left: 0.2,
                top: 0.3,
                width: 0.5,
                turn: 0.0,
            }],
            None,
            0.0,
            "Lease (signed)".into(),
        )
        .unwrap();
    let signed_page = engine.get_document(signed.id).unwrap().pages[0].id.clone();
    assert_ne!(engine.render_page(signed_page, 64).unwrap(), before);
}

#[test]
fn photos_that_cannot_be_used_are_refused_and_nothing_is_kept() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let blank = photo(dir.path(), "blank.png", false);
    let signed = photo(dir.path(), "signed.png", true);
    let text = dir.path().join("note.txt").to_string_lossy().into_owned();
    fs::write(&text, "not a picture").unwrap();
    let huge = dir.path().join("huge.png").to_string_lossy().into_owned();
    let mut bytes = fs::read(&signed).unwrap();
    bytes.resize(50_000_001, 0);
    fs::write(&huge, bytes).unwrap();
    let missing = dir.path().join("missing.png").to_string_lossy().into_owned();
    let cases = [
        (blank, 0.5, "black", "scan.signature.no_ink"),
        (text, 0.5, "black", "scan.image.unsupported"),
        (huge, 0.5, "black", "scan.image.file_too_large"),
        (missing, 0.5, "black", "scan.image.not_found"),
        (signed.clone(), 1.5, "black", "scan.signature.invalid_lift"),
        (signed.clone(), f32::NAN, "black", "scan.signature.invalid_lift"),
        (signed.clone(), 0.5, "green", "scan.signature.unknown_ink"),
    ];
    for (path, strength, ink, code) in cases {
        let lifted = engine.lift_signature(path.clone(), strength, ink.into(), None);
        assert_eq!(lifted.unwrap_err().code, code);
        let imported = engine.import_signature(path, strength, ink.into(), None);
        assert_eq!(imported.unwrap_err().code, code);
    }
    let inverted = ScanInkRegion {
        left: 0.8,
        top: 0.0,
        right: 0.2,
        bottom: 1.0,
    };
    assert_eq!(
        engine
            .import_signature(signed, 0.5, "black".into(), Some(inverted))
            .unwrap_err()
            .code,
        "scan.signature.invalid_lift"
    );
    assert!(engine.list_signatures().unwrap().is_empty());
}

#[test]
fn a_drawing_takes_the_chosen_ink_and_an_unknown_ink_is_refused() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let colour_of = |ink: &str| {
        let saved = engine.save_signature_in(scribble(), 6.0, ink.into()).unwrap();
        let drawn = rgba(&engine.render_signature(saved.id).unwrap());
        let solid = drawn.pixels().find(|p| p[3] == 255).unwrap();
        [solid[0], solid[1], solid[2]]
    };
    let (black, blue) = (colour_of("black"), colour_of("blue"));
    assert!(blue[2] > blue[0] + 60 && black[2] < black[0] + 30);
    let preview = engine.preview_drawing_in(scribble(), 6.0, "blue".into()).unwrap();
    let previewed = rgba(&preview.png);
    let solid = previewed.pixels().find(|p| p[3] == 255).unwrap();
    assert_eq!([solid[0], solid[1], solid[2]], blue);
    assert_eq!(
        engine
            .save_signature_in(scribble(), 6.0, "green".into())
            .unwrap_err()
            .code,
        "scan.signature.unknown_ink"
    );
    assert_eq!(engine.list_signatures().unwrap().len(), 2);
}

#[test]
fn a_drawing_used_once_signs_in_its_own_ink() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = page_png(dir.path(), "page", 240);
    let signed_in = |ink: &str| {
        let imported = engine.import_image(page.to_string_lossy().into_owned()).unwrap();
        let new_page = ScanNewPage {
            file_id: imported.file_id,
            corners: None,
            look: "original".into(),
            quarter_turns: 0,
        };
        let source = engine.create_document(None, "Lease".into(), vec![new_page]).unwrap();
        let page_id = engine.get_document(source.id.clone()).unwrap().pages[0].id.clone();
        let placement = ScanPlacement {
            page_id,
            signature_id: None,
            text: None,
            left: 0.1,
            top: 0.1,
            width: 0.8,
            turn: 0.0,
        };
        let drawing = ScanDrawing {
            strokes: scribble(),
            stroke_width: 8.0,
            ink: ink.into(),
        };
        let signed = engine
            .place_signatures_in(
                engine.new_ticket(),
                source.id,
                vec![placement],
                Some(drawing),
                "Lease (signed)".into(),
            )
            .unwrap();
        let signed_page = engine.get_document(signed.id).unwrap().pages[0].id.clone();
        engine.render_page(signed_page, 200).unwrap()
    };
    assert_ne!(signed_in("black"), signed_in("blue"));
}
