use std::path::Path;

use brick_scan_domain::api::engine::ScanEngine;

use crate::documents::import;
use crate::open;

fn words() -> Vec<String> {
    (1..=200)
        .map(|n| {
            if n == 1 {
                "1 page".to_owned()
            } else {
                format!("{n} pages")
            }
        })
        .collect()
}

fn defaulted(engine: &ScanEngine, dir: &Path, pages: usize) -> String {
    let pages = (0..pages).map(|n| import(engine, dir, &format!("p{n}"))).collect();
    engine
        .create_document_with_default_title(None, "Scan 9 Dec 2026, 2 pages".into(), pages)
        .unwrap()
        .id
}

fn title(engine: &ScanEngine, id: &str) -> String {
    engine.get_document(id.into()).unwrap().document.title
}

#[test]
fn a_default_title_follows_pages_added_and_removed() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    engine.set_page_words(words()).unwrap();
    let id = defaulted(&engine, dir.path(), 2);
    let page = engine.get_document(id.clone()).unwrap().pages[0].id.clone();
    engine.delete_page(id.clone(), page).unwrap();
    assert_eq!(title(&engine, &id), "Scan 9 Dec 2026, 1 page");
    let more = vec![import(&engine, dir.path(), "x"), import(&engine, dir.path(), "y")];
    engine.add_captures_to_document(id.clone(), more).unwrap();
    assert_eq!(title(&engine, &id), "Scan 9 Dec 2026, 3 pages");
    let page = engine.get_document(id.clone()).unwrap().pages[0].id.clone();
    engine.split_facing_pages(page, 0.5, false).unwrap();
    assert_eq!(title(&engine, &id), "Scan 9 Dec 2026, 4 pages");
}

#[test]
fn a_renamed_title_never_changes_by_itself() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    engine.set_page_words(words()).unwrap();
    let id = defaulted(&engine, dir.path(), 2);
    let renamed = engine.rename_document(id.clone(), "Lease, 2 pages".into()).unwrap();
    assert!(!renamed.title_is_default);
    let page = engine.get_document(id.clone()).unwrap().pages[0].id.clone();
    engine.delete_page(id.clone(), page).unwrap();
    assert_eq!(title(&engine, &id), "Lease, 2 pages");
}

#[test]
fn a_title_given_by_the_user_is_not_treated_as_default() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    engine.set_page_words(words()).unwrap();
    let pages = vec![import(&engine, dir.path(), "a"), import(&engine, dir.path(), "b")];
    let id = engine.create_document(None, "Notes, 2 pages".into(), pages).unwrap().id;
    let page = engine.get_document(id.clone()).unwrap().pages[0].id.clone();
    engine.delete_page(id.clone(), page).unwrap();
    assert_eq!(title(&engine, &id), "Notes, 2 pages");
    assert!(engine.suggest_titles(id).unwrap().headings.is_empty());
}

#[test]
fn a_default_title_that_does_not_end_in_the_page_count_is_left_alone() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    engine.set_page_words(words()).unwrap();
    let pages = vec![import(&engine, dir.path(), "a"), import(&engine, dir.path(), "b")];
    let id = engine
        .create_document_with_default_title(None, "Scan 12 pages".into(), pages)
        .unwrap()
        .id;
    let page = engine.get_document(id.clone()).unwrap().pages[0].id.clone();
    engine.delete_page(id.clone(), page).unwrap();
    assert_eq!(title(&engine, &id), "Scan 12 pages");
}

#[test]
fn page_words_beyond_the_page_limit_are_refused() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let mut too_many = words();
    too_many.push("201 pages".into());
    assert!(engine.set_page_words(too_many).is_err());
    assert!(engine.set_page_words(vec![" ".into()]).is_err());
}
