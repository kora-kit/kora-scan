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
    for look in [
        "black_white",
        "original",
        "whiteboard",
        "shadow_free",
        "clean_colour",
        "greyscale",
    ] {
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

#[test]
fn the_original_preview_ignores_corners_look_and_rotation() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = document_with(&engine, &dir, 1).pages[0].id.clone();
    let before = engine.render_original(page.clone(), 4096).unwrap();
    engine
        .set_corners(page.clone(), Some(corners(0.0, 40.0, 119.0, 100.0)))
        .unwrap();
    engine.set_look(page.clone(), "black_white".into()).unwrap();
    engine.rotate_page(page.clone(), 1).unwrap();
    let after = engine.render_original(page, 4096).unwrap();
    assert_eq!(after, before);
    assert_eq!(decode(&after).unwrap().dimensions(), (120, 160));
}

#[test]
fn detecting_again_finds_the_page_after_its_corners_were_changed() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = document_with(&engine, &dir, 1).pages[0].id.clone();
    engine.set_corners(page.clone(), None).unwrap();
    let found = engine.detect_edges(page).unwrap().unwrap();
    let truth = [(20.0, 20.0), (100.0, 20.0), (100.0, 140.0), (20.0, 140.0)];
    let got = [
        (found.top_left_x, found.top_left_y),
        (found.top_right_x, found.top_right_y),
        (found.bottom_right_x, found.bottom_right_y),
        (found.bottom_left_x, found.bottom_left_y),
    ];
    let tolerance = 0.02 * (120.0_f64.hypot(160.0));
    for ((gx, gy), (tx, ty)) in got.into_iter().zip(truth) {
        assert!((gx - tx).hypot(gy - ty) <= tolerance, "{gx},{gy} vs {tx},{ty}");
    }
}

#[test]
fn corner_problems_are_named_without_touching_storage() {
    let problem = |c| ScanEngine::corner_problem(120, 160, c);
    assert_eq!(problem(corners(0.0, 0.0, 119.0, 159.0)), None);
    assert_eq!(
        problem(corners(-3.0, 0.0, 119.0, 159.0)).as_deref(),
        Some("outside_image")
    );
    assert_eq!(problem(corners(0.0, 0.0, 3.0, 3.0)).as_deref(), Some("too_small"));
    let twisted = ScanCorners {
        top_right_x: 0.0,
        top_left_x: 119.0,
        ..corners(0.0, 0.0, 119.0, 159.0)
    };
    assert_eq!(problem(twisted).as_deref(), Some("not_convex"));
}

#[test]
fn a_size_preset_reshapes_the_page_and_can_be_taken_back() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let detail = document_with(&engine, &dir, 1);
    let page = detail.pages[0].id.clone();
    let shape = |engine: &ScanEngine| {
        let image = decode(&engine.render_page(page.clone(), 4096).unwrap()).unwrap();
        f64::from(image.width().max(image.height())) / f64::from(image.width().min(image.height()))
    };
    let automatic = shape(&engine);
    for (size, long_over_short) in [("a4", 297.0 / 210.0), ("letter", 279.4 / 215.9), ("id_3", 125.0 / 88.0)] {
        let changed = engine.set_page_size(page.clone(), Some(size.into())).unwrap();
        assert_eq!(changed.page_size.as_deref(), Some(size));
        assert!((shape(&engine) - long_over_short).abs() < 0.02, "{size}");
    }
    engine.set_page_size(page.clone(), None).unwrap();
    assert!((shape(&engine) - automatic).abs() < 1e-9);
    assert_eq!(
        failure_code(engine.set_page_size(page, Some("tabloid".into()))),
        "scan.page.unknown_size"
    );
}

fn two_tone(engine: &ScanEngine, dir: &tempfile::TempDir, across: bool) -> ScanDocumentDetail {
    let image = image::RgbImage::from_fn(200, 160, |x, y| {
        let first = if across { x < 100 } else { y < 80 };
        image::Rgb(if first { [200, 30, 30] } else { [30, 30, 200] })
    });
    let path = dir.path().join(format!("tone-{across}.png"));
    image.save(&path).unwrap();
    let imported = engine.import_image(path.to_string_lossy().into_owned()).unwrap();
    let page = brick_scan_domain::api::types::ScanNewPage {
        file_id: imported.file_id,
        corners: None,
        look: "original".into(),
        quarter_turns: 0,
    };
    let document = engine.create_document(None, "Book".into(), vec![page]).unwrap();
    engine.get_document(document.id).unwrap()
}

