use brick_scan_domain::api::types::ScanPdfOptions;
use std::path::Path;

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::types::{ScanCardSide, ScanCorners};
use brick_scan_domain::pdf::A4_POINTS;
use image::{Rgb, RgbImage};
use lopdf::Document;

use crate::documents::failure_code;
use crate::open;

const RED: [u8; 3] = [210, 40, 40];
const BLUE: [u8; 3] = [40, 60, 210];

fn side(engine: &ScanEngine, dir: &Path, name: &str, colour: [u8; 3]) -> ScanCardSide {
    let image = RgbImage::from_fn(428, 270, |x, y| {
        let card = (14..414).contains(&x) && (10..260).contains(&y);
        let band = (60..370).contains(&x) && (70..200).contains(&y);
        Rgb(match (card, band) {
            (true, true) => colour,
            (true, false) => [242, 240, 236],
            _ => [30, 30, 30],
        })
    });
    let path = dir.join(format!("{name}.png"));
    image.save(&path).unwrap();
    let imported = engine.import_image(path.to_string_lossy().into_owned()).unwrap();
    ScanCardSide {
        file_id: imported.file_id,
        corners: Some(card_corners()),
    }
}

fn card_corners() -> ScanCorners {
    ScanCorners {
        top_left_x: 14.0,
        top_left_y: 10.0,
        top_right_x: 414.0,
        top_right_y: 10.0,
        bottom_right_x: 414.0,
        bottom_right_y: 260.0,
        bottom_left_x: 14.0,
        bottom_left_y: 260.0,
    }
}

pub fn card(engine: &ScanEngine, dir: &Path, back: bool) -> (String, String) {
    let front = side(engine, dir, "front", RED);
    let back = back.then(|| side(engine, dir, "back", BLUE));
    let document = engine
        .create_card_document(None, "Driving licence".into(), "a4".into(), front, back)
        .unwrap();
    let page = engine.get_document(document.id.clone()).unwrap().pages.remove(0).id;
    (document.id, page)
}

fn leaning(pixel: [u8; 3], colour: [u8; 3]) -> bool {
    let strongest = if colour[0] > colour[2] { 0 } else { 2 };
    let [r, g, b] = pixel.map(i32::from);
    let channels = [r, g, b];
    let lead = channels[strongest];
    channels
        .iter()
        .enumerate()
        .all(|(i, c)| i == strongest || lead > c + 60)
}

fn rows_of(sheet: &RgbImage, colour: [u8; 3]) -> Option<(u32, u32)> {
    let rows: Vec<u32> = sheet
        .enumerate_pixels()
        .filter(|(_, _, p)| leaning(p.0, colour))
        .map(|(_, y, _)| y)
        .collect();
    Some((*rows.iter().min()?, *rows.iter().max()?))
}

fn sheet(engine: &ScanEngine, page: &str) -> RgbImage {
    image::load_from_memory(&engine.render_page(page.into(), 1200).unwrap())
        .unwrap()
        .to_rgb8()
}

#[test]
fn a_card_page_shows_the_front_above_the_back_on_paper() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, page) = card(&engine, dir.path(), true);
    let detail = engine.get_document(document.clone()).unwrap();
    let card = detail.pages[0].card.as_ref().unwrap();
    assert_eq!(card.paper, "a4");
    let back = card.back.as_ref().unwrap();
    assert_eq!((back.width, back.height), (428, 270));
    assert_eq!(back.corners.as_ref().unwrap().bottom_right_x, 414.0);
    let sheet = sheet(&engine, &page);
    let ratio = f64::from(sheet.width()) / f64::from(sheet.height());
    assert!((ratio - 210.0 / 297.0).abs() < 0.01);
    let (_, front_bottom) = rows_of(&sheet, RED).unwrap();
    let (back_top, _) = rows_of(&sheet, BLUE).unwrap();
    assert!(back_top > front_bottom);
    let out = dir.path().join("card.pdf");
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
                markings: true,
            },
        )
        .unwrap();
    let pdf = Document::load(&out).unwrap();
    let id = *pdf.get_pages().values().next().unwrap();
    let media = pdf
        .get_dictionary(id)
        .unwrap()
        .get(b"MediaBox")
        .unwrap()
        .as_array()
        .unwrap()
        .clone();
    let height = media[3].as_float().unwrap();
    assert!((height - A4_POINTS.1).abs() < 0.5);
}

