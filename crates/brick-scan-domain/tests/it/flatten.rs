use std::path::Path;

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::types::ScanNewPage;
use brick_scan_imaging::render_text;
use image::{Rgb, RgbImage, imageops};

use crate::documents::{failure_code, stored_files};
use crate::open;
use crate::text::states;

const WORDS: [&str; 8] = [
    "Harbour ledger entries for March",
    "Seventeen crates of lemons arrived",
    "Zanzibar cloves were weighed twice",
    "Payment follows within thirty days",
    "Captain Morwenna signed the manifest",
    "Customs kept the yellow duplicate",
    "Return the pallets before Friday",
    "Nothing further was reported today",
];

fn written() -> RgbImage {
    let mut page = RgbImage::from_pixel(1000, 1400, Rgb([255, 255, 255]));
    for (row, text) in WORDS.iter().enumerate() {
        let ink = render_text(text, 44).unwrap();
        let mut dark = RgbImage::from_pixel(ink.width(), ink.height(), Rgb([255, 255, 255]));
        for (x, y, pixel) in ink.enumerate_pixels() {
            let shade = 255 - pixel[3];
            dark.put_pixel(x, y, Rgb([shade, shade, shade]));
        }
        imageops::overlay(&mut page, &dark, 70, 170 + 140 * i64::try_from(row).unwrap());
    }
    page
}

fn bent(flat: &RgbImage) -> RgbImage {
    let (width, height) = flat.dimensions();
    RgbImage::from_fn(width, height, |x, y| {
        let u = 2.0 * f64::from(x) / f64::from(width) - 1.0;
        let v = f64::from(y) / f64::from(height);
        let shift = (0.02 + 0.03 * v) * (u * u - 1.0) * f64::from(height);
        let from = (f64::from(y) - shift).round().clamp(0.0, f64::from(height - 1)) as u32;
        *flat.get_pixel(x, from)
    })
}

fn new_page(engine: &ScanEngine, dir: &Path, name: &str, image: &RgbImage) -> ScanNewPage {
    let path = dir.join(format!("{name}.png"));
    image.save(&path).unwrap();
    let imported = engine.import_image(path.to_string_lossy().into_owned()).unwrap();
    ScanNewPage {
        file_id: imported.file_id,
        corners: None,
        look: "original".into(),
        quarter_turns: 0,
    }
}

fn document(engine: &ScanEngine, dir: &Path, images: &[RgbImage]) -> (String, Vec<String>) {
    let pages = images
        .iter()
        .enumerate()
        .map(|(n, image)| new_page(engine, dir, &format!("p{n}"), image))
        .collect();
    let id = engine.create_document(None, "Ledger".into(), pages).unwrap().id;
    let pages = engine.get_document(id.clone()).unwrap().pages;
    (id, pages.into_iter().map(|page| page.id).collect())
}

fn blank() -> RgbImage {
    RgbImage::from_pixel(1000, 1400, Rgb([240, 238, 232]))
}

fn shown(engine: &ScanEngine, page: &str) -> RgbImage {
    image::load_from_memory(&engine.render_page(page.into(), 1400).unwrap())
        .unwrap()
        .to_rgb8()
}

fn top(page: &RgbImage, from: u32) -> f64 {
    (100..330)
        .find(|y| (from..from + 80).any(|x| page.get_pixel(x, *y)[0] < 120))
        .map(f64::from)
        .unwrap()
}

fn lean(page: &RgbImage) -> f64 {
    top(page, 460) - top(page, 80)
}

fn sag(page: &RgbImage) -> f64 {
    (lean(page) - lean(&written())).abs()
}

fn read(engine: &ScanEngine, document: &str, page: &str) -> String {
    engine
        .recognise_text(engine.new_ticket(), document.into(), vec![])
        .unwrap();
    let lines = engine.page_text(page.into()).unwrap();
    lines
        .iter()
        .map(|line| line.text.as_str())
        .collect::<Vec<_>>()
        .join(" ")
}

#[test]
fn a_bent_page_is_levelled_everywhere_and_turning_it_off_brings_the_page_back() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 5).unwrap();
    let (id, pages) = document(&engine, dir.path(), &[bent(&written())]);
    let page = pages[0].clone();
    let before = engine.render_page(page.clone(), 1400).unwrap();
    assert!(sag(&shown(&engine, &page)) > 10.0);
    read(&engine, &id, &page);
    let originals = stored_files(&dir);
    let tried = image::load_from_memory(&engine.preview_flatten(page.clone(), 1400).unwrap())
        .unwrap()
        .to_rgb8();
    assert!(sag(&tried) <= 4.0, "{}", sag(&tried));
    assert_eq!(engine.render_page(page.clone(), 1400).unwrap(), before);
    assert_eq!(states(&engine, &id), ["done"]);
    let report = engine.flatten_page(engine.new_ticket(), page.clone(), true).unwrap();
    assert_eq!((report.flattened, report.refused), (vec![page.clone()], vec![]));
    assert!(engine.get_document(id.clone()).unwrap().pages[0].flattened);
    assert!(sag(&shown(&engine, &page)) <= 4.0);
    assert_eq!(shown(&engine, &page).dimensions(), (1000, 1400));
    assert_eq!(states(&engine, &id), ["none"]);
    let text = read(&engine, &id, &page);
    for word in ["Zanzibar", "Morwenna", "pallets"] {
        assert!(text.contains(word), "{text}");
    }
    let folder = dir.path().join("out");
    std::fs::create_dir(&folder).unwrap();
    let files = engine
        .export_images(
            engine.new_ticket(),
            id.clone(),
            None,
            "png".into(),
            folder.to_string_lossy().into_owned(),
            "Ledger".into(),
        )
        .unwrap();
    assert!(sag(&image::open(&files[0]).unwrap().to_rgb8()) <= 4.0);
    assert_eq!(stored_files(&dir), originals);
    engine.flatten_page(engine.new_ticket(), page.clone(), false).unwrap();
    assert!(!engine.get_document(id).unwrap().pages[0].flattened);
    assert_eq!(engine.render_page(page, 1400).unwrap(), before);
}

