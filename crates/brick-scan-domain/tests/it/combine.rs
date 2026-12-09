use std::path::Path;

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::types::{ScanNewPage, ScanPageRange, ScanSplitPart};

use crate::documents::page_png;
use crate::open;

fn document(engine: &ScanEngine, dir: &Path, title: &str, shades: &[u8]) -> String {
    let pages: Vec<ScanNewPage> = shades
        .iter()
        .map(|&shade| {
            let path = page_png(dir, &format!("{title}{shade}"), shade);
            let imported = engine.import_image(path.to_string_lossy().into_owned()).unwrap();
            ScanNewPage {
                file_id: imported.file_id,
                corners: None,
                look: "original".into(),
                quarter_turns: 0,
            }
        })
        .collect();
    engine.create_document(None, title.into(), pages).unwrap().id
}

fn renders(engine: &ScanEngine, document: &str) -> Vec<Vec<u8>> {
    engine
        .get_document(document.into())
        .unwrap()
        .pages
        .into_iter()
        .map(|page| engine.render_page(page.id, 64).unwrap())
        .collect()
}

fn merge(engine: &ScanEngine, ids: Vec<String>) -> Result<String, String> {
    engine
        .merge_documents(engine.new_ticket(), ids, None, "Both".into())
        .map(|d| d.id)
        .map_err(|f| f.code)
}

fn part(first: u32, last: u32, title: &str) -> ScanSplitPart {
    ScanSplitPart {
        first,
        last,
        title: title.into(),
    }
}

#[test]
fn merging_and_splitting_are_refused_until_unlocked() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let a = document(&engine, dir.path(), "a", &[10, 20]);
    let b = document(&engine, dir.path(), "b", &[30]);
    assert_eq!(merge(&engine, vec![a.clone(), b]), Err("scan.unlock.needed".into()));
    let split = engine.split_document(engine.new_ticket(), a, vec![part(1, 1, "One")]);
    assert_eq!(split.unwrap_err().code, "scan.unlock.needed");
    assert_eq!(engine.list_documents(None).unwrap().len(), 2);
}

#[test]
fn a_merge_holds_every_page_in_order_and_outlives_its_sources() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    engine.set_unlocked(true).unwrap();
    let a = document(&engine, dir.path(), "a", &[10, 20, 30]);
    let b = document(&engine, dir.path(), "b", &[40, 50]);
    let expected: Vec<Vec<u8>> = renders(&engine, &b).into_iter().chain(renders(&engine, &a)).collect();
    let merged = merge(&engine, vec![b.clone(), a.clone()]).unwrap();
    assert_eq!(renders(&engine, &merged), expected);
    engine.delete_document(a).unwrap();
    engine.delete_document(b).unwrap();
    assert_eq!(renders(&engine, &merged), expected);
}

#[test]
fn a_merge_needs_two_documents_that_exist() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    engine.set_unlocked(true).unwrap();
    let a = document(&engine, dir.path(), "a", &[10]);
    assert_eq!(
        merge(&engine, vec![a.clone()]),
        Err("scan.pdf.too_few_documents".into())
    );
    assert_eq!(
        merge(&engine, vec![a, "gone".into()]),
        Err("scan.document.not_found".into())
    );
    assert_eq!(engine.list_documents(None).unwrap().len(), 1);
}

#[test]
fn a_split_gives_one_document_per_range_and_keeps_the_source() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    engine.set_unlocked(true).unwrap();
    let source = document(&engine, dir.path(), "s", &[10, 20, 30, 40]);
    let pages = renders(&engine, &source);
    let parts = engine
        .split_document(
            engine.new_ticket(),
            source.clone(),
            vec![part(1, 2, "Front"), part(4, 4, "Back")],
        )
        .unwrap();
    assert_eq!(
        parts.iter().map(|d| d.title.as_str()).collect::<Vec<_>>(),
        ["Front", "Back"]
    );
    assert_eq!(renders(&engine, &parts[0].id), pages[0..2]);
    assert_eq!(renders(&engine, &parts[1].id), pages[3..4]);
    assert_eq!(renders(&engine, &source), pages);
}

#[test]
fn a_split_with_any_bad_range_or_title_creates_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    engine.set_unlocked(true).unwrap();
    let source = document(&engine, dir.path(), "s", &[10, 20]);
    for parts in [
        vec![part(1, 1, "Ok"), part(2, 3, "Past the end")],
        vec![part(2, 1, "Backwards")],
        vec![part(0, 1, "Zero")],
        vec![part(1, 1, "  ")],
        vec![],
    ] {
        assert!(
            engine
                .split_document(engine.new_ticket(), source.clone(), parts)
                .is_err()
        );
    }
    assert_eq!(engine.list_documents(None).unwrap().len(), 1);
}

#[test]
fn a_cancelled_merge_creates_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    engine.set_unlocked(true).unwrap();
    let a = document(&engine, dir.path(), "a", &[10]);
    let b = document(&engine, dir.path(), "b", &[20]);
    let ticket = engine.new_ticket();
    engine.cancel_ticket(ticket);
    let result = engine.merge_documents(ticket, vec![a, b], None, "Both".into());
    assert_eq!(result.unwrap_err().code, "command.cancelled");
    assert_eq!(engine.list_documents(None).unwrap().len(), 2);
}

#[test]
fn page_ranges_read_as_people_write_them() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let ranges = engine.parse_page_ranges(" 1-3 , 5,7 - 8".into(), 8).unwrap();
    let pairs: Vec<(u32, u32)> = ranges.iter().map(|r: &ScanPageRange| (r.first, r.last)).collect();
    assert_eq!(pairs, [(1, 3), (5, 5), (7, 8)]);
    for bad in ["", "0", "9", "3-1", "1-", "a", "1,,2"] {
        assert_eq!(
            engine.parse_page_ranges(bad.into(), 8).unwrap_err().code,
            "scan.pdf.invalid_range"
        );
    }
}