#[test]
fn a_skipped_back_leaves_only_the_front_and_no_back_to_adjust() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (_, page) = card(&engine, dir.path(), false);
    let sheet = sheet(&engine, &page);
    assert!(rows_of(&sheet, RED).is_some());
    assert!(rows_of(&sheet, BLUE).is_none());
    assert_eq!(
        failure_code(engine.set_back_corners(page.clone(), None)),
        "scan.page.no_card_back"
    );
    assert_eq!(
        failure_code(engine.render_back_original(page, 64)),
        "scan.page.no_card_back"
    );
}

#[test]
fn adjusting_the_back_keeps_the_front_and_checks_the_corners() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (_, page) = card(&engine, dir.path(), true);
    let before = rows_of(&sheet(&engine, &page), RED).unwrap();
    let mut outside = card_corners();
    outside.bottom_right_x = 5000.0;
    assert_eq!(
        failure_code(engine.set_back_corners(page.clone(), Some(outside))),
        "scan.page.invalid_corners"
    );
    engine.set_back_corners(page.clone(), None).unwrap();
    let after = sheet(&engine, &page);
    assert_eq!(rows_of(&after, RED).unwrap(), before);
    let dark_on_back = after
        .enumerate_pixels()
        .filter(|(_, y, p)| *y > before.1 && p.0.iter().all(|c| *c < 50))
        .count();
    assert!(dark_on_back > 0);
    engine.detect_back_edges(page).unwrap();
}

#[test]
fn card_pages_refuse_size_presets_and_facing_splits() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (_, page) = card(&engine, dir.path(), true);
    assert_eq!(
        failure_code(engine.set_page_size(page.clone(), Some("letter".into()))),
        "scan.page.card_sheet"
    );
    assert_eq!(
        failure_code(engine.split_facing_pages(page, 0.5, false)),
        "scan.page.card_sheet"
    );
}

#[test]
fn a_merged_copy_keeps_its_back_after_the_card_is_purged() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, page) = card(&engine, dir.path(), true);
    let expected = sheet(&engine, &page);
    let other = crate::documents::import(&engine, dir.path(), "plain");
    let plain = engine.create_document(None, "Plain".into(), vec![other]).unwrap().id;
    let merged = engine
        .merge_documents(engine.new_ticket(), vec![document.clone(), plain], None, "Copy".into())
        .unwrap();
    engine.delete_document(document).unwrap();
    let before = crate::documents::stored_files(&dir).len();
    engine.purge_deleted(None).unwrap();
    assert_eq!(crate::documents::stored_files(&dir).len(), before - 2);
    let copy = engine.get_document(merged.id).unwrap().pages.remove(0).id;
    let rendered = sheet(&engine, &copy);
    assert!(rows_of(&expected, BLUE).is_some());
    assert_eq!(rows_of(&rendered, BLUE), rows_of(&expected, BLUE));
}

#[test]
fn the_data_archive_carries_the_back_and_its_corners() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (_, page) = card(&engine, dir.path(), true);
    let expected = sheet(&engine, &page);
    let archive = dir.path().join("all.brickscan.zip");
    engine
        .export_archive(engine.new_ticket(), None, true, archive.to_string_lossy().into_owned())
        .unwrap();
    let target_dir = tempfile::tempdir().unwrap();
    let target = open(&target_dir, 2).unwrap();
    target
        .import_archive(target.new_ticket(), archive.to_string_lossy().into_owned())
        .unwrap();
    let document = target.list_documents(None).unwrap().remove(0);
    let imported = target.get_document(document.id).unwrap().pages.remove(0);
    assert!(imported.card.as_ref().unwrap().back.is_some());
    let rendered = sheet(&target, &imported.id);
    assert!(rows_of(&expected, BLUE).is_some());
    assert_eq!(rows_of(&rendered, BLUE), rows_of(&expected, BLUE));
}

fn page_image(engine: &ScanEngine, page: &str) -> RgbImage {
    image::load_from_memory(&engine.render_page(page.into(), 1200).unwrap())
        .unwrap()
        .to_rgb8()
}

