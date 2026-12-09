use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::types::{ScanCorners, ScanNewPage, ScanPendingCapture};
use brick_scan_imaging::decode;

use crate::documents::{failure_code, import, page_png, stored_files};
use crate::open;

fn shoot(engine: &ScanEngine, dir: &tempfile::TempDir, name: &str, replacing: Option<String>) -> ScanPendingCapture {
    let path = page_png(dir.path(), name, 90).to_string_lossy().into_owned();
    engine.add_capture(path, None, replacing).unwrap()
}

fn ids(captures: &[ScanPendingCapture]) -> Vec<String> {
    captures.iter().map(|c| c.file_id.clone()).collect()
}

fn as_pages(captures: &[ScanPendingCapture]) -> Vec<ScanNewPage> {
    captures
        .iter()
        .map(|c| ScanNewPage {
            file_id: c.file_id.clone(),
            corners: c.detected,
            look: "clean_colour".into(),
            quarter_turns: 0,
        })
        .collect()
}

#[test]
fn captures_survive_closing_the_app_in_order_and_can_be_kept() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let taken: Vec<String> = ["a", "b", "c"]
        .iter()
        .map(|n| shoot(&engine, &dir, n, None).file_id)
        .collect();
    drop(engine);
    let engine = open(&dir, 1).unwrap();
    let pending = engine.pending_captures().unwrap();
    assert_eq!(ids(&pending), taken);
    assert!(pending[0].detected.is_some());
    let document = engine
        .create_document(None, "Lease".into(), as_pages(&pending))
        .unwrap();
    assert_eq!(document.page_count, 3);
    assert!(engine.pending_captures().unwrap().is_empty());
    drop(engine);
    let engine = open(&dir, 1).unwrap();
    assert_eq!(engine.get_document(document.id).unwrap().pages.len(), 3);
}

#[test]
fn a_retake_keeps_its_place_and_drops_the_old_picture() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let first = ids(&["a", "b", "c"].map(|n| shoot(&engine, &dir, n, None)));
    let before = stored_files(&dir).len();
    let retaken = shoot(&engine, &dir, "b2", Some(first[1].clone())).file_id;
    assert_eq!(
        ids(&engine.pending_captures().unwrap()),
        [first[0].clone(), retaken, first[2].clone()]
    );
    assert_eq!(stored_files(&dir).len(), before);
    assert_eq!(
        failure_code(engine.preview_capture(first[1].clone(), 64)),
        "scan.image.not_found"
    );
}

#[test]
fn discarding_a_session_leaves_storage_as_it_was() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let kept = import(&engine, dir.path(), "kept");
    engine.create_document(None, "Kept".into(), vec![kept]).unwrap();
    let before = stored_files(&dir);
    let session = ids(&["a", "b", "c"].map(|n| shoot(&engine, &dir, n, None)));
    engine.discard_captures(session.clone()).unwrap();
    assert_eq!(stored_files(&dir), before);
    assert!(engine.pending_captures().unwrap().is_empty());
    drop(engine);
    let engine = open(&dir, 1).unwrap();
    assert_eq!(stored_files(&dir), before);
    assert!(engine.pending_captures().unwrap().is_empty());
}

#[test]
fn a_discard_naming_an_unknown_capture_changes_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let held = shoot(&engine, &dir, "a", None).file_id;
    let code = failure_code(engine.discard_captures(vec![held.clone(), "nope".into()]));
    assert_eq!(code, "scan.image.not_found");
    assert_eq!(ids(&engine.pending_captures().unwrap()), std::slice::from_ref(&held));
    assert!(engine.preview_capture(held, 64).is_ok());
}

#[test]
fn a_capture_preview_shows_the_whole_picture_until_it_joins_a_document() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let capture = shoot(&engine, &dir, "a", None);
    let preview = decode(&engine.preview_capture(capture.file_id.clone(), 80).unwrap()).unwrap();
    assert_eq!(preview.dimensions(), (60, 80));
    engine
        .create_document(None, "Lease".into(), as_pages(std::slice::from_ref(&capture)))
        .unwrap();
    assert_eq!(
        failure_code(engine.preview_capture(capture.file_id.clone(), 80)),
        "scan.image.not_found"
    );
    assert_eq!(
        failure_code(engine.discard_captures(vec![capture.file_id])),
        "scan.image.not_found"
    );
    assert_eq!(stored_files(&dir).len(), 1);
}

