use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::types::{ScanNewPage, ScanPlacement};
use image::RgbImage;

use crate::documents::{failure_code, import, stored_files};
use crate::open;

fn lease(engine: &ScanEngine, dir: &std::path::Path) -> (String, Vec<String>) {
    let pages: Vec<ScanNewPage> = (0..2).map(|n| import(engine, dir, &format!("p{n}"))).collect();
    let id = engine.create_document(None, "Lease".into(), pages).unwrap().id;
    let pages = engine.get_document(id.clone()).unwrap().pages;
    (id, pages.into_iter().map(|page| page.id).collect())
}

fn text_at(page: &str, text: &str, left: f64, top: f64, width: f64) -> ScanPlacement {
    ScanPlacement {
        page_id: page.into(),
        signature_id: None,
        text: Some(text.into()),
        left,
        top,
        width,
    }
}

fn shown(engine: &ScanEngine, page: &str) -> RgbImage {
    image::load_from_memory(&engine.render_page(page.into(), 400).unwrap())
        .unwrap()
        .to_rgb8()
}

fn stamp(engine: &ScanEngine, document: &str, placements: Vec<ScanPlacement>) -> Result<String, String> {
    engine
        .place_signatures(
            engine.new_ticket(),
            document.into(),
            placements,
            None,
            0.0,
            "Lease (stamped)".into(),
        )
        .map(|made| made.id)
        .map_err(|failure| failure.code)
}

#[test]
fn a_text_stamp_changes_its_page_only_inside_its_box() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 9).unwrap();
    let (document, pages) = lease(&engine, dir.path());
    let before: Vec<RgbImage> = pages.iter().map(|page| shown(&engine, page)).collect();
    let made = stamp(
        &engine,
        &document,
        vec![text_at(&pages[0], "PAID 09/12/2026", 0.25, 0.4, 0.5)],
    )
    .unwrap();
    let new_pages = engine.get_document(made).unwrap().pages;
    let after = shown(&engine, &new_pages[0].id);
    assert_eq!(after.dimensions(), before[0].dimensions());
    let (width, height) = after.dimensions();
    let mut inside = 0;
    for (x, y, pixel) in after.enumerate_pixels() {
        let old = before[0].get_pixel(x, y);
        let moved = pixel.0.iter().zip(old.0).any(|(new, old)| new.abs_diff(old) > 40);
        if !moved {
            continue;
        }
        let (fx, fy) = (f64::from(x) / f64::from(width), f64::from(y) / f64::from(height));
        assert!((0.23..0.77).contains(&fx) && (0.38..0.55).contains(&fy), "{fx} {fy}");
        inside += 1;
    }
    assert!(inside > 50, "{inside}");
    assert_eq!(shown(&engine, &new_pages[1].id), before[1]);
    let still: Vec<RgbImage> = pages.iter().map(|page| shown(&engine, page)).collect();
    assert_eq!(still, before);
}

#[test]
fn text_and_a_drawn_signature_go_into_one_new_document() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 9).unwrap();
    let (document, pages) = lease(&engine, dir.path());
    let drawn = ScanPlacement {
        page_id: pages[1].clone(),
        signature_id: None,
        text: None,
        left: 0.3,
        top: 0.6,
        width: 0.3,
    };
    let made = engine
        .place_signatures(
            engine.new_ticket(),
            document.clone(),
            vec![text_at(&pages[0], "Approved", 0.2, 0.2, 0.4), drawn],
            Some(crate::signatures::scribble()),
            6.0,
            "Lease (signed)".into(),
        )
        .unwrap();
    assert_eq!(made.page_count, 2);
    let new_pages = engine.get_document(made.id).unwrap().pages;
    for (new, old) in new_pages.iter().zip(&pages) {
        assert_ne!(shown(&engine, &new.id), shown(&engine, old));
    }
    assert_eq!(engine.list_documents(None).unwrap().len(), 2);
}

#[test]
fn a_stamp_that_cannot_be_drawn_is_refused_and_stores_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 9).unwrap();
    let (document, pages) = lease(&engine, dir.path());
    let stored = stored_files(&dir);
    let page = pages[0].as_str();
    let long = "a".repeat(101);
    for (placement, code) in [
        (text_at(page, &long, 0.1, 0.1, 0.5), "scan.stamp.text_too_long"),
        (text_at(page, "  ", 0.1, 0.1, 0.5), "scan.stamp.text_too_long"),
        (text_at(page, "承認", 0.1, 0.1, 0.5), "scan.stamp.text_unsupported"),
        (text_at(page, "Paid", 0.7, 0.1, 0.5), "scan.signature.out_of_bounds"),
        (text_at(page, "Paid", 0.1, 0.99, 0.5), "scan.signature.out_of_bounds"),
    ] {
        assert_eq!(stamp(&engine, &document, vec![placement]).unwrap_err(), code);
    }
    assert_eq!(stored_files(&dir), stored);
    assert_eq!(failure_code(engine.preview_stamp(long)), "scan.stamp.text_too_long");
    let ink = engine.preview_stamp("Paid".into()).unwrap();
    assert!(ink.width > ink.height);
    assert_eq!(stored_files(&dir), stored);
}
