use std::fs;

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::types::ScanSearchHit;
use pdf_writer::{Content, Finish, Name, Pdf, Rect, Ref, Str};

use crate::documents::failure_code;
use crate::open;
use crate::text::{recognised, text_page};

fn titles(hits: &[ScanSearchHit]) -> Vec<&str> {
    hits.iter().map(|hit| hit.document.title.as_str()).collect()
}

fn find(engine: &ScanEngine, query: &str) -> Vec<ScanSearchHit> {
    engine.search_text(query.into(), None).unwrap()
}

fn marked(text: &str, hit_marks: &[brick_scan_domain::api::types::ScanMarkedRange]) -> Vec<String> {
    let units: Vec<u16> = text.encode_utf16().collect();
    hit_marks
        .iter()
        .map(|mark| String::from_utf16(&units[mark.start as usize..(mark.start + mark.length) as usize]).unwrap())
        .collect()
}

#[test]
fn every_typed_word_must_be_somewhere_in_the_title_or_the_pages() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 6).unwrap();
    let (both, pages) = recognised(
        &engine,
        dir.path(),
        "Letter",
        &[&["Nothing to see"], &["Invoice from Northwind"], &["Payment received"]],
    );
    recognised(&engine, dir.path(), "Memo", &[&["Invoice from Contoso"]]);

    let hits = find(&engine, "northwind payment");
    assert_eq!(titles(&hits), ["Letter"]);
    assert_eq!(hits[0].document.id, both);
    assert_eq!(hits[0].page_ids, [pages[1].clone(), pages[2].clone()]);
    assert_eq!(hits[0].excerpt.as_deref(), Some("Invoice from Northwind"));
    assert_eq!(marked("Invoice from Northwind", &hits[0].excerpt_marks), ["Northwind"]);

    assert_eq!(find(&engine, "invoice").len(), 2);
    assert_eq!(titles(&find(&engine, "inv conto")), ["Memo"]);
    assert!(find(&engine, "voice").is_empty());
    assert!(find(&engine, "northwind contoso").is_empty());
    assert!(find(&engine, "  ,, ").is_empty());
}

#[test]
fn accents_case_and_line_end_hyphens_do_not_get_in_the_way() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 6).unwrap();
    recognised(
        &engine,
        dir.path(),
        "Bulletin",
        &[&["Élève reçu à Genève", "The docu-", "mentation is here"]],
    );
    for query in ["eleve", "ÉLÈVE", "élève", "geneve recu", "documentation", "docu"] {
        assert_eq!(titles(&find(&engine, query)), ["Bulletin"], "{query}");
    }
    let hits = find(&engine, "eleve");
    assert_eq!(
        marked(hits[0].excerpt.as_deref().unwrap(), &hits[0].excerpt_marks),
        ["Élève"]
    );
}

#[test]
fn titles_match_before_recognition_and_rank_above_text() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 6).unwrap();
    recognised(&engine, dir.path(), "Old notes", &[&["Garden plans for spring"]]);
    let unread = text_page(&engine, dir.path(), "u", &["Garden shed"]);
    engine
        .create_document(None, "Garden Élan receipts".into(), vec![unread])
        .unwrap();

    let hits = find(&engine, "garden");
    assert_eq!(titles(&hits), ["Garden Élan receipts", "Old notes"]);
    assert_eq!(marked("Garden Élan receipts", &hits[0].title_marks), ["Garden"]);
    assert!(hits[0].page_ids.is_empty() && hits[0].excerpt.is_none());
    assert_eq!(titles(&find(&engine, "elan")), ["Garden Élan receipts"]);
    assert!(find(&engine, "shed").is_empty());
}

