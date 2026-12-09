#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)]

mod archive;
mod capture;
mod cards;
mod carry;
mod codes;
mod combine;
mod compress;
mod contacts;
mod document_info;
mod documents;
mod export;
mod finder;
mod finishing;
mod flatten;
mod folders;
mod kept_views;
mod library;
mod long_image;
mod look_previews;
mod markup;
mod pages;
mod pdf_import;
mod pins;
mod print;
mod protect;
mod redact;
mod retouch;
mod search;
mod signature_photos;
mod signatures;
mod stamps;
mod text;
mod text_export;
mod text_import;
mod titles;
mod trash;
mod upgrade;
mod watermark;

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::{MAX_FOLDER_NAME_CHARS, SCAN_SCHEMA};

pub fn open(dir: &tempfile::TempDir, key: u8) -> Result<ScanEngine, String> {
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
    for name in ["   ".to_owned(), "x".repeat(MAX_FOLDER_NAME_CHARS + 1)] {
        assert_eq!(engine.create_folder(name).unwrap_err().code, "command.invalid_input");
    }
    assert_eq!(
        engine.create_folder("taxes".into()).unwrap_err().code,
        "scan.folder.name_taken"
    );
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
    for name in ["scan.folder.create", "scan.folder.rename", "scan.folder.delete"] {
        assert!(names.iter().any(|n| n == name));
    }
    assert!(names.iter().any(|n| n == "core.settings.get"));
}

fn names(engine: &ScanEngine) -> Vec<String> {
    engine.list_folders().unwrap().into_iter().map(|f| f.name).collect()
}

#[test]
fn a_renamed_folder_keeps_its_id_and_persists_under_the_trimmed_name() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let folder = engine.create_folder("Receipts".into()).unwrap();
    let renamed = engine.rename_folder(folder.id.clone(), "  Bills ".into()).unwrap();
    assert_eq!(renamed.id, folder.id);
    drop(engine);
    let reopened = open(&dir, 1).unwrap();
    let listed = reopened.list_folders().unwrap();
    assert_eq!(listed.len(), 1);
    assert_eq!(
        (listed[0].id.as_str(), listed[0].name.as_str()),
        (folder.id.as_str(), "Bills")
    );
}

#[test]
fn a_folder_can_be_renamed_to_a_different_case_of_its_own_name() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let folder = engine.create_folder("taxes".into()).unwrap();
    engine.rename_folder(folder.id, "Taxes".into()).unwrap();
    assert_eq!(names(&engine), ["Taxes"]);
}

#[test]
fn renaming_to_a_blank_too_long_or_taken_name_is_rejected_and_changes_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    engine.create_folder("Taxes".into()).unwrap();
    let folder = engine.create_folder("Receipts".into()).unwrap();
    for name in [" ".to_owned(), "x".repeat(MAX_FOLDER_NAME_CHARS + 1)] {
        let failure = engine.rename_folder(folder.id.clone(), name).unwrap_err();
        assert_eq!(failure.code, "command.invalid_input");
    }
    let failure = engine.rename_folder(folder.id.clone(), "TAXES".into()).unwrap_err();
    assert_eq!(failure.code, "scan.folder.name_taken");
    assert_eq!(names(&engine), ["Receipts", "Taxes"]);
}

#[test]
fn renaming_a_folder_that_does_not_exist_fails_as_not_found_and_changes_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let folder = engine.create_folder("Receipts".into()).unwrap();
    engine.delete_folder(folder.id.clone(), false).unwrap();
    engine.create_folder("Taxes".into()).unwrap();
    let failure = engine.rename_folder(folder.id, "Bills".into()).unwrap_err();
    assert_eq!(failure.code, "scan.folder.not_found");
    assert_eq!(names(&engine), ["Taxes"]);
}

#[test]
fn a_deleted_folder_is_gone_after_reopening_and_its_name_is_free_again() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let kept = engine.create_folder("Taxes".into()).unwrap();
    let folder = engine.create_folder("Receipts".into()).unwrap();
    engine.delete_folder(folder.id, true).unwrap();
    drop(engine);
    let reopened = open(&dir, 1).unwrap();
    let listed = reopened.list_folders().unwrap();
    assert_eq!(
        listed.iter().map(|f| f.id.as_str()).collect::<Vec<_>>(),
        [kept.id.as_str()]
    );
    reopened.create_folder("receipts".into()).unwrap();
}

#[test]
fn deleting_a_folder_that_does_not_exist_fails_as_not_found_and_changes_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let folder = engine.create_folder("Receipts".into()).unwrap();
    engine.create_folder("Taxes".into()).unwrap();
    engine.delete_folder(folder.id.clone(), false).unwrap();
    let failure = engine.delete_folder(folder.id, false).unwrap_err();
    assert_eq!(failure.code, "scan.folder.not_found");
    assert_eq!(names(&engine), ["Taxes"]);
}
