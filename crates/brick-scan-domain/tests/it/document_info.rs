use brick_scan_domain::api::engine::ScanEngine;

use crate::documents::failure_code;
use crate::open;
use crate::text::{recognised, states, texts};

fn page_texts(engine: &ScanEngine, pages: &[String]) -> Vec<Vec<String>> {
    pages
        .iter()
        .map(|page| {
            texts(&engine.page_text(page.clone()).unwrap())
                .into_iter()
                .map(str::to_owned)
                .collect()
        })
        .collect()
}

#[test]
fn stored_size_shrinks_when_a_page_leaves_and_an_unknown_document_is_not_found() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, pages) = recognised(&engine, dir.path(), "Lease", &[&["RENT"], &["DEPOSIT"]]);
    let before = engine.document_info(document.clone()).unwrap().stored_bytes;
    engine.delete_page(document.clone(), pages[1].clone()).unwrap();
    let after = engine.document_info(document).unwrap().stored_bytes;
    assert!(after > 0 && after < before);
    assert_eq!(
        failure_code(engine.document_info("missing".into())),
        "scan.document.not_found"
    );
}

#[test]
fn info_names_the_languages_used_among_those_supported_and_the_recogniser() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, _) = recognised(&engine, dir.path(), "Memo", &[&["HELLO"]]);
    let info = engine.document_info(document).unwrap();
    assert!(!info.languages.is_empty());
    assert!(
        info.languages
            .iter()
            .all(|name| info.supported_languages.contains(name))
    );
    assert!(info.recogniser_version.is_some());
    assert_eq!(info.markings, 0);
}

#[test]
fn recognising_again_in_one_language_keeps_the_words_and_remembers_the_language() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, pages) = recognised(&engine, dir.path(), "Note", &[&["INVOICE"], &["TOTAL"]]);
    let before = page_texts(&engine, &pages);
    let again = engine
        .rerecognise_text(engine.new_ticket(), document.clone(), vec!["fr".into()])
        .unwrap();
    assert!(again.iter().all(|page| page.state == "done"));
    assert_eq!(page_texts(&engine, &pages), before);
    assert_eq!(engine.document_info(document).unwrap().languages, ["fr"]);
}

#[test]
fn recognising_again_in_an_unknown_language_changes_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, pages) = recognised(&engine, dir.path(), "Card", &[&["NAME"]]);
    let before = page_texts(&engine, &pages);
    let refused = engine.rerecognise_text(engine.new_ticket(), document.clone(), vec!["xx".into()]);
    assert_eq!(failure_code(refused), "scan.text.unsupported_language");
    assert_eq!(states(&engine, &document), ["done"]);
    assert_eq!(page_texts(&engine, &pages), before);
}

#[test]
fn stopped_recognition_still_shows_the_text_already_read() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, pages) = recognised(&engine, dir.path(), "Form", &[&["SIGNED"]]);
    let before = page_texts(&engine, &pages);
    let ticket = engine.new_ticket();
    engine.cancel_ticket(ticket);
    let _ = engine.rerecognise_text(ticket, document.clone(), vec![]);
    engine.stop_text(Some(document.clone())).unwrap();
    assert_eq!(states(&engine, &document), ["stopped"]);
    assert_eq!(page_texts(&engine, &pages), before);
}
