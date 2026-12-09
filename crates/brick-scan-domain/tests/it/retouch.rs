use std::path::Path;

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::types::{ScanEraseStroke, ScanNewPage};
use image::{Rgb, RgbImage};

use crate::documents::{failure_code, stored_files};
use crate::open;
use crate::text::{recognised, states};

fn blotted(engine: &ScanEngine, dir: &Path, name: &str) -> ScanNewPage {
    let page = RgbImage::from_fn(300, 400, |x, y| {
        let blot = (i64::from(x) - 90).pow(2) + (i64::from(y) - 100).pow(2) <= 20 * 20;
        Rgb(if blot { [25, 20, 30] } else { [228, 226, 220] })
    });
    let path = dir.join(format!("{name}.png"));
    page.save(&path).unwrap();
    let imported = engine.import_image(path.to_string_lossy().into_owned()).unwrap();
    ScanNewPage {
        file_id: imported.file_id,
        corners: None,
        look: "original".into(),
        quarter_turns: 0,
    }
}

fn one_page(engine: &ScanEngine, dir: &Path) -> (String, String) {
    let document = engine
        .create_document(None, "Notes".into(), vec![blotted(engine, dir, "a")])
        .unwrap()
        .id;
    let page = engine.get_document(document.clone()).unwrap().pages[0].id.clone();
    (document, page)
}

fn dab(x: f64, y: f64, width: f64) -> Vec<ScanEraseStroke> {
    vec![ScanEraseStroke {
        width,
        points: vec![x, y],
    }]
}

fn shown(engine: &ScanEngine, page: &str) -> RgbImage {
    image::load_from_memory(&engine.render_page(page.into(), 400).unwrap())
        .unwrap()
        .to_rgb8()
}

fn dark(image: &RgbImage, x: f64, y: f64) -> bool {
    let px = (x * f64::from(image.width())) as u32;
    let py = (y * f64::from(image.height())) as u32;
    image.get_pixel(px, py)[0] < 120
}

#[test]
fn an_erased_blot_is_paper_in_every_view_and_clearing_brings_it_back() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, page) = one_page(&engine, dir.path());
    let before = engine.render_page(page.clone(), 400).unwrap();
    assert!(dark(&shown(&engine, &page), 0.3, 0.25));
    let originals = stored_files(&dir);
    let changed = engine.set_erase(page.clone(), dab(0.3, 0.25, 0.2)).unwrap();
    assert!(changed.erased);
    let after = shown(&engine, &page);
    let was = image::load_from_memory(&before).unwrap().to_rgb8();
    for (x, y, pixel) in after.enumerate_pixels() {
        let far = (f64::from(x) - 90.0).hypot(f64::from(y) - 100.0) > 36.0;
        let gap = (i32::from(pixel[0]) - if far { i32::from(was.get_pixel(x, y)[0]) } else { 228 }).abs();
        assert!(gap <= 12, "{x},{y}: {pixel:?}");
    }
    let folder = dir.path().join("out");
    std::fs::create_dir(&folder).unwrap();
    let files = engine
        .export_images(
            engine.new_ticket(),
            document,
            None,
            "png".into(),
            folder.to_string_lossy().into_owned(),
            "Notes".into(),
        )
        .unwrap();
    assert!(!dark(&image::open(&files[0]).unwrap().to_rgb8(), 0.3, 0.25));
    assert_eq!(stored_files(&dir), originals);
    let cleared = engine.set_erase(page.clone(), vec![]).unwrap();
    assert!(!cleared.erased);
    assert_eq!(engine.render_page(page, 400).unwrap(), before);
}

#[test]
fn strokes_painted_on_a_turned_page_stay_on_the_same_paper() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (_, page) = one_page(&engine, dir.path());
    engine.rotate_page(page.clone(), 1).unwrap();
    assert!(dark(&shown(&engine, &page), 0.75, 0.3));
    engine.set_erase(page.clone(), dab(0.75, 0.3, 0.2)).unwrap();
    assert!(!dark(&shown(&engine, &page), 0.75, 0.3));
    let listed = engine.erase_strokes(page.clone()).unwrap();
    assert!((listed[0].points[0] - 0.75).abs() < 1e-9 && (listed[0].points[1] - 0.3).abs() < 1e-9);
    engine.rotate_page(page.clone(), 3).unwrap();
    assert!(!dark(&shown(&engine, &page), 0.3, 0.25));
    let upright = engine.erase_strokes(page).unwrap();
    assert!((upright[0].points[0] - 0.3).abs() < 1e-9 && (upright[0].points[1] - 0.25).abs() < 1e-9);
}

#[test]
fn a_trial_erase_shows_the_result_and_stores_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (_, page) = one_page(&engine, dir.path());
    let before = engine.render_page(page.clone(), 400).unwrap();
    let plain = image::load_from_memory(&engine.preview_erase(page.clone(), vec![], 400).unwrap())
        .unwrap()
        .to_rgb8();
    assert!(dark(&plain, 0.3, 0.25));
    let tried = image::load_from_memory(&engine.preview_erase(page.clone(), dab(0.3, 0.25, 0.2), 400).unwrap())
        .unwrap()
        .to_rgb8();
    assert!(!dark(&tried, 0.3, 0.25));
    assert!(engine.erase_strokes(page.clone()).unwrap().is_empty());
    assert_eq!(engine.render_page(page, 400).unwrap(), before);
}

