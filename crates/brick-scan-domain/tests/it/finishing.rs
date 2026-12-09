use std::path::Path;

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::finish::ScanTrim;
use brick_scan_domain::api::types::{ScanCorners, ScanPage, ScanPdfOptions};
use brick_scan_imaging::decode;

use crate::documents::{failure_code, import};
use crate::open;
use crate::pdf_import::{pdf_bytes, write};

fn whole_page(engine: &ScanEngine, dir: &Path, pages: usize) -> (String, Vec<ScanPage>) {
    let pages = (0..pages).map(|n| import(engine, dir, &format!("p{n}"))).collect();
    let document = engine.create_document(None, "Lease".into(), pages).unwrap().id;
    for page in engine.get_document(document.clone()).unwrap().pages {
        engine.set_corners(page.id, None).unwrap();
    }
    let pages = engine.get_document(document.clone()).unwrap().pages;
    (document, pages)
}

fn shown(engine: &ScanEngine, page: &str) -> (u32, u32) {
    decode(&engine.render_page(page.into(), 4096).unwrap())
        .unwrap()
        .dimensions()
}

fn trim(x: f64, y: f64, width: f64, height: f64) -> ScanTrim {
    ScanTrim { x, y, width, height }
}

fn stored(engine: &ScanEngine, document: &str, index: usize) -> ScanPage {
    engine.get_document(document.into()).unwrap().pages[index].clone()
}

#[test]
fn adjustments_persist_change_the_page_and_returning_to_unchanged_restores_it() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, pages) = whole_page(&engine, dir.path(), 1);
    let page = pages[0].id.clone();
    let before = engine.render_page(page.clone(), 400).unwrap();
    let changed = engine.set_page_adjustments(page.clone(), 40, -30).unwrap();
    assert_eq!((changed.brightness, changed.contrast), (40, -30));
    assert_ne!(engine.render_page(page.clone(), 400).unwrap(), before);
    drop(engine);
    let engine = open(&dir, 1).unwrap();
    let reopened = stored(&engine, &document, 0);
    assert_eq!((reopened.brightness, reopened.contrast), (40, -30));
    engine.set_page_adjustments(page.clone(), 0, 0).unwrap();
    assert_eq!(engine.render_page(page, 400).unwrap(), before);
}

#[test]
fn adjustments_outside_the_range_are_refused_and_change_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, pages) = whole_page(&engine, dir.path(), 1);
    engine.set_page_adjustments(pages[0].id.clone(), 10, 10).unwrap();
    for (brightness, contrast) in [(101, 0), (0, -101), (1000, 1000)] {
        assert_eq!(
            failure_code(engine.set_page_adjustments(pages[0].id.clone(), brightness, contrast)),
            "scan.page.invalid_adjustment"
        );
    }
    let page = stored(&engine, &document, 0);
    assert_eq!((page.brightness, page.contrast), (10, 10));
    assert_eq!(
        failure_code(engine.set_page_adjustments("missing".into(), 0, 0)),
        "scan.page.not_found"
    );
}

#[test]
fn document_adjustments_reach_every_page_of_the_document_and_no_other() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, _) = whole_page(&engine, dir.path(), 3);
    let (other, _) = whole_page(&engine, dir.path(), 1);
    let pages = engine.set_document_adjustments(document.clone(), -20, 35).unwrap();
    assert_eq!(pages.len(), 3);
    for page in engine.get_document(document).unwrap().pages {
        assert_eq!((page.brightness, page.contrast), (-20, 35));
    }
    let untouched = stored(&engine, &other, 0);
    assert_eq!((untouched.brightness, untouched.contrast), (0, 0));
    assert_eq!(
        failure_code(engine.set_document_adjustments("missing".into(), 0, 0)),
        "scan.document.not_found"
    );
}