#[test]
fn a_folder_narrows_the_search_and_removed_documents_and_pages_are_not_found() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 6).unwrap();
    let folder = engine.create_folder("Taxes".into()).unwrap().id;
    let (inside, _) = recognised(&engine, dir.path(), "Inside", &[&["Harbour dues paid"]]);
    engine.move_document(inside.clone(), Some(folder.clone())).unwrap();
    let (outside, pages) = recognised(
        &engine,
        dir.path(),
        "Outside",
        &[&["Harbour master"], &["Lighthouse keeper"]],
    );

    assert_eq!(find(&engine, "harbour").len(), 2);
    let narrowed = engine.search_text("harbour".into(), Some(folder)).unwrap();
    assert_eq!(titles(&narrowed), ["Inside"]);
    assert_eq!(
        failure_code(engine.search_text("harbour".into(), Some("missing".into()))),
        "scan.folder.not_found"
    );

    engine.delete_page(outside.clone(), pages[1].clone()).unwrap();
    assert!(find(&engine, "lighthouse").is_empty());
    engine.delete_document(outside).unwrap();
    assert_eq!(titles(&find(&engine, "harbour")), ["Inside"]);
    engine.purge_deleted(None).unwrap();
    assert_eq!(titles(&find(&engine, "harbour")), ["Inside"]);
}

#[test]
fn text_already_in_an_imported_pdf_is_found_at_once() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 6).unwrap();
    let mut pdf = Pdf::new();
    let (tree, font) = (Ref::new(2), Ref::new(3));
    pdf.catalog(Ref::new(1)).pages(tree);
    pdf.pages(tree).kids([Ref::new(10), Ref::new(12)]).count(2);
    for (index, words) in ["Blank cover", "Tenancy agreement for Marlowe"].iter().enumerate() {
        let (page_id, content) = (Ref::new(10 + 2 * index as i32), Ref::new(11 + 2 * index as i32));
        let mut page = pdf.page(page_id);
        page.media_box(Rect::new(0.0, 0.0, 400.0, 200.0))
            .parent(tree)
            .contents(content);
        page.resources().fonts().pair(Name(b"F1"), font);
        page.finish();
        let mut text = Content::new();
        text.begin_text()
            .set_font(Name(b"F1"), 14.0)
            .next_line(20.0, 100.0)
            .show(Str(words.as_bytes()))
            .end_text();
        pdf.stream(content, &text.finish());
    }
    pdf.type1_font(font).base_font(Name(b"Helvetica"));
    let path = dir.path().join("lease.pdf");
    fs::write(&path, pdf.finish()).unwrap();
    let document = engine
        .import_pdf(path.to_string_lossy().into_owned(), None, "Lease".into())
        .unwrap();
    assert!(engine.pending_text().unwrap().is_empty());

    let hits = find(&engine, "marlowe tenancy");
    assert_eq!(titles(&hits), ["Lease"]);
    let second = engine.get_document(document.id).unwrap().pages[1].id.clone();
    assert_eq!(hits[0].page_ids, [second]);
    assert_eq!(
        marked(hits[0].excerpt.as_deref().unwrap(), &hits[0].excerpt_marks),
        ["tenancy", "marlowe"]
    );
}

#[test]
fn matching_lines_are_found_page_by_page_with_their_place_on_the_page() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 5).unwrap();
    let (document, pages) = recognised(
        &engine,
        dir.path(),
        "Bills",
        &[
            &["Élève reçu en mars", "Nothing here"],
            &["Other words"],
            &["Third page", "Les élèves arrivent"],
        ],
    );
    let found = engine.find_text(document.clone(), "ELEVE".into()).unwrap();
    let places: Vec<(&str, &str)> = found
        .iter()
        .map(|line| (line.page_id.as_str(), line.text.as_str()))
        .collect();
    assert_eq!(
        places,
        [
            (pages[0].as_str(), "Élève reçu en mars"),
            (pages[2].as_str(), "Les élèves arrivent")
        ]
    );
    assert!(found[0].y < 0.3 && found[1].y > found[0].y);
    assert!(found.iter().all(|line| line.width > 0.1 && line.x + line.width <= 1.0));
    assert!(engine.find_text(document, "leve".into()).unwrap().is_empty());
    assert_eq!(
        failure_code(engine.find_text("missing".into(), "x".into())),
        "scan.document.not_found"
    );
}
