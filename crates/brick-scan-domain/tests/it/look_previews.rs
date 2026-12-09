use std::path::Path;

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::finish::ScanTrim;
use brick_scan_domain::api::types::{ScanCorners, ScanNewPage};
use brick_scan_imaging::decode;
use image::{Rgb, RgbImage};

use crate::cards::card;
use crate::documents::failure_code;
use crate::open;
use crate::pdf_import::{pdf_bytes, write};

const LOOKS: [&str; 6] = [
    "original",
    "shadow_free",
    "clean_colour",
    "greyscale",
    "black_white",
    "whiteboard",
];
const WIDTH: u32 = 240;
const HEIGHT: u32 = 320;

fn written_page(engine: &ScanEngine, dir: &Path) -> (String, String) {
    let image = RgbImage::from_fn(WIDTH, HEIGHT, |x, y| {
        let light = 1.0 - 0.4 * f64::from(x) / f64::from(WIDTH);
        let word = (30..210).contains(&x) && (30..290).contains(&y) && (y / 7) % 3 == 0 && (x / 11) % 4 != 0;
        let paper = if word {
            [40.0, 44.0, 60.0]
        } else {
            [232.0, 226.0, 210.0]
        };
        Rgb(paper.map(|v: f64| (v * light).round() as u8))
    });
    let path = dir.join("written.png");
    image.save(&path).unwrap();
    let imported = engine.import_image(path.to_string_lossy().into_owned()).unwrap();
    let page = ScanNewPage {
        file_id: imported.file_id,
        corners: None,
        look: "clean_colour".into(),
        quarter_turns: 0,
    };
    let document = engine.create_document(None, "Letter".into(), vec![page]).unwrap().id;
    let page = engine.get_document(document.clone()).unwrap().pages.remove(0).id;
    engine.set_corners(page.clone(), None).unwrap();
    (document, page)
}

fn adjusted(engine: &ScanEngine, page: &str, look: &str, brightness: i32, contrast: i32, side: u32) -> RgbImage {
    let preview = engine
        .preview_page_look(page.into(), look.into(), brightness, contrast, side)
        .unwrap();
    assert_eq!(preview.ink_threshold, None);
    decode(&preview.image).unwrap()
}

fn mean(image: &RgbImage) -> f64 {
    image.pixels().map(|p| f64::from(p.0[1])).sum::<f64>() / f64::from(image.width() * image.height())
}

fn level(value: u8, brightness: i32, contrast: i32) -> f64 {
    let share = f64::from(contrast) / 100.0;
    let gain = if share >= 0.0 { 1.0 + 2.0 * share } else { 1.0 + share };
    (f64::from(value) - 127.5) * gain + 127.5 + f64::from(brightness) / 100.0 * 128.0
}

#[test]
fn a_look_preview_shows_another_look_and_leaves_the_stored_page_alone() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, page) = written_page(&engine, dir.path());
    let before = engine.render_page(page.clone(), 400).unwrap();
    let two_tone = adjusted(&engine, &page, "black_white", 0, 0, 400);
    assert!(two_tone.pixels().all(|p| p.0 == [0; 3] || p.0 == [255; 3]));
    assert!(two_tone.pixels().any(|p| p.0 == [0; 3]) && two_tone.pixels().any(|p| p.0 == [255; 3]));
    let plain = adjusted(&engine, &page, "original", 0, 0, 400);
    assert!(mean(&adjusted(&engine, &page, "original", 40, 0, 400)) > mean(&plain));
    assert!(mean(&adjusted(&engine, &page, "original", -40, 0, 400)) < mean(&plain));
    let stored = engine.get_document(document).unwrap().pages.remove(0);
    assert_eq!(
        (stored.look.as_str(), stored.brightness, stored.contrast),
        ("clean_colour", 0, 0)
    );
    assert_eq!(engine.render_page(page, 400).unwrap(), before);
}

#[test]
fn every_look_has_its_own_preview_no_larger_than_asked() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (_, page) = written_page(&engine, dir.path());
    let previews: Vec<RgbImage> = LOOKS
        .iter()
        .map(|look| adjusted(&engine, &page, look, 0, 0, 96))
        .collect();
    for (index, preview) in previews.iter().enumerate() {
        assert_eq!(preview.width().max(preview.height()), 96);
        assert!(previews.iter().skip(index + 1).all(|other| other != preview));
    }
    assert_eq!(
        adjusted(&engine, &page, "original", 0, 0, 100_000).dimensions(),
        (WIDTH, HEIGHT)
    );
}