#[test]
fn an_unreadable_capture_stores_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let path = dir.path().join("broken.jpg");
    std::fs::write(&path, b"not an image").unwrap();
    let code = failure_code(engine.add_capture(path.to_string_lossy().into_owned(), None, None));
    assert!(code.starts_with("scan.image."));
    assert!(engine.pending_captures().unwrap().is_empty());
    assert!(stored_files(&dir).is_empty());
}

#[test]
fn a_preview_frame_is_outlined_in_fractions_without_storing_anything() {
    let dir = tempfile::tempdir().unwrap();
    let engine = crate::open(&dir, 3).unwrap();
    let (width, height) = (640_u32, 480_u32);
    let mut luma = vec![30_u8; (width * height) as usize];
    for y in 96..384 {
        for x in 160..480 {
            luma[(y * width + x) as usize] = 230;
        }
    }
    let outline = engine
        .find_outline(luma.clone(), width, height, width)
        .unwrap()
        .outline
        .unwrap();
    assert!((outline.top_left_x - 0.25).abs() < 0.03 && (outline.bottom_right_y - 0.8).abs() < 0.03);
    assert!(
        engine
            .find_outline(luma[..100].to_vec(), width, height, width)
            .unwrap()
            .outline
            .is_none()
    );
    assert!(engine.pending_captures().unwrap().is_empty());
}

fn frame(width: u32, height: u32, pixel: impl Fn(u32, u32) -> u8) -> Vec<u8> {
    (0..height)
        .flat_map(|y| (0..width).map(move |x| (x, y)))
        .map(|(x, y)| pixel(x, y))
        .collect()
}

#[test]
fn a_preview_reports_darkness_glare_and_blur_as_hints_only() {
    let dir = tempfile::tempdir().unwrap();
    let engine = crate::open(&dir, 3).unwrap();
    let (w, h) = (320_u32, 240_u32);
    let read = |luma: Vec<u8>| engine.find_outline(luma, w, h, w).unwrap();
    let dark = read(frame(w, h, |x, y| if (x / 4 + y / 4) % 2 == 0 { 5 } else { 40 }));
    assert!(dark.dark && !dark.glare);
    let sharp = read(frame(w, h, |x, y| if (x / 3 + y / 3) % 2 == 0 { 70 } else { 190 }));
    assert!(!sharp.dark && !sharp.glare && !sharp.blurred);
    let flat = read(frame(w, h, |_, _| 128));
    assert!(flat.blurred && !flat.dark);
    let glared = read(frame(w, h, |x, y| {
        if x > w / 2 && y < h / 2 {
            255
        } else if (x + y) % 2 == 0 {
            60
        } else {
            180
        }
    }));
    assert!(glared.glare);
    assert!(engine.pending_captures().unwrap().is_empty());
}

#[test]
fn reordering_a_session_keeps_the_same_pages_in_the_new_order() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let taken = ids(&["a", "b", "c"].map(|n| shoot(&engine, &dir, n, None)));
    let wanted = vec![taken[2].clone(), taken[0].clone(), taken[1].clone()];
    assert_eq!(ids(&engine.reorder_captures(wanted.clone()).unwrap()), wanted);
    drop(engine);
    let engine = open(&dir, 1).unwrap();
    assert_eq!(ids(&engine.pending_captures().unwrap()), wanted);
    let fourth = shoot(&engine, &dir, "d", None).file_id;
    assert_eq!(ids(&engine.pending_captures().unwrap()).last(), Some(&fourth));
}

#[test]
fn an_order_that_is_not_a_permutation_changes_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let taken = ids(&["a", "b"].map(|n| shoot(&engine, &dir, n, None)));
    for wrong in [
        vec![taken[0].clone()],
        vec![taken[0].clone(), taken[0].clone()],
        vec![taken[1].clone(), "nope".into()],
        vec![taken[1].clone(), taken[0].clone(), taken[0].clone()],
    ] {
        assert_eq!(
            failure_code(engine.reorder_captures(wrong)),
            "scan.page.order_not_permutation"
        );
        assert_eq!(ids(&engine.pending_captures().unwrap()), taken);
    }
}

#[test]
fn captures_added_to_a_document_follow_its_pages_and_leave_the_session() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let first = shoot(&engine, &dir, "a", None);
    let document = engine
        .create_document(None, "Lease".into(), as_pages(std::slice::from_ref(&first)))
        .unwrap();
    let more = ["b", "c"].map(|n| shoot(&engine, &dir, n, None));
    let grown = engine
        .add_captures_to_document(document.id.clone(), as_pages(&more))
        .unwrap();
    assert_eq!(grown.page_count, 3);
    assert!(engine.pending_captures().unwrap().is_empty());
    drop(engine);
    let engine = open(&dir, 1).unwrap();
    let pages = engine.get_document(document.id).unwrap().pages;
    assert_eq!(pages.len(), 3);
    assert_eq!(pages.iter().map(|p| p.position).collect::<Vec<_>>(), vec![0, 1, 2]);
}