#[test]
fn imported_pdf_pages_refuse_adjustments_and_trim() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let path = write(dir.path(), "in.pdf", &pdf_bytes(1));
    let document = engine.import_pdf(path, None, "Lease".into()).unwrap().id;
    let page = stored(&engine, &document, 0).id;
    assert_eq!(
        failure_code(engine.set_page_adjustments(page.clone(), 10, 0)),
        "scan.page.imported_pdf"
    );
    assert_eq!(
        failure_code(engine.set_document_adjustments(document, 10, 0)),
        "scan.page.imported_pdf"
    );
    assert_eq!(
        failure_code(engine.set_trim(page, Some(trim(0.1, 0.1, 0.5, 0.5)))),
        "scan.page.imported_pdf"
    );
}

#[test]
fn a_trim_keeps_part_of_the_page_and_removing_it_restores_the_whole_page() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, pages) = whole_page(&engine, dir.path(), 1);
    let page = pages[0].id.clone();
    let whole = engine.render_page(page.clone(), 4096).unwrap();
    let trimmed = engine.set_trim(page.clone(), Some(trim(0.25, 0.25, 0.5, 0.5))).unwrap();
    assert!(trimmed.trim.is_some());
    assert_eq!(shown(&engine, &page), (60, 80));
    assert_eq!(
        decode(&engine.render_page_untrimmed(page.clone(), 4096).unwrap())
            .unwrap()
            .dimensions(),
        (120, 160)
    );
    drop(engine);
    let engine = open(&dir, 1).unwrap();
    assert!(stored(&engine, &document, 0).trim.is_some());
    let restored = engine.set_trim(page.clone(), None).unwrap();
    assert!(restored.trim.is_none());
    assert_eq!(engine.render_page(page, 4096).unwrap(), whole);
}

#[test]
fn a_whole_page_trim_is_the_same_as_none() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (_, pages) = whole_page(&engine, dir.path(), 1);
    let page = engine
        .set_trim(pages[0].id.clone(), Some(trim(0.0, 0.0, 1.0, 1.0)))
        .unwrap();
    assert!(page.trim.is_none());
}

#[test]
fn a_trim_too_small_to_read_or_outside_the_page_is_refused_and_changes_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, pages) = whole_page(&engine, dir.path(), 1);
    let page = pages[0].id.clone();
    engine.set_trim(page.clone(), Some(trim(0.1, 0.1, 0.8, 0.8))).unwrap();
    assert_eq!(
        failure_code(engine.set_trim(page.clone(), Some(trim(0.1, 0.1, 0.05, 0.5)))),
        "scan.page.trim_too_small"
    );
    for outside in [
        trim(0.6, 0.1, 0.5, 0.5),
        trim(-0.1, 0.0, 0.5, 0.5),
        trim(f64::NAN, 0.0, 0.5, 0.5),
    ] {
        assert_eq!(
            failure_code(engine.set_trim(page.clone(), Some(outside))),
            "scan.page.invalid_trim"
        );
    }
    let kept = stored(&engine, &document, 0).trim.unwrap();
    assert_eq!((kept.x, kept.width), (0.1, 0.8));
    assert_eq!(
        ScanEngine::trim_problem(120, 160, None, trim(0.1, 0.1, 0.05, 0.5)).as_deref(),
        Some("too_small")
    );
    assert_eq!(ScanEngine::trim_problem(120, 160, None, trim(0.1, 0.1, 0.5, 0.5)), None);
}

#[test]
fn rotation_turns_the_trimmed_page() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (_, pages) = whole_page(&engine, dir.path(), 1);
    let page = pages[0].id.clone();
    engine.set_trim(page.clone(), Some(trim(0.0, 0.0, 1.0, 0.5))).unwrap();
    assert_eq!(shown(&engine, &page), (120, 80));
    engine.rotate_page(page.clone(), 1).unwrap();
    assert_eq!(shown(&engine, &page), (80, 120));
}

fn square(side: f64) -> ScanCorners {
    ScanCorners {
        top_left_x: 0.0,
        top_left_y: 0.0,
        top_right_x: side,
        top_right_y: 0.0,
        bottom_right_x: side,
        bottom_right_y: side,
        bottom_left_x: 0.0,
        bottom_left_y: side,
    }
}