#[test]
fn a_base_preview_finished_by_the_level_rule_equals_the_adjusted_preview() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (_, page) = written_page(&engine, dir.path());
    engine.rotate_page(page.clone(), 1).unwrap();
    for look in LOOKS {
        let base = engine.preview_page_look_base(page.clone(), look.into(), 200).unwrap();
        assert_eq!(base.ink_threshold.is_some(), look == "black_white", "{look}");
        let tones = decode(&base.image).unwrap();
        for (brightness, contrast) in [(0, 0), (35, -20), (-70, 55), (100, 100), (-100, -100)] {
            let wanted = adjusted(&engine, &page, look, brightness, contrast, 200);
            let finished = RgbImage::from_fn(tones.width(), tones.height(), |x, y| {
                Rgb(tones.get_pixel(x, y).0.map(|value| {
                    let level = level(value, brightness, contrast);
                    match base.ink_threshold {
                        Some(threshold) if level <= f64::from(threshold) => 0,
                        Some(_) => 255,
                        None => level.round().clamp(0.0, 255.0) as u8,
                    }
                }))
            });
            assert!(finished == wanted, "{look} {brightness} {contrast}");
        }
    }
}

#[test]
fn a_preview_follows_the_turn_trim_and_corners_of_the_page_as_they_change() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (_, page) = written_page(&engine, dir.path());
    let size = |engine: &ScanEngine| adjusted(engine, &page, "greyscale", 0, 0, 4096).dimensions();
    assert_eq!(size(&engine), (WIDTH, HEIGHT));
    engine.rotate_page(page.clone(), 1).unwrap();
    assert_eq!(size(&engine), (HEIGHT, WIDTH));
    engine.rotate_page(page.clone(), 3).unwrap();
    let half = ScanTrim {
        x: 0.0,
        y: 0.0,
        width: 0.5,
        height: 0.5,
    };
    engine.set_trim(page.clone(), Some(half)).unwrap();
    assert_eq!(size(&engine), (WIDTH / 2, HEIGHT / 2));
    engine.set_trim(page.clone(), None).unwrap();
    let inner = ScanCorners {
        top_left_x: 20.0,
        top_left_y: 20.0,
        top_right_x: 220.0,
        top_right_y: 20.0,
        bottom_right_x: 220.0,
        bottom_right_y: 300.0,
        bottom_left_x: 20.0,
        bottom_left_y: 300.0,
    };
    engine.set_corners(page.clone(), Some(inner)).unwrap();
    let (width, height) = size(&engine);
    assert!(width < WIDTH && height < HEIGHT, "{width} {height}");
}

#[test]
fn previews_are_refused_for_missing_pages_pdf_pages_unknown_looks_and_bad_adjustments() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (_, page) = written_page(&engine, dir.path());
    assert_eq!(
        failure_code(engine.preview_page_look("missing".into(), "original".into(), 0, 0, 96)),
        "scan.page.not_found"
    );
    assert_eq!(
        failure_code(engine.preview_page_look(page.clone(), "sepia".into(), 0, 0, 96)),
        "scan.page.unknown_look"
    );
    assert_eq!(
        failure_code(engine.preview_page_look(page, "original".into(), 101, 0, 96)),
        "scan.page.invalid_adjustment"
    );
    let path = write(dir.path(), "in.pdf", &pdf_bytes(1));
    let document = engine.import_pdf(path, None, "Lease".into()).unwrap().id;
    let pdf_page = engine.get_document(document).unwrap().pages.remove(0).id;
    assert_eq!(
        failure_code(engine.preview_page_look(pdf_page.clone(), "original".into(), 0, 0, 96)),
        "scan.page.imported_pdf"
    );
    assert_eq!(
        failure_code(engine.preview_page_look_base(pdf_page, "original".into(), 96)),
        "scan.page.imported_pdf"
    );
}

#[test]
fn a_card_sheet_previews_with_adjustments_but_has_no_base_to_adjust() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (_, page) = card(&engine, dir.path(), true);
    let plain = adjusted(&engine, &page, "original", 0, 0, 300);
    let darker = adjusted(&engine, &page, "original", -60, 0, 300);
    assert_eq!(plain.width().max(plain.height()), 300);
    assert!(mean(&darker) < mean(&plain));
    assert_eq!(plain.get_pixel(0, 0), darker.get_pixel(0, 0));
    assert_eq!(
        failure_code(engine.preview_page_look_base(page, "original".into(), 300)),
        "scan.page.card_sheet"
    );
}
