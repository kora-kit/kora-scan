use std::path::Path;

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::types::ScanPinState;

use crate::documents::{failure_code, import};
use crate::open;

fn scan(engine: &ScanEngine, dir: &Path, title: &str) -> String {
    engine
        .create_document(None, title.into(), vec![import(engine, dir, title)])
        .unwrap()
        .id
}

fn pinned(engine: &ScanEngine, id: &str) -> Option<i64> {
    engine.get_document(id.into()).unwrap().document.pinned_at
}

#[test]
fn pinning_survives_reopening_and_returns_the_previous_state() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let a = scan(&engine, dir.path(), "a");
    let b = scan(&engine, dir.path(), "b");
    let before = engine.get_document(a.clone()).unwrap().document.changed_at;
    let previous = engine.pin_documents(vec![a.clone(), b.clone()], true).unwrap();
    assert!(previous.iter().all(|state| state.pinned_at.is_none()));
    drop(engine);
    let engine = open(&dir, 1).unwrap();
    assert!(pinned(&engine, &a).is_some() && pinned(&engine, &b).is_some());
    assert_eq!(engine.get_document(a).unwrap().document.changed_at, before);
}

#[test]
fn pinning_again_keeps_the_original_pin_time() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let a = scan(&engine, dir.path(), "a");
    engine
        .restore_pins(vec![ScanPinState {
            id: a.clone(),
            pinned_at: Some(1_000),
        }])
        .unwrap();
    let previous = engine.pin_documents(vec![a.clone()], true).unwrap();
    assert_eq!(previous[0].pinned_at, Some(1_000));
    assert_eq!(pinned(&engine, &a), Some(1_000));
}

#[test]
fn undoing_an_unpin_puts_back_the_exact_pin_time() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let a = scan(&engine, dir.path(), "a");
    let b = scan(&engine, dir.path(), "b");
    engine.pin_documents(vec![a.clone()], true).unwrap();
    let time = pinned(&engine, &a);
    let previous = engine.pin_documents(vec![a.clone(), b.clone()], false).unwrap();
    assert_eq!(pinned(&engine, &a), None);
    engine.restore_pins(previous).unwrap();
    assert_eq!(pinned(&engine, &a), time);
    assert_eq!(pinned(&engine, &b), None);
}

#[test]
fn a_missing_document_pins_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let a = scan(&engine, dir.path(), "a");
    let deleted = scan(&engine, dir.path(), "gone");
    engine.delete_documents(vec![deleted.clone()]).unwrap();
    assert_eq!(
        failure_code(engine.pin_documents(vec![a.clone(), deleted], true)),
        "scan.document.not_found"
    );
    assert_eq!(pinned(&engine, &a), None);
}
