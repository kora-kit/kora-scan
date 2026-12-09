use brick_scan_imaging::decode;

use crate::documents::{failure_code, import, stored_files};
use crate::open;

#[test]
fn discarding_a_session_leaves_storage_as_it_was() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let kept = import(&engine, dir.path(), "kept");
    engine.create_document(None, "Kept".into(), vec![kept]).unwrap();
    let before = stored_files(&dir);
    let session: Vec<String> = ["a", "b", "c"]
        .iter()
        .map(|n| import(&engine, dir.path(), n).file_id)
        .collect();
    engine.discard_captures(session.clone()).unwrap();
    assert_eq!(stored_files(&dir), before);
    assert_eq!(
        failure_code(engine.preview_capture(session[0].clone(), 64)),
        "scan.image.not_found"
    );
}

#[test]
fn a_discard_naming_an_unknown_capture_changes_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let held = import(&engine, dir.path(), "a").file_id;
    let code = failure_code(engine.discard_captures(vec![held.clone(), "nope".into()]));
    assert_eq!(code, "scan.image.not_found");
    assert_eq!(stored_files(&dir).len(), 1);
    assert!(engine.preview_capture(held, 64).is_ok());
}

#[test]
fn a_capture_preview_shows_the_whole_picture_until_it_joins_a_document() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = import(&engine, dir.path(), "a");
    let preview = decode(&engine.preview_capture(page.file_id.clone(), 80).unwrap()).unwrap();
    assert_eq!(preview.dimensions(), (60, 80));
    let id = page.file_id.clone();
    engine.create_document(None, "Lease".into(), vec![page]).unwrap();
    assert_eq!(
        failure_code(engine.preview_capture(id.clone(), 80)),
        "scan.image.not_found"
    );
    assert_eq!(failure_code(engine.discard_captures(vec![id])), "scan.image.not_found");
    assert_eq!(stored_files(&dir).len(), 1);
}
