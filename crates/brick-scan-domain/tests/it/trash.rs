use std::path::Path;

use brick_scan_domain::api::engine::ScanEngine;

use crate::documents::import;
use crate::open;

const DAY: i64 = 24 * 60 * 60;

fn now() -> i64 {
    std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .unwrap()
        .as_secs()
        .try_into()
        .unwrap()
}

fn scan(engine: &ScanEngine, dir: &Path, folder: Option<String>, title: &str) -> String {
    engine
        .create_document(folder, title.into(), vec![import(engine, dir, title)])
        .unwrap()
        .id
}

#[test]
fn a_restored_document_returns_to_its_folder_with_its_pages() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let folder = engine.create_folder("Taxes".into()).unwrap().id;
    let id = scan(&engine, dir.path(), Some(folder.clone()), "Return");
    engine.delete_document(id.clone()).unwrap();
    assert!(engine.list_documents(Some(folder.clone())).unwrap().is_empty());
    let restored = engine.restore_deleted(id.clone()).unwrap();
    assert!(!restored.folder_missing);
    assert_eq!(restored.document.folder_id, Some(folder.clone()));
    let listed: Vec<String> = engine
        .list_documents(Some(folder))
        .unwrap()
        .into_iter()
        .map(|d| d.id)
        .collect();
    assert_eq!(listed, std::slice::from_ref(&id));
    assert_eq!(engine.get_document(id).unwrap().pages.len(), 1);
    assert!(engine.list_deleted().unwrap().is_empty());
}

#[test]
fn a_document_whose_folder_is_gone_is_restored_to_no_folder_and_says_so() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let folder = engine.create_folder("Taxes".into()).unwrap().id;
    let id = scan(&engine, dir.path(), Some(folder.clone()), "Return");
    engine.delete_folder(folder, true).unwrap();
    let restored = engine.restore_deleted(id.clone()).unwrap();
    assert!(restored.folder_missing);
    assert_eq!(restored.document.folder_id, None);
    let root: Vec<String> = engine.list_documents(None).unwrap().into_iter().map(|d| d.id).collect();
    assert_eq!(root, [id]);
}

#[test]
fn recently_deleted_lists_newest_first_with_days_left() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let first = scan(&engine, dir.path(), None, "First");
    let second = scan(&engine, dir.path(), None, "Second");
    engine.delete_document(first.clone()).unwrap();
    std::thread::sleep(std::time::Duration::from_millis(1100));
    engine.delete_document(second.clone()).unwrap();
    let listed = engine.list_deleted_at(now() + 10 * DAY).unwrap();
    let ids: Vec<&str> = listed.iter().map(|d| d.document.id.as_str()).collect();
    assert_eq!(ids, [second.as_str(), first.as_str()]);
    assert!(listed.iter().all(|d| d.days_left == 20));
}

#[test]
fn removal_waits_until_thirty_days_have_passed() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let id = scan(&engine, dir.path(), None, "Old");
    engine.delete_document(id.clone()).unwrap();
    let deleted_at = engine.list_deleted().unwrap()[0].deleted_at;
    let almost = engine.list_deleted_at(deleted_at + 30 * DAY - 1).unwrap();
    assert_eq!(almost.len(), 1);
    assert_eq!(almost[0].days_left, 1);
    assert!(engine.list_deleted_at(deleted_at + 30 * DAY).unwrap().is_empty());
    assert_eq!(engine.restore_deleted(id).unwrap_err().code, "scan.document.not_found");
}

#[test]
fn emptying_removes_only_deleted_documents_and_their_files() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let kept = scan(&engine, dir.path(), None, "Kept");
    for name in ["a", "b"] {
        let id = scan(&engine, dir.path(), None, name);
        engine.delete_document(id).unwrap();
    }
    let before = crate::documents::stored_files(&dir).len();
    assert_eq!(engine.purge_deleted(None).unwrap(), 2);
    assert_eq!(crate::documents::stored_files(&dir).len(), before - 2);
    assert!(engine.list_deleted().unwrap().is_empty());
    assert_eq!(engine.get_document(kept.clone()).unwrap().pages.len(), 1);
    assert_eq!(
        engine.purge_deleted(Some(kept)).unwrap_err().code,
        "scan.document.not_found"
    );
}

#[test]
fn deleted_documents_stay_out_of_merges_and_the_archive() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let kept = scan(&engine, dir.path(), None, "Kept");
    let gone = scan(&engine, dir.path(), None, "Gone");
    engine.delete_document(gone.clone()).unwrap();
    let merged = engine.merge_documents(engine.new_ticket(), vec![kept, gone], None, "Both".into());
    assert_eq!(merged.unwrap_err().code, "scan.document.not_found");
    let out = dir.path().join("all.brickscan.zip");
    let summary = engine
        .export_archive(engine.new_ticket(), None, true, out.to_string_lossy().into_owned())
        .unwrap();
    assert_eq!(summary.documents, 1);
}
