use brick_scan_domain::api::types::ScanPdfOptions;
use std::fs;
use std::path::Path;

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::types::{ScanExportedFile, ScanFailure, ScanNewPage};
use image::{Rgb, RgbImage};
use lopdf::Document;

use crate::documents::failure_code;
use crate::open;

fn grainy_photo(dir: &Path, name: &str) -> String {
    let mut state = 17_u32;
    let image = RgbImage::from_fn(1500, 2000, |x, y| {
        state = state.wrapping_mul(1_103_515_245).wrapping_add(12_345);
        let grain = (state >> 27) as u8;
        Rgb([120 + grain + (x % 60) as u8, 90 + grain, 150 + grain + (y % 40) as u8])
    });
    let path = dir.join(format!("{name}.png"));
    image.save(&path).unwrap();
    path.to_string_lossy().into_owned()
}

pub fn photo_document(engine: &ScanEngine, dir: &Path, pages: usize) -> String {
    let pages = (0..pages)
        .map(|n| {
            let imported = engine.import_image(grainy_photo(dir, &format!("photo{n}"))).unwrap();
            ScanNewPage {
                file_id: imported.file_id,
                corners: None,
                look: "original".into(),
                quarter_turns: 0,
            }
        })
        .collect();
    engine.create_document(None, "Photos".into(), pages).unwrap().id
}

fn export(
    engine: &ScanEngine,
    document: &str,
    out: &Path,
    target: Option<u64>,
) -> Result<ScanExportedFile, ScanFailure> {
    engine.export_pdf(
        engine.new_ticket(),
        document.into(),
        out.to_string_lossy().into_owned(),
        ScanPdfOptions {
            paper: "fit_image".into(),
            target_bytes: target,
            password: None,
            watermark: None,
            text_layer: false,
            markings: true,
        },
    )
}

fn largest_image_side(path: &Path) -> i64 {
    let pdf = Document::load(path).unwrap();
    pdf.get_pages()
        .values()
        .flat_map(|&id| pdf.get_page_images(id).unwrap())
        .map(|image| image.width.max(image.height))
        .max()
        .unwrap()
}

#[test]
fn a_size_target_is_met_with_every_page_kept_and_the_originals_untouched() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 4).unwrap();
    let document = photo_document(&engine, dir.path(), 2);
    let full = export(&engine, &document, &dir.path().join("full.pdf"), None).unwrap();
    let target = full.byte_size / 3;
    let small_path = dir.path().join("small.pdf");
    let small = export(&engine, &document, &small_path, Some(target)).unwrap();
    assert!(!small.over_target);
    assert!(small.byte_size <= target);
    assert_eq!(fs::metadata(&small_path).unwrap().len(), small.byte_size);
    assert_eq!(small.page_count, 2);
    assert!(largest_image_side(&small_path) < largest_image_side(&dir.path().join("full.pdf")));
    let again = export(&engine, &document, &dir.path().join("again.pdf"), None).unwrap();
    assert_eq!(again.byte_size, full.byte_size);
}

#[test]
fn an_unreachable_target_gives_the_smallest_readable_file_and_says_so() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 4).unwrap();
    let document = photo_document(&engine, dir.path(), 2);
    let full = export(&engine, &document, &dir.path().join("full.pdf"), None).unwrap();
    let path = dir.path().join("tiny.pdf");
    let tiny = export(&engine, &document, &path, Some(60_000)).unwrap();
    assert!(tiny.over_target);
    assert!(tiny.byte_size > 60_000 && tiny.byte_size < full.byte_size / 3);
    assert_eq!(tiny.page_count, 2);
    assert!(largest_image_side(&path) >= 1000);
}

#[test]
fn a_target_below_any_useful_size_is_refused_before_work_starts() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 4).unwrap();
    let document = photo_document(&engine, dir.path(), 1);
    let path = dir.path().join("none.pdf");
    assert_eq!(
        failure_code(export(&engine, &document, &path, Some(10_000))),
        "scan.export.target_too_small"
    );
    assert!(!path.exists());
}