fn tone(engine: &ScanEngine, page: &str) -> &'static str {
    let image = decode(&engine.render_page(page.into(), 400).unwrap()).unwrap();
    let (mut red, mut blue) = (0_u64, 0_u64);
    for p in image.pixels() {
        if p.0[0] > p.0[2] {
            red += 1;
        } else {
            blue += 1;
        }
    }
    if red > 9 * blue {
        "red"
    } else if blue > 9 * red {
        "blue"
    } else {
        "mixed"
    }
}

#[test]
fn splitting_facing_pages_puts_both_halves_in_place_in_reading_order() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let book = two_tone(&engine, &dir, true);
    let id = book.document.id.clone();
    let halves = engine.split_facing_pages(book.pages[0].id.clone(), 0.5, false).unwrap();
    assert_eq!(halves.len(), 2);
    assert_eq!(
        halves.iter().map(|p| tone(&engine, &p.id)).collect::<Vec<_>>(),
        ["red", "blue"]
    );
    assert_eq!(engine.list_documents(None).unwrap()[0].page_count, 2);
    let right_first = engine.split_facing_pages(halves[0].id.clone(), 0.5, true).unwrap();
    assert_eq!(right_first.len(), 3);
    assert_eq!(right_first[2].id, halves[1].id);
    assert_eq!(engine.get_document(id).unwrap().pages.len(), 3);
}

#[test]
fn a_turned_page_splits_along_its_shown_width() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let book = two_tone(&engine, &dir, false);
    let page = book.pages[0].id.clone();
    engine.rotate_page(page.clone(), 1).unwrap();
    let halves = engine.split_facing_pages(page, 0.5, false).unwrap();
    assert_eq!(
        halves.iter().map(|p| tone(&engine, &p.id)).collect::<Vec<_>>(),
        ["blue", "red"]
    );
    assert!(halves.iter().all(|p| p.quarter_turns == 1));
}

#[test]
fn deleting_one_half_keeps_the_other_halfs_capture() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let book = two_tone(&engine, &dir, true);
    let id = book.document.id.clone();
    let halves = engine.split_facing_pages(book.pages[0].id.clone(), 0.5, false).unwrap();
    engine.delete_page(id, halves[0].id.clone()).unwrap();
    drop(engine);
    let engine = open(&dir, 1).unwrap();
    assert_eq!(tone(&engine, &halves[1].id), "blue");
}

#[test]
fn splitting_refuses_a_line_at_the_edge() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let book = two_tone(&engine, &dir, true);
    for at in [0.0, 0.99, f64::NAN] {
        assert_eq!(
            failure_code(engine.split_facing_pages(book.pages[0].id.clone(), at, false)),
            "scan.page.invalid_corners"
        );
    }
    assert_eq!(engine.get_document(book.document.id.clone()).unwrap().pages.len(), 1);
}

#[test]
fn rotating_several_pages_turns_only_those_and_the_inverse_turn_restores_them() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let detail = document_with(&engine, &dir, 3);
    let [a, b, c] = <[String; 3]>::try_from(ids(&detail)).unwrap();
    let id = detail.document.id.clone();
    let turns = |engine: &ScanEngine| -> Vec<u8> {
        engine
            .get_document(id.clone())
            .unwrap()
            .pages
            .iter()
            .map(|p| p.quarter_turns)
            .collect()
    };
    engine.rotate_pages(id.clone(), vec![a.clone(), c.clone()], 1).unwrap();
    assert_eq!(turns(&engine), [1, 0, 1]);
    engine.rotate_pages(id.clone(), vec![a, c], 3).unwrap();
    drop(engine);
    let engine = open(&dir, 1).unwrap();
    assert_eq!(turns(&engine), [0, 0, 0]);
    assert_eq!(ids(&engine.get_document(id.clone()).unwrap())[1], b);
}

#[test]
fn rotating_pages_with_one_foreign_page_changes_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let first = document_with(&engine, &dir, 2);
    let other = document_with(&engine, &dir, 1);
    let mut pages = ids(&first);
    pages.push(other.pages[0].id.clone());
    assert_eq!(
        failure_code(engine.rotate_pages(first.document.id.clone(), pages, 1)),
        "scan.page.not_found"
    );
    let after = engine.get_document(first.document.id).unwrap();
    assert!(after.pages.iter().all(|p| p.quarter_turns == 0));
}