#[test]
fn adding_to_a_missing_document_keeps_the_session() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let taken = shoot(&engine, &dir, "a", None);
    let code = failure_code(engine.add_captures_to_document("nope".into(), as_pages(std::slice::from_ref(&taken))));
    assert_eq!(code, "scan.document.not_found");
    assert_eq!(ids(&engine.pending_captures().unwrap()), vec![taken.file_id]);
}

#[test]
fn a_removed_capture_leaves_the_session_and_undo_returns_it_at_its_place() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let taken = ids(&["a", "b", "c"].map(|n| shoot(&engine, &dir, n, None)));
    engine.remove_capture(taken[1].clone()).unwrap();
    assert_eq!(
        ids(&engine.pending_captures().unwrap()),
        [taken[0].clone(), taken[2].clone()]
    );
    engine.restore_capture(taken[1].clone()).unwrap();
    assert_eq!(ids(&engine.pending_captures().unwrap()), taken);
}

#[test]
fn a_finalised_removal_leaves_storage_as_a_discard_would() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let kept = shoot(&engine, &dir, "a", None).file_id;
    let before = stored_files(&dir);
    let removed = shoot(&engine, &dir, "b", None).file_id;
    engine.remove_capture(removed.clone()).unwrap();
    engine.finalise_removed_captures().unwrap();
    assert_eq!(stored_files(&dir), before);
    assert_eq!(ids(&engine.pending_captures().unwrap()), std::slice::from_ref(&kept));
    assert_eq!(failure_code(engine.restore_capture(removed)), "scan.image.not_found");
}

#[test]
fn reopening_the_app_makes_an_undoable_removal_final() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let kept = shoot(&engine, &dir, "a", None).file_id;
    let before = stored_files(&dir);
    let removed = shoot(&engine, &dir, "b", None).file_id;
    engine.remove_capture(removed.clone()).unwrap();
    drop(engine);
    let engine = open(&dir, 1).unwrap();
    assert_eq!(ids(&engine.pending_captures().unwrap()), std::slice::from_ref(&kept));
    assert_eq!(stored_files(&dir), before);
    assert_eq!(failure_code(engine.restore_capture(removed)), "scan.image.not_found");
}

#[test]
fn a_removed_capture_cannot_be_kept_shown_or_retaken() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let removed = shoot(&engine, &dir, "a", None);
    engine.remove_capture(removed.file_id.clone()).unwrap();
    assert_eq!(
        failure_code(engine.create_document(None, "Lease".into(), as_pages(std::slice::from_ref(&removed)))),
        "scan.image.not_found"
    );
    assert_eq!(
        failure_code(engine.preview_capture(removed.file_id.clone(), 64)),
        "scan.image.not_found"
    );
    let path = page_png(dir.path(), "b", 90).to_string_lossy().into_owned();
    assert_eq!(
        failure_code(engine.add_capture(path, None, Some(removed.file_id.clone()))),
        "scan.image.not_found"
    );
    engine.restore_capture(removed.file_id.clone()).unwrap();
    assert_eq!(ids(&engine.pending_captures().unwrap()), [removed.file_id]);
}

#[test]
fn removing_another_capture_makes_the_earlier_removal_final() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let taken = ids(&["a", "b", "c"].map(|n| shoot(&engine, &dir, n, None)));
    engine.remove_capture(taken[0].clone()).unwrap();
    engine.remove_capture(taken[1].clone()).unwrap();
    assert_eq!(
        failure_code(engine.restore_capture(taken[0].clone())),
        "scan.image.not_found"
    );
    engine.restore_capture(taken[1].clone()).unwrap();
    assert_eq!(
        ids(&engine.pending_captures().unwrap()),
        [taken[1].clone(), taken[2].clone()]
    );
}

#[test]
fn removing_an_unknown_or_already_removed_capture_changes_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let taken = ids(&["a", "b"].map(|n| shoot(&engine, &dir, n, None)));
    assert_eq!(
        failure_code(engine.remove_capture("nope".into())),
        "scan.image.not_found"
    );
    assert_eq!(
        failure_code(engine.restore_capture(taken[0].clone())),
        "scan.image.not_found"
    );
    engine.remove_capture(taken[0].clone()).unwrap();
    assert_eq!(
        failure_code(engine.remove_capture(taken[0].clone())),
        "scan.image.not_found"
    );
    engine.restore_capture(taken[0].clone()).unwrap();
    assert_eq!(ids(&engine.pending_captures().unwrap()), taken);
}

