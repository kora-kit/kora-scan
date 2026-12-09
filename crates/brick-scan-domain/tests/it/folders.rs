use std::path::Path;

use brick_scan_domain::MAX_FOLDER_DEPTH;
use brick_scan_domain::api::engine::ScanEngine;

use crate::documents::import;
use crate::open;

fn scan(engine: &ScanEngine, dir: &Path, folder: Option<String>, title: &str) -> String {
    engine
        .create_document(folder, title.into(), vec![import(engine, dir, title)])
        .unwrap()
        .id
}

fn chain(engine: &ScanEngine, levels: u32) -> Vec<String> {
    let mut ids: Vec<String> = Vec::new();
    for level in 0..levels {
        let parent = ids.last().cloned();
        ids.push(engine.create_folder_in(format!("Level {level}"), parent).unwrap().id);
    }
    ids
}

fn count_of(engine: &ScanEngine, id: &str) -> u32 {
    engine
        .list_folders()
        .unwrap()
        .into_iter()
        .find(|f| f.id == id)
        .unwrap()
        .document_count
}

#[test]
fn the_same_name_may_be_used_once_in_each_parent_ignoring_case() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let home = engine.create_folder("Home".into()).unwrap().id;
    let work = engine.create_folder("Work".into()).unwrap().id;
    engine.create_folder_in("Bills".into(), Some(home.clone())).unwrap();
    engine.create_folder_in("bills".into(), Some(work)).unwrap();
    engine.create_folder("BILLS".into()).unwrap();
    let failure = engine.create_folder_in("BiLLs".into(), Some(home)).unwrap_err();
    assert_eq!(failure.code, "scan.folder.name_taken");
    assert_eq!(engine.list_folders().unwrap().len(), 5);
}

#[test]
fn each_level_lists_only_its_own_folders() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let home = engine.create_folder("Home".into()).unwrap().id;
    let inner = engine.create_folder_in("Bills".into(), Some(home.clone())).unwrap();
    engine.create_folder("Work".into()).unwrap();
    let top: Vec<String> = engine
        .list_subfolders(None)
        .unwrap()
        .into_iter()
        .map(|f| f.name)
        .collect();
    assert_eq!(top, ["Home", "Work"]);
    let inside = engine.list_subfolders(Some(home.clone())).unwrap();
    assert_eq!(inside.len(), 1);
    assert_eq!(inside[0].id, inner.id);
    assert_eq!(inside[0].parent_id.as_deref(), Some(home.as_str()));
    assert_eq!(
        engine.list_subfolders(Some("missing".into())).unwrap_err().code,
        "scan.folder.not_found"
    );
}

#[test]
fn creating_past_the_depth_limit_is_refused_and_stores_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let ids = chain(&engine, MAX_FOLDER_DEPTH);
    let failure = engine
        .create_folder_in("Too deep".into(), ids.last().cloned())
        .unwrap_err();
    assert_eq!(failure.code, "scan.folder.too_deep");
    assert_eq!(engine.list_folders().unwrap().len(), ids.len());
}

#[test]
fn a_folder_counts_the_live_documents_in_it_and_in_every_folder_inside_it() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let ids = chain(&engine, 3);
    scan(&engine, dir.path(), Some(ids[0].clone()), "A");
    scan(&engine, dir.path(), Some(ids[2].clone()), "B");
    let gone = scan(&engine, dir.path(), Some(ids[2].clone()), "C");
    engine.delete_document(gone).unwrap();
    assert_eq!(count_of(&engine, &ids[0]), 2);
    assert_eq!(count_of(&engine, &ids[1]), 1);
    assert_eq!(count_of(&engine, &ids[2]), 1);
}

#[test]
fn moving_a_folder_reports_its_previous_parent_so_it_can_be_undone() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let home = engine.create_folder("Home".into()).unwrap().id;
    let work = engine.create_folder("Work".into()).unwrap().id;
    let bills = engine.create_folder_in("Bills".into(), Some(home.clone())).unwrap().id;
    let moved = engine.move_folder(bills.clone(), Some(work.clone())).unwrap();
    assert_eq!(moved.previous_parent_id.as_deref(), Some(home.as_str()));
    assert_eq!(engine.list_subfolders(Some(work.clone())).unwrap().len(), 1);
    engine.move_folder(bills.clone(), moved.previous_parent_id).unwrap();
    assert!(engine.list_subfolders(Some(work)).unwrap().is_empty());
    assert_eq!(engine.list_subfolders(Some(home)).unwrap()[0].id, bills);
}

