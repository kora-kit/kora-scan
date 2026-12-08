use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::types::{ScanCorners, ScanDocumentDetail};
use brick_scan_imaging::decode;

use crate::documents::{failure_code, import, stored_files};
use crate::open;

fn document_with(engine: &ScanEngine, dir: &tempfile::TempDir, pages: usize) -> ScanDocumentDetail {
    let pages = (0..pages)
        .map(|i| import(engine, dir.path(), &format!("p{i}")))
        .collect();
    let document = engine.create_document(None, "Lease".into(), pages).unwrap();
    engine.get_document(document.id).unwrap()
}

fn ids(detail: &ScanDocumentDetail) -> Vec<String> {
    detail.pages.iter().map(|p| p.id.clone()).collect()
}

fn corners(left: f64, top: f64, right: f64, bottom: f64) -> ScanCorners {
    ScanCorners {
        top_left_x: left,
        top_left_y: top,
        top_right_x: right,
        top_right_y: top,
        bottom_right_x: right,
        bottom_right_y: bottom,
        bottom_left_x: left,
        bottom_left_y: bottom,
    }
}

#[test]
fn reordering_by_a_permutation_persists_and_anything_else_changes_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let detail = document_with(&engine, &dir, 3);
    let [a, b, c] = <[String; 3]>::try_from(ids(&detail)).unwrap();
    let id = detail.document.id.clone();
    for bad in [
        vec![a.clone(), b.clone()],
        vec![a.clone(), a.clone(), b.clone()],
        vec![a.clone(), b.clone(), "x".into()],
    ] {
        assert_eq!(
            failure_code(engine.reorder_pages(id.clone(), bad)),
            "scan.page.order_not_permutation"
        );
    }
    assert_eq!(
        ids(&engine.get_document(id.clone()).unwrap()),
        [a.clone(), b.clone(), c.clone()]
    );
    engine
        .reorder_pages(id.clone(), vec![c.clone(), a.clone(), b.clone()])
        .unwrap();
    drop(engine);
    assert_eq!(ids(&open(&dir, 1).unwrap().get_document(id).unwrap()), [c, a, b]);
}

#[test]
fn four_quarter_turns_render_the_same_image_as_none() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = document_with(&engine, &dir, 1).pages[0].id.clone();
    let before = engine.render_page(page.clone(), 200).unwrap();
    let turned = engine.rotate_page(page.clone(), 1).unwrap();
    assert_eq!(turned.quarter_turns, 1);
    assert_ne!(engine.render_page(page.clone(), 200).unwrap(), before);
    engine.rotate_page(page.clone(), 3).unwrap();
    assert_eq!(engine.render_page(page, 200).unwrap(), before);
}

#[test]
fn a_look_reached_through_other_looks_renders_as_if_chosen_first() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = document_with(&engine, &dir, 1).pages[0].id.clone();
    engine.set_look(page.clone(), "greyscale".into()).unwrap();
    let direct = engine.render_page(page.clone(), 200).unwrap();
    for look in ["black_white", "original", "clean_colour", "greyscale"] {
        engine.set_look(page.clone(), look.into()).unwrap();
    }
    assert_eq!(engine.render_page(page.clone(), 200).unwrap(), direct);
    assert_eq!(
        failure_code(engine.set_look(page, "sepia".into())),
        "scan.page.unknown_look"
    );
}

#[test]
fn new_corners_change_the_rendered_page_and_invalid_corners_change_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = document_with(&engine, &dir, 1).pages[0].clone();
    let wide = corners(0.0, 40.0, 119.0, 100.0);
    for bad in [corners(-1.0, 0.0, 100.0, 100.0), corners(0.0, 0.0, 2.0, 2.0)] {
        assert_eq!(
            failure_code(engine.set_corners(page.id.clone(), Some(bad))),
            "scan.page.invalid_corners"
        );
    }
    let stored = engine
        .get_document(engine.list_documents(None).unwrap()[0].id.clone())
        .unwrap();
    assert_eq!(
        stored.pages[0].corners.map(|c| c.top_left_x),
        page.corners.map(|c| c.top_left_x)
    );
    engine.set_corners(page.id.clone(), Some(wide)).unwrap();
    let image = decode(&engine.render_page(page.id.clone(), 4096).unwrap()).unwrap();
    assert!(image.width() > image.height());
    engine.set_corners(page.id.clone(), None).unwrap();
    let image = decode(&engine.render_page(page.id, 4096).unwrap()).unwrap();
    assert_eq!(image.dimensions(), (120, 160));
}

#[test]
fn a_rendered_preview_fits_the_requested_size() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = document_with(&engine, &dir, 1).pages[0].id.clone();
    engine.set_corners(page.clone(), None).unwrap();
    let image = decode(&engine.render_page(page, 80).unwrap()).unwrap();
    assert_eq!(image.dimensions(), (60, 80));
    assert_eq!(
        failure_code(engine.render_page("nope".into(), 80)),
        "scan.page.not_found"
    );
}

#[test]
fn deleting_a_page_closes_the_gap_removes_its_image_and_keeps_the_last_page() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let detail = document_with(&engine, &dir, 3);
    let [a, b, c] = <[String; 3]>::try_from(ids(&detail)).unwrap();
    let id = detail.document.id.clone();
    let left = engine.delete_page(id.clone(), b.clone()).unwrap();
    assert_eq!(
        left.iter().map(|p| (p.id.clone(), p.position)).collect::<Vec<_>>(),
        [(a.clone(), 0), (c.clone(), 1)]
    );
    assert_eq!(stored_files(&dir).len(), 2);
    assert_eq!(failure_code(engine.delete_page(id.clone(), b)), "scan.page.not_found");
    engine.delete_page(id.clone(), a).unwrap();
    assert_eq!(failure_code(engine.delete_page(id.clone(), c)), "scan.page.last_page");
    assert_eq!(engine.list_documents(None).unwrap()[0].page_count, 1);
}