#[test]
fn reordering_a_session_leaves_out_an_undoable_removal() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let taken = ids(&["a", "b", "c"].map(|n| shoot(&engine, &dir, n, None)));
    engine.remove_capture(taken[0].clone()).unwrap();
    let wanted = vec![taken[2].clone(), taken[1].clone()];
    assert_eq!(ids(&engine.reorder_captures(wanted.clone()).unwrap()), wanted);
    let fourth = shoot(&engine, &dir, "d", None).file_id;
    assert_eq!(
        ids(&engine.pending_captures().unwrap()),
        [taken[2].clone(), taken[1].clone(), fourth]
    );
}

fn flat(corners: Option<ScanCorners>) -> Option<[f64; 8]> {
    corners.map(|c| {
        [
            c.top_left_x,
            c.top_left_y,
            c.top_right_x,
            c.top_right_y,
            c.bottom_right_x,
            c.bottom_right_y,
            c.bottom_left_x,
            c.bottom_left_y,
        ]
    })
}

fn inset(capture: &ScanPendingCapture, by: f64) -> ScanCorners {
    let (w, h) = (f64::from(capture.width), f64::from(capture.height));
    ScanCorners {
        top_left_x: w * by,
        top_left_y: h * by,
        top_right_x: w * (1.0 - by),
        top_right_y: h * by,
        bottom_right_x: w * (1.0 - by),
        bottom_right_y: h * (1.0 - by),
        bottom_left_x: w * by,
        bottom_left_y: h * (1.0 - by),
    }
}

#[test]
fn corners_set_on_a_capture_survive_a_restart_and_reach_the_document() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let other = shoot(&engine, &dir, "a", None);
    let capture = shoot(&engine, &dir, "b", None);
    let chosen = inset(&capture, 0.3);
    let updated = engine
        .set_capture_corners(capture.file_id.clone(), Some(chosen))
        .unwrap();
    assert_eq!(flat(updated.detected), flat(Some(chosen)));
    drop(engine);
    let engine = open(&dir, 1).unwrap();
    let pending = engine.pending_captures().unwrap();
    assert_eq!(ids(&pending), [other.file_id.clone(), capture.file_id.clone()]);
    assert_eq!(flat(pending[0].detected), flat(other.detected));
    assert_eq!(flat(pending[1].detected), flat(Some(chosen)));
    let document = engine
        .create_document(None, "Lease".into(), as_pages(&pending))
        .unwrap();
    let pages = engine.get_document(document.id).unwrap().pages;
    assert_eq!(flat(pages[1].corners), flat(Some(chosen)));
}

#[test]
fn clearing_a_captures_corners_means_the_whole_photo() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let capture = shoot(&engine, &dir, "a", None);
    assert!(capture.detected.is_some());
    let cleared = engine.set_capture_corners(capture.file_id.clone(), None).unwrap();
    assert_eq!(flat(cleared.detected), flat(None));
    assert_eq!(flat(engine.pending_captures().unwrap()[0].detected), flat(None));
}

#[test]
fn corners_outside_the_photo_or_for_an_unknown_capture_change_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let capture = shoot(&engine, &dir, "a", None);
    let mut outside = inset(&capture, 0.2);
    outside.bottom_right_x = f64::from(capture.width) * 2.0;
    assert_eq!(
        failure_code(engine.set_capture_corners(capture.file_id.clone(), Some(outside))),
        "scan.page.invalid_corners"
    );
    assert_eq!(
        failure_code(engine.set_capture_corners("nope".into(), Some(inset(&capture, 0.2)))),
        "scan.image.not_found"
    );
    assert_eq!(
        flat(engine.pending_captures().unwrap()[0].detected),
        flat(capture.detected)
    );
}

#[test]
fn edges_can_be_found_again_after_corners_were_changed_without_storing_them() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let capture = shoot(&engine, &dir, "a", None);
    let chosen = inset(&capture, 0.3);
    engine
        .set_capture_corners(capture.file_id.clone(), Some(chosen))
        .unwrap();
    let found = engine.detect_capture_edges(capture.file_id.clone()).unwrap();
    assert_eq!(flat(found), flat(capture.detected));
    assert_eq!(flat(engine.pending_captures().unwrap()[0].detected), flat(Some(chosen)));
    assert_eq!(
        failure_code(engine.detect_capture_edges("nope".into())),
        "scan.image.not_found"
    );
}
