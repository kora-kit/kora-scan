#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)]

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::{MAX_FOLDER_NAME_CHARS, SCAN_SCHEMA};

fn open(dir: &tempfile::TempDir, key: u8) -> Result<ScanEngine, String> {
    let path = dir.path().join("scan.db").to_string_lossy().into_owned();
    ScanEngine::open(path, vec![key; 32]).map_err(|failure| failure.code)
}

#[test]
fn scan_schema_matches_its_human_lock() {
    SCAN_SCHEMA.verify().unwrap();
}

#[test]
fn folders_persist_across_reopening_and_list_in_name_order() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    engine.create_folder("Receipts".into()).unwrap();
    engine.create_folder("  contracts ".into()).unwrap();
    drop(engine);
    let names: Vec<String> = open(&dir, 1)
        .unwrap()
        .list_folders()
        .unwrap()
        .into_iter()
        .map(|f| f.name)
        .collect();
    assert_eq!(names, ["contracts", "Receipts"]);
}

#[test]
fn blank_too_long_and_duplicate_names_are_rejected_and_nothing_is_stored() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    engine.create_folder("Taxes".into()).unwrap();
    for name in [
        "   ".to_owned(),
        "x".repeat(MAX_FOLDER_NAME_CHARS + 1),
        "taxes".to_owned(),
    ] {
        assert_eq!(engine.create_folder(name).unwrap_err().code, "command.invalid_input");
    }
    assert_eq!(engine.list_folders().unwrap().len(), 1);
}

#[test]
fn each_folder_gets_its_own_id() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let a = engine.create_folder("A".into()).unwrap();
    let b = engine.create_folder("B".into()).unwrap();
    assert_ne!(a.id, b.id);
}

#[test]
fn a_wrong_or_malformed_key_fails_with_a_stable_code() {
    let dir = tempfile::tempdir().unwrap();
    open(&dir, 1).unwrap().create_folder("A".into()).unwrap();
    assert_eq!(open(&dir, 2).err().as_deref(), Some("storage.wrong_key"));
    let path = dir.path().join("scan.db").to_string_lossy().into_owned();
    assert_eq!(
        ScanEngine::open(path, vec![1; 5]).err().map(|f| f.code).as_deref(),
        Some("storage.invalid_key")
    );
}

#[test]
fn the_engine_lists_scan_and_core_commands() {
    let dir = tempfile::tempdir().unwrap();
    let names = open(&dir, 1).unwrap().command_names();
    assert!(names.iter().any(|n| n == "scan.folder.create"));
    assert!(names.iter().any(|n| n == "core.settings.get"));
}