#[test]
fn one_side_per_page_gives_the_front_then_the_back_at_card_size() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, _) = card(&engine, dir.path(), true);
    let pages = engine.set_card_layout(document.clone(), true, "a4".into()).unwrap();
    assert_eq!(pages.len(), 2);
    assert_eq!(engine.get_document(document).unwrap().document.page_count, 2);
    for (page, (own, other)) in pages.iter().zip([(RED, BLUE), (BLUE, RED)]) {
        assert!(page.card.is_none());
        assert_eq!(page.page_size.as_deref(), Some("id_1"));
        let image = page_image(&engine, &page.id);
        let ratio = f64::from(image.width()) / f64::from(image.height());
        assert!((ratio - 85.6 / 53.98).abs() < 0.02);
        assert!(rows_of(&image, own).is_some());
        assert!(rows_of(&image, other).is_none());
    }
}

#[test]
fn switching_back_to_one_sheet_restores_the_sheet_and_keeps_every_file() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, page) = card(&engine, dir.path(), true);
    let expected = sheet(&engine, &page);
    let files = crate::documents::stored_files(&dir);
    engine.set_card_layout(document.clone(), true, "a4".into()).unwrap();
    let pages = engine.set_card_layout(document.clone(), false, "a4".into()).unwrap();
    assert_eq!(pages.len(), 1);
    let back = pages[0].card.as_ref().unwrap().back.as_ref().unwrap();
    assert_eq!(back.corners.as_ref().unwrap().bottom_right_x, 414.0);
    let restored = sheet(&engine, &pages[0].id);
    assert_eq!(rows_of(&restored, RED), rows_of(&expected, RED));
    assert_eq!(rows_of(&restored, BLUE), rows_of(&expected, BLUE));
    assert_eq!(crate::documents::stored_files(&dir), files);
}

#[test]
fn asking_for_the_layout_a_card_already_has_changes_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, page) = card(&engine, dir.path(), true);
    let same = engine.set_card_layout(document.clone(), false, "a4".into()).unwrap();
    assert_eq!(same[0].id, page);
    let sides = engine.set_card_layout(document.clone(), true, "a4".into()).unwrap();
    let again = engine.set_card_layout(document, true, "a4".into()).unwrap();
    let ids =
        |pages: &[brick_scan_domain::api::types::ScanPage]| pages.iter().map(|p| p.id.clone()).collect::<Vec<_>>();
    assert_eq!(ids(&again), ids(&sides));
}

#[test]
fn a_layout_is_refused_without_two_sides_and_leaves_the_document_alone() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (front_only, page) = card(&engine, dir.path(), false);
    assert_eq!(
        failure_code(engine.set_card_layout(front_only.clone(), true, "a4".into())),
        "scan.page.no_card_back"
    );
    assert_eq!(engine.get_document(front_only).unwrap().pages[0].id, page);
    let other = crate::documents::import(&engine, dir.path(), "plain");
    let plain = engine.create_document(None, "Plain".into(), vec![other]).unwrap().id;
    assert_eq!(
        failure_code(engine.set_card_layout(plain.clone(), false, "a4".into())),
        "scan.document.no_card_sides"
    );
    assert_eq!(
        failure_code(engine.set_card_layout(plain.clone(), true, "id_1".into())),
        "scan.pdf.unknown_paper"
    );
    assert_eq!(engine.get_document(plain).unwrap().pages.len(), 1);
    assert_eq!(
        failure_code(engine.set_card_layout("missing".into(), true, "a4".into())),
        "scan.document.not_found"
    );
}

#[test]
fn a_default_title_follows_the_page_count_through_a_layout_switch() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    engine.set_page_words(vec!["1 page".into(), "2 pages".into()]).unwrap();
    let front = side(&engine, dir.path(), "front", RED);
    let back = side(&engine, dir.path(), "back", BLUE);
    let document = engine
        .create_card_document_with_default_title(None, "Scan, 1 page".into(), "a4".into(), front, Some(back))
        .unwrap();
    engine.set_card_layout(document.id.clone(), true, "a4".into()).unwrap();
    assert_eq!(
        engine.get_document(document.id.clone()).unwrap().document.title,
        "Scan, 2 pages"
    );
    engine.set_card_layout(document.id.clone(), false, "a4".into()).unwrap();
    assert_eq!(engine.get_document(document.id).unwrap().document.title, "Scan, 1 page");
}