#[test]
fn a_flat_page_keeps_its_shape_when_flattened() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (_, pages) = document(&engine, dir.path(), &[written()]);
    let before = shown(&engine, &pages[0]);
    engine
        .flatten_page(engine.new_ticket(), pages[0].clone(), true)
        .unwrap();
    let after = shown(&engine, &pages[0]);
    assert_eq!(after.dimensions(), before.dimensions());
    assert!(sag(&after) <= 2.0);
    for from in [80, 300, 460] {
        assert!(
            (top(&after, from) - top(&before, from)).abs() <= 3.0,
            "{from} {} {}",
            top(&after, from),
            top(&before, from)
        );
    }
}

#[test]
fn a_page_with_nothing_to_go_by_is_refused_and_left_alone() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (id, pages) = document(&engine, dir.path(), &[blank()]);
    let before = engine.render_page(pages[0].clone(), 800).unwrap();
    assert_eq!(
        failure_code(engine.flatten_page(engine.new_ticket(), pages[0].clone(), true)),
        "scan.retouch.cannot_flatten"
    );
    assert_eq!(
        failure_code(engine.preview_flatten(pages[0].clone(), 800)),
        "scan.retouch.cannot_flatten"
    );
    assert_eq!(
        failure_code(engine.flatten_page(engine.new_ticket(), "missing".into(), true)),
        "scan.page.not_found"
    );
    assert!(!engine.get_document(id).unwrap().pages[0].flattened);
    assert_eq!(engine.render_page(pages[0].clone(), 800).unwrap(), before);
}

#[test]
fn a_whole_document_is_flattened_and_the_pages_that_cannot_be_are_named() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (id, pages) = document(&engine, dir.path(), &[bent(&written()), blank(), bent(&written())]);
    let report = engine.flatten_document(engine.new_ticket(), id.clone(), true).unwrap();
    assert_eq!(report.flattened, [pages[0].clone(), pages[2].clone()]);
    assert_eq!(report.refused, [pages[1].clone()]);
    assert!(!report.cancelled);
    let flags: Vec<bool> = engine
        .get_document(id.clone())
        .unwrap()
        .pages
        .iter()
        .map(|page| page.flattened)
        .collect();
    assert_eq!(flags, [true, false, true]);
    engine.flatten_document(engine.new_ticket(), id.clone(), false).unwrap();
    assert!(
        engine
            .get_document(id)
            .unwrap()
            .pages
            .iter()
            .all(|page| !page.flattened)
    );
    assert_eq!(
        failure_code(engine.flatten_document(engine.new_ticket(), "missing".into(), true)),
        "scan.document.not_found"
    );
}

#[test]
fn flattening_follows_new_corners_a_merge_and_the_archive() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (id, pages) = document(&engine, dir.path(), &[bent(&written())]);
    let (other, _) = document(&engine, dir.path(), &[blank()]);
    engine
        .flatten_page(engine.new_ticket(), pages[0].clone(), true)
        .unwrap();
    let merged = engine
        .merge_documents(engine.new_ticket(), vec![id.clone(), other], None, "Both".into())
        .unwrap();
    let copies = engine.get_document(merged.id).unwrap().pages;
    assert_eq!(copies.iter().map(|p| p.flattened).collect::<Vec<_>>(), [true, false]);
    assert!(sag(&shown(&engine, &copies[0].id)) <= 4.0);
    let archive = dir.path().join("all.brickscan.zip").to_string_lossy().into_owned();
    engine
        .export_archive(engine.new_ticket(), None, true, archive.clone())
        .unwrap();
    let target_dir = tempfile::tempdir().unwrap();
    let target = open(&target_dir, 2).unwrap();
    assert!(
        target
            .import_archive(target.new_ticket(), archive)
            .unwrap()
            .refused
            .is_empty()
    );
    let copy = target
        .list_documents(None)
        .unwrap()
        .into_iter()
        .flat_map(|found| target.get_document(found.id).unwrap().pages)
        .find(|page| page.flattened)
        .unwrap();
    assert!(copy.flattened);
    assert!(sag(&shown(&target, &copy.id)) <= 4.0);
    let whole = brick_scan_domain::api::types::ScanCorners {
        top_left_x: 0.0,
        top_left_y: 0.0,
        top_right_x: 1000.0,
        top_right_y: 0.0,
        bottom_right_x: 1000.0,
        bottom_right_y: 1400.0,
        bottom_left_x: 0.0,
        bottom_left_y: 1400.0,
    };
    let changed = engine.set_corners(pages[0].clone(), Some(whole)).unwrap();
    assert!(changed.flattened);
    assert!(sag(&shown(&engine, &pages[0])) <= 4.0);
}