#[test]
fn erasing_outside_the_rules_is_refused_and_the_page_stays_as_it_was() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (_, page) = one_page(&engine, dir.path());
    let before = engine.render_page(page.clone(), 400).unwrap();
    let wide = vec![ScanEraseStroke {
        width: 0.5,
        points: vec![0.5, 0.0, 0.5, 1.0],
    }];
    let mut most = wide.clone();
    most.push(ScanEraseStroke {
        width: 0.2,
        points: vec![0.1, 0.0, 0.1, 1.0],
    });
    assert_eq!(
        failure_code(engine.set_erase(page.clone(), most.clone())),
        "scan.retouch.mask_too_large"
    );
    assert_eq!(
        failure_code(engine.preview_erase(page.clone(), most, 400)),
        "scan.retouch.mask_too_large"
    );
    for bad in [
        dab(1.2, 0.5, 0.1),
        dab(0.5, 0.5, 0.0),
        dab(0.5, 0.5, f64::NAN),
        dab(0.5, 0.5, 0.6),
    ] {
        assert_eq!(
            failure_code(engine.set_erase(page.clone(), bad)),
            "scan.retouch.invalid"
        );
    }
    assert_eq!(
        failure_code(engine.set_erase("missing".into(), dab(0.5, 0.5, 0.1))),
        "scan.page.not_found"
    );
    assert!(engine.erase_strokes(page.clone()).unwrap().is_empty());
    assert_eq!(engine.render_page(page.clone(), 400).unwrap(), before);
    engine.set_erase(page, wide).unwrap();
}

#[test]
fn a_page_copied_by_a_merge_keeps_its_erasing_and_changes_apart_from_its_source() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (first, page) = one_page(&engine, dir.path());
    let (second, _) = one_page(&engine, dir.path());
    engine.set_erase(page.clone(), dab(0.3, 0.25, 0.2)).unwrap();
    let merged = engine
        .merge_documents(engine.new_ticket(), vec![first, second], None, "Both".into())
        .unwrap();
    let pages = engine.get_document(merged.id).unwrap().pages;
    assert_eq!(pages.iter().map(|p| p.erased).collect::<Vec<_>>(), [true, false]);
    assert!(!dark(&shown(&engine, &pages[0].id), 0.3, 0.25));
    assert!(dark(&shown(&engine, &pages[1].id), 0.3, 0.25));
    engine.set_erase(pages[0].id.clone(), vec![]).unwrap();
    assert!(!dark(&shown(&engine, &page), 0.3, 0.25));
}

#[test]
fn an_erased_word_is_gone_from_the_text_once_the_page_is_read_again() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 5).unwrap();
    let (document, pages) = recognised(&engine, dir.path(), "Scan", &[&["Kept heading", "Zanzibar"]]);
    let originals = stored_files(&dir);
    engine
        .set_erase(
            pages[0].clone(),
            vec![ScanEraseStroke {
                width: 0.1,
                points: vec![0.05, 0.225, 0.95, 0.225],
            }],
        )
        .unwrap();
    assert_eq!(states(&engine, &document), ["none"]);
    engine.recognise_text(engine.new_ticket(), document, vec![]).unwrap();
    let lines = engine.page_text(pages[0].clone()).unwrap();
    let text = lines
        .iter()
        .map(|line| line.text.as_str())
        .collect::<Vec<_>>()
        .join(" ");
    assert!(text.contains("Kept heading"), "{text}");
    assert!(!text.contains("Zanzibar"), "{text}");
    assert_eq!(stored_files(&dir), originals);
}

#[test]
fn imported_pdf_pages_cannot_be_erased() {
    use pdf_writer::{Finish, Pdf, Rect, Ref};
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let mut pdf = Pdf::new();
    pdf.catalog(Ref::new(1)).pages(Ref::new(2));
    pdf.pages(Ref::new(2)).kids([Ref::new(10)]).count(1);
    pdf.page(Ref::new(10))
        .media_box(Rect::new(0.0, 0.0, 600.0, 300.0))
        .parent(Ref::new(2))
        .finish();
    let path = dir.path().join("in.pdf");
    std::fs::write(&path, pdf.finish()).unwrap();
    let document = engine
        .import_pdf(path.to_string_lossy().into_owned(), None, "Lease".into())
        .unwrap()
        .id;
    let page = engine.get_document(document).unwrap().pages[0].id.clone();
    assert_eq!(
        failure_code(engine.set_erase(page, dab(0.5, 0.5, 0.1))),
        "scan.page.imported_pdf"
    );
}

#[test]
fn an_archive_brings_the_erasing_back_with_the_page() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (_, page) = one_page(&engine, dir.path());
    engine.rotate_page(page.clone(), 1).unwrap();
    engine.set_erase(page.clone(), dab(0.75, 0.3, 0.2)).unwrap();
    let archive = dir.path().join("all.brickscan.zip").to_string_lossy().into_owned();
    engine
        .export_archive(engine.new_ticket(), None, true, archive.clone())
        .unwrap();
    let target_dir = tempfile::tempdir().unwrap();
    let target = open(&target_dir, 2).unwrap();
    let report = target.import_archive(target.new_ticket(), archive).unwrap();
    assert!(report.refused.is_empty());
    let document = target.list_documents(None).unwrap().remove(0).id;
    let copy = target.get_document(document).unwrap().pages.remove(0);
    assert!(copy.erased);
    assert!(!dark(&shown(&target, &copy.id), 0.75, 0.3));
    let strokes = target.erase_strokes(copy.id).unwrap();
    assert!((strokes[0].points[0] - 0.75).abs() < 1e-9 && (strokes[0].points[1] - 0.3).abs() < 1e-9);
}