#[test]
fn a_folder_cannot_move_into_itself_or_anything_inside_it() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let ids = chain(&engine, 3);
    for target in [&ids[0], &ids[2]] {
        let failure = engine.move_folder(ids[0].clone(), Some(target.clone())).unwrap_err();
        assert_eq!(failure.code, "scan.folder.into_itself");
    }
    assert_eq!(engine.list_subfolders(None).unwrap().len(), 1);
}

#[test]
fn a_move_that_would_go_past_the_depth_limit_or_clash_by_name_changes_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let deep = chain(&engine, MAX_FOLDER_DEPTH - 1);
    let other = engine.create_folder("Other".into()).unwrap().id;
    let child = engine.create_folder_in("Child".into(), Some(other.clone())).unwrap().id;
    let failure = engine.move_folder(other.clone(), deep.last().cloned()).unwrap_err();
    assert_eq!(failure.code, "scan.folder.too_deep");
    engine.create_folder("Child".into()).unwrap();
    let failure = engine.move_folder(child.clone(), None).unwrap_err();
    assert_eq!(failure.code, "scan.folder.name_taken");
    let listed = engine.list_folders().unwrap();
    assert_eq!(
        listed.iter().find(|f| f.id == child).unwrap().parent_id.as_deref(),
        Some(other.as_str())
    );
    assert!(listed.iter().find(|f| f.id == other).unwrap().parent_id.is_none());
}

#[test]
fn deleting_a_folder_and_moving_its_contents_up_puts_everything_in_its_parent() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let ids = chain(&engine, 3);
    let doc = scan(&engine, dir.path(), Some(ids[1].clone()), "A");
    engine.delete_folder(ids[1].clone(), false).unwrap();
    let inside: Vec<String> = engine
        .list_subfolders(Some(ids[0].clone()))
        .unwrap()
        .into_iter()
        .map(|f| f.id)
        .collect();
    assert_eq!(inside, [ids[2].clone()]);
    let docs: Vec<String> = engine
        .list_documents(Some(ids[0].clone()))
        .unwrap()
        .into_iter()
        .map(|d| d.id)
        .collect();
    assert_eq!(docs, [doc]);
}

#[test]
fn a_subfolder_named_like_the_deleted_folder_can_still_move_up() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let outer = engine.create_folder("Taxes".into()).unwrap().id;
    let inner = engine.create_folder_in("Taxes".into(), Some(outer.clone())).unwrap().id;
    engine.delete_folder(outer, false).unwrap();
    let top = engine.list_subfolders(None).unwrap();
    assert_eq!(top.len(), 1);
    assert_eq!(top[0].id, inner);
    assert_eq!(top[0].name, "Taxes");
}

#[test]
fn deleting_a_folder_with_contents_sends_every_document_inside_to_recently_deleted() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let kept = engine.create_folder("Kept".into()).unwrap().id;
    let ids = chain(&engine, 3);
    scan(&engine, dir.path(), Some(ids[0].clone()), "A");
    let deep = scan(&engine, dir.path(), Some(ids[2].clone()), "B");
    let other = scan(&engine, dir.path(), Some(kept.clone()), "C");
    engine.delete_folder(ids[0].clone(), true).unwrap();
    let folders: Vec<String> = engine.list_folders().unwrap().into_iter().map(|f| f.id).collect();
    assert_eq!(folders, std::slice::from_ref(&kept));
    assert_eq!(engine.list_deleted().unwrap().len(), 2);
    assert_eq!(engine.list_documents(Some(kept)).unwrap()[0].id, other);
    let restored = engine.restore_deleted(deep).unwrap();
    assert!(restored.folder_missing);
    assert!(restored.document.folder_id.is_none());
}

#[test]
fn a_document_deleted_from_a_nested_folder_is_restored_to_that_folder() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let ids = chain(&engine, 4);
    let doc = scan(&engine, dir.path(), Some(ids[3].clone()), "A");
    engine.delete_document(doc.clone()).unwrap();
    let restored = engine.restore_deleted(doc).unwrap();
    assert!(!restored.folder_missing);
    assert_eq!(restored.document.folder_id.as_deref(), Some(ids[3].as_str()));
}

#[test]
fn searching_a_folder_also_finds_titles_in_folders_inside_it() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let ids = chain(&engine, 2);
    let other = engine.create_folder("Other".into()).unwrap().id;
    let inner = scan(&engine, dir.path(), Some(ids[1].clone()), "Invoice inner");
    scan(&engine, dir.path(), Some(other), "Invoice other");
    let hits: Vec<String> = engine
        .search_text("invoice".into(), Some(ids[0].clone()))
        .unwrap()
        .into_iter()
        .map(|h| h.document.id)
        .collect();
    assert_eq!(hits, [inner]);
}