#[test]
fn new_corners_keep_a_trim_that_still_fits_and_remove_one_that_does_not() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, pages) = whole_page(&engine, dir.path(), 1);
    let page = pages[0].id.clone();
    let chosen = trim(0.2, 0.2, 0.3, 0.3);
    engine.set_trim(page.clone(), Some(chosen)).unwrap();
    let kept = engine.set_corners(page.clone(), Some(square(118.0))).unwrap();
    assert_eq!(kept.trim.map(|t| (t.x, t.width)), Some((0.2, 0.3)));
    let removed = engine.set_corners(page.clone(), Some(square(60.0))).unwrap();
    assert!(removed.trim.is_none());
    assert!(stored(&engine, &document, 0).trim.is_none());
}

#[test]
fn exported_images_and_pdf_pages_show_the_trimmed_and_adjusted_page() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, pages) = whole_page(&engine, dir.path(), 2);
    engine
        .set_trim(pages[0].id.clone(), Some(trim(0.0, 0.0, 1.0, 0.5)))
        .unwrap();
    engine.set_page_adjustments(pages[1].id.clone(), 60, 0).unwrap();
    let folder = dir.path().join("images");
    std::fs::create_dir(&folder).unwrap();
    let written = engine
        .export_images(
            engine.new_ticket(),
            document.clone(),
            None,
            "png".into(),
            folder.to_string_lossy().into_owned(),
            "Lease".into(),
        )
        .unwrap();
    let first = image::open(&written[0]).unwrap().to_rgb8();
    assert_eq!(first.dimensions(), (120, 80));
    let second = image::open(&written[1]).unwrap().to_rgb8();
    let rendered = decode(&engine.render_page(pages[1].id.clone(), 4096).unwrap()).unwrap();
    let mean = |image: &image::RgbImage| image.pixels().map(|p| f64::from(p.0[1])).sum::<f64>() / image.len() as f64;
    assert!((mean(&second) - mean(&rendered)).abs() < 3.0);
    let out = dir.path().join("lease.pdf");
    engine
        .export_pdf(
            engine.new_ticket(),
            document,
            out.to_string_lossy().into_owned(),
            ScanPdfOptions {
                paper: "fit_image".into(),
                target_bytes: None,
                password: None,
                watermark: None,
                text_layer: false,
                markings: false,
            },
        )
        .unwrap();
    let pdf = lopdf::Document::load(&out).unwrap();
    let first_page = *pdf.get_pages().values().next().unwrap();
    let images = pdf.get_page_images(first_page).unwrap();
    assert_eq!((images[0].width, images[0].height), (120, 80));
}

#[test]
fn merging_and_the_data_archive_keep_adjustments_and_trim() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (first, pages) = whole_page(&engine, dir.path(), 1);
    let (second, _) = whole_page(&engine, dir.path(), 1);
    engine
        .set_trim(pages[0].id.clone(), Some(trim(0.1, 0.2, 0.5, 0.6)))
        .unwrap();
    engine.set_page_adjustments(pages[0].id.clone(), -15, 25).unwrap();
    let finish = |page: &ScanPage| {
        (
            page.brightness,
            page.contrast,
            page.trim.map(|t| (t.x, t.y, t.width, t.height)),
        )
    };
    let expected = finish(&stored(&engine, &first, 0));
    let merged = engine
        .merge_documents(engine.new_ticket(), vec![first, second], None, "Both".into())
        .unwrap();
    assert_eq!(finish(&stored(&engine, &merged.id, 0)), expected);
    let archive = dir.path().join("all.brickscan.zip");
    engine
        .export_archive(engine.new_ticket(), None, true, archive.to_string_lossy().into_owned())
        .unwrap();
    let target_dir = tempfile::tempdir().unwrap();
    let target = open(&target_dir, 2).unwrap();
    target
        .import_archive(target.new_ticket(), archive.to_string_lossy().into_owned())
        .unwrap();
    let carried = target
        .list_documents(None)
        .unwrap()
        .into_iter()
        .map(|document| finish(&target.get_document(document.id).unwrap().pages[0]))
        .filter(|page| *page == expected)
        .count();
    assert_eq!(carried, 2);
}
