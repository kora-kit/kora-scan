use std::path::Path;

use brick_scan_domain::api::engine::ScanEngine;

use crate::documents::import;
use crate::open;

fn scan(engine: &ScanEngine, dir: &Path, folder: Option<String>, title: &str) -> String {
    engine
        .create_document(folder, title.into(), vec![import(engine, dir, title)])
        .unwrap()
        .id
}

fn ids_in(engine: &ScanEngine, folder: Option<String>) -> Vec<String> {
    let mut ids: Vec<String> = engine
        .list_documents(folder)
        .unwrap()
        .into_iter()
        .map(|d| d.id)
        .collect();
    ids.sort();
    ids
}

#[test]
fn moving_several_documents_reports_where_each_came_from_so_it_can_be_undone() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let taxes = engine.create_folder("Taxes".into()).unwrap().id;
    let home = engine.create_folder("Home".into()).unwrap().id;
    let a = scan(&engine, dir.path(), Some(taxes.clone()), "A");
    let b = scan(&engine, dir.path(), None, "B");
    let moved = engine
        .move_documents(vec![a.clone(), b.clone()], Some(home.clone()))
        .unwrap();
    assert_eq!(ids_in(&engine, Some(home.clone())).len(), 2);
    for entry in moved {
        engine.move_documents(vec![entry.id], entry.previous_folder_id).unwrap();
    }
    assert_eq!(ids_in(&engine, Some(taxes)), [a]);
    assert_eq!(ids_in(&engine, None), [b]);
    assert!(ids_in(&engine, Some(home)).is_empty());
}

#[test]
fn a_move_that_names_a_missing_document_moves_none_of_them() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let home = engine.create_folder("Home".into()).unwrap().id;
    let a = scan(&engine, dir.path(), None, "A");
    let failure = engine
        .move_documents(vec![a.clone(), "missing".into()], Some(home.clone()))
        .unwrap_err();
    assert_eq!(failure.code, "scan.document.not_found");
    assert_eq!(ids_in(&engine, None), [a]);
    assert!(ids_in(&engine, Some(home)).is_empty());
}

#[test]
fn deleting_several_then_restoring_them_puts_each_back_in_its_folder() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let taxes = engine.create_folder("Taxes".into()).unwrap().id;
    let a = scan(&engine, dir.path(), Some(taxes.clone()), "A");
    let b = scan(&engine, dir.path(), None, "B");
    assert_eq!(engine.delete_documents(vec![a.clone(), b.clone()]).unwrap(), 2);
    assert!(ids_in(&engine, Some(taxes.clone())).is_empty());
    assert_eq!(engine.list_deleted().unwrap().len(), 2);
    let restored = engine.restore_documents(vec![a.clone(), b.clone()]).unwrap();
    assert!(restored.iter().all(|r| !r.folder_missing));
    assert_eq!(ids_in(&engine, Some(taxes)), [a]);
    assert_eq!(ids_in(&engine, None), [b]);
    assert!(engine.list_deleted().unwrap().is_empty());
}

#[test]
fn a_delete_that_names_a_missing_document_deletes_none_of_them() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let a = scan(&engine, dir.path(), None, "A");
    assert!(engine.delete_documents(vec![a.clone(), "missing".into()]).is_err());
    assert_eq!(ids_in(&engine, None), [a]);
    assert!(engine.list_deleted().unwrap().is_empty());
}

#[test]
fn a_restore_that_names_a_live_document_restores_none_of_them() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let a = scan(&engine, dir.path(), None, "A");
    let b = scan(&engine, dir.path(), None, "B");
    engine.delete_documents(vec![a.clone()]).unwrap();
    assert!(engine.restore_documents(vec![a, b]).is_err());
    assert_eq!(engine.list_deleted().unwrap().len(), 1);
}

#[test]
fn an_empty_batch_is_refused_as_invalid_input() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    assert_eq!(
        engine.delete_documents(vec![]).unwrap_err().code,
        "command.invalid_input"
    );
}
