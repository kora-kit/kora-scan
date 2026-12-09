use std::path::Path;

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::types::{ScanMarking, ScanPlacement, ScanRedactionBox, ScanSplitPart};

use crate::documents::import;
use crate::open;
use crate::signatures::scribble;

fn scanned(engine: &ScanEngine, dir: &Path, title: &str, pages: usize) -> (String, Vec<String>) {
    let new = (0..pages)
        .map(|n| import(engine, dir, &format!("{title}{n}")))
        .collect();
    let id = engine.create_document(None, title.into(), new).unwrap().id;
    (id.clone(), page_ids(engine, &id))
}

fn page_ids(engine: &ScanEngine, document: &str) -> Vec<String> {
    let pages = engine.get_document(document.into()).unwrap().pages;
    pages.into_iter().map(|page| page.id).collect()
}

fn two_page_pdf(engine: &ScanEngine, dir: &Path) -> (String, Vec<String>) {
    use pdf_writer::{Content, Finish, Pdf, Rect, Ref};
    let mut pdf = Pdf::new();
    pdf.catalog(Ref::new(1)).pages(Ref::new(2));
    pdf.pages(Ref::new(2)).kids([Ref::new(10), Ref::new(12)]).count(2);
    for (page, content) in [(10, 11), (12, 13)] {
        pdf.page(Ref::new(page))
            .media_box(Rect::new(0.0, 0.0, 600.0, 300.0))
            .parent(Ref::new(2))
            .contents(Ref::new(content))
            .finish();
        let mut drawing = Content::new();
        drawing
            .set_fill_rgb(0.0, 0.0, 1.0)
            .rect(0.0, 0.0, 100.0, 300.0)
            .fill_nonzero();
        pdf.stream(Ref::new(content), &drawing.finish());
    }
    let path = dir.join("in.pdf");
    std::fs::write(&path, pdf.finish()).unwrap();
    let id = engine
        .import_pdf(path.to_string_lossy().into_owned(), None, "Lease".into())
        .unwrap()
        .id;
    (id.clone(), page_ids(engine, &id))
}

fn mark(engine: &ScanEngine, page: &str) {
    engine
        .add_stroke(
            page.into(),
            "highlight".into(),
            "pink".into(),
            0.04,
            vec![0.1, 0.2, 0.6, 0.25],
        )
        .unwrap();
    engine
        .add_note(page.into(), "red".into(), 0.7, 0.9, "Sign here".into())
        .unwrap();
}

type Seen = (
    String,
    String,
    Option<i64>,
    Vec<i64>,
    Option<(i64, i64)>,
    Option<String>,
);

fn thousandths(value: f64) -> i64 {
    (value * 1000.0).round() as i64
}

fn seen(engine: &ScanEngine, page: &str) -> Vec<Seen> {
    let listed: Vec<ScanMarking> = engine.list_markings(page.into()).unwrap();
    listed
        .into_iter()
        .map(|m| {
            (
                m.kind,
                m.colour,
                m.width.map(thousandths),
                m.points.iter().copied().map(thousandths).collect(),
                m.x.zip(m.y).map(|(x, y)| (thousandths(x), thousandths(y))),
                m.note,
            )
        })
        .collect()
}

fn part(first: u32, last: u32, title: &str) -> ScanSplitPart {
    ScanSplitPart {
        first,
        last,
        title: title.into(),
    }
}

#[test]
fn merged_and_split_scans_show_each_pages_markings_where_they_were() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (first, first_pages) = scanned(&engine, dir.path(), "a", 1);
    let (second, second_pages) = scanned(&engine, dir.path(), "b", 2);
    engine.rotate_page(second_pages[1].clone(), 1).unwrap();
    mark(&engine, &second_pages[1]);
    engine
        .add_stroke(
            first_pages[0].clone(),
            "pen".into(),
            "blue".into(),
            0.01,
            vec![0.3, 0.3],
        )
        .unwrap();
    let before = seen(&engine, &second_pages[1]);
    assert_eq!(before.len(), 2);
    let merged = engine
        .merge_documents(engine.new_ticket(), vec![first, second.clone()], None, "Both".into())
        .unwrap();
    let merged_pages = page_ids(&engine, &merged.id);
    assert_eq!(seen(&engine, &merged_pages[0]), seen(&engine, &first_pages[0]));
    assert!(seen(&engine, &merged_pages[1]).is_empty());
    assert_eq!(seen(&engine, &merged_pages[2]), before);
    let parts = engine
        .split_document(
            engine.new_ticket(),
            merged.id,
            vec![part(1, 2, "Head"), part(3, 3, "Tail")],
        )
        .unwrap();
    assert_eq!(seen(&engine, &page_ids(&engine, &parts[1].id)[0]), before);
    assert_eq!(seen(&engine, &page_ids(&engine, &parts[0].id)[0]).len(), 1);
    assert_eq!(seen(&engine, &second_pages[1]), before);
    engine
        .delete_marking(engine.list_markings(merged_pages[2].clone()).unwrap()[0].id.clone())
        .unwrap();
    assert_eq!(seen(&engine, &second_pages[1]), before);
}

#[test]
fn pdf_pages_keep_their_markings_through_a_split_and_a_merge_with_a_scan() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (pdf, pdf_pages) = two_page_pdf(&engine, dir.path());
    let (scan, scan_pages) = scanned(&engine, dir.path(), "s", 1);
    engine.rotate_page(pdf_pages[1].clone(), 1).unwrap();
    mark(&engine, &pdf_pages[1]);
    mark(&engine, &scan_pages[0]);
    let before = seen(&engine, &pdf_pages[1]);
    let parts = engine
        .split_document(engine.new_ticket(), pdf.clone(), vec![part(2, 2, "Second")])
        .unwrap();
    assert_eq!(seen(&engine, &page_ids(&engine, &parts[0].id)[0]), before);
    let merged = engine
        .merge_documents(engine.new_ticket(), vec![scan, pdf], None, "Both".into())
        .unwrap();
    let merged_pages = page_ids(&engine, &merged.id);
    assert_eq!(seen(&engine, &merged_pages[0]), seen(&engine, &scan_pages[0]));
    assert!(seen(&engine, &merged_pages[1]).is_empty());
    assert_eq!(seen(&engine, &merged_pages[2]), before);
}

#[test]
fn redaction_drops_markings_that_touch_a_box_and_carries_the_rest() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, pages) = scanned(&engine, dir.path(), "a", 2);
    let stroke = |colour: &str, points: Vec<f64>| {
        engine
            .add_stroke(pages[0].clone(), "pen".into(), colour.into(), 0.01, points)
            .unwrap();
    };
    stroke("red", vec![0.45, 0.45, 0.5, 0.5]);
    stroke("blue", vec![0.1, 0.5, 0.9, 0.5]);
    stroke("green", vec![0.1, 0.1, 0.9, 0.1]);
    stroke("ink", vec![0.1, 0.395, 0.3, 0.395]);
    engine
        .add_note(pages[0].clone(), "ink".into(), 0.5, 0.55, "Inside".into())
        .unwrap();
    engine
        .add_note(pages[0].clone(), "ink".into(), 0.5, 0.9, "Outside".into())
        .unwrap();
    mark(&engine, &pages[1]);
    let made = engine
        .redact_document(
            engine.new_ticket(),
            document,
            vec![ScanRedactionBox {
                page_id: pages[0].clone(),
                x: 0.4,
                y: 0.4,
                width: 0.2,
                height: 0.2,
            }],
            "Redacted".into(),
        )
        .unwrap();
    let made_pages = page_ids(&engine, &made.id);
    let kept: Vec<(String, Option<String>)> = seen(&engine, &made_pages[0])
        .into_iter()
        .map(|(_, colour, _, _, _, note)| (colour, note))
        .collect();
    assert_eq!(
        kept,
        [
            ("green".to_owned(), None),
            ("ink".to_owned(), None),
            ("ink".to_owned(), Some("Outside".to_owned()))
        ]
    );
    assert_eq!(seen(&engine, &made_pages[1]), seen(&engine, &pages[1]));
    assert_eq!(seen(&engine, &pages[0]).len(), 6);
}

#[test]
fn a_signed_page_keeps_its_markings_even_when_it_was_rotated() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (document, pages) = scanned(&engine, dir.path(), "a", 1);
    engine.rotate_page(pages[0].clone(), 1).unwrap();
    mark(&engine, &pages[0]);
    let signature = engine.save_signature(scribble(), 3.0).unwrap().id;
    let signed = engine
        .place_signatures(
            engine.new_ticket(),
            document,
            vec![ScanPlacement {
                page_id: pages[0].clone(),
                signature_id: Some(signature),
                text: None,
                left: 0.3,
                top: 0.3,
                width: 0.3,
                turn: 0.0,
            }],
            None,
            0.0,
            "Signed".into(),
        )
        .unwrap();
    assert_eq!(
        seen(&engine, &page_ids(&engine, &signed.id)[0]),
        seen(&engine, &pages[0])
    );
}

fn archived(engine: &ScanEngine, dir: &Path) -> String {
    let out = dir.join("all.brickscan.zip").to_string_lossy().into_owned();
    engine
        .export_archive(engine.new_ticket(), None, true, out.clone())
        .unwrap();
    out
}

fn by_title(engine: &ScanEngine, title: &str) -> Vec<String> {
    let found = engine.list_documents(None).unwrap();
    let document = found.into_iter().find(|d| d.title == title).unwrap();
    page_ids(engine, &document.id)
}

#[test]
fn an_archive_brings_markings_back_on_scanned_and_pdf_pages() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (_, scan_pages) = scanned(&engine, dir.path(), "Scan", 2);
    let (_, pdf_pages) = two_page_pdf(&engine, dir.path());
    engine.rotate_page(scan_pages[1].clone(), 1).unwrap();
    engine.rotate_page(pdf_pages[0].clone(), 1).unwrap();
    mark(&engine, &scan_pages[1]);
    mark(&engine, &pdf_pages[0]);
    let archive = archived(&engine, dir.path());
    let target_dir = tempfile::tempdir().unwrap();
    let target = open(&target_dir, 2).unwrap();
    let report = target.import_archive(target.new_ticket(), archive).unwrap();
    assert!(report.refused.is_empty());
    let scan = by_title(&target, "Scan");
    assert!(seen(&target, &scan[0]).is_empty());
    assert_eq!(seen(&target, &scan[1]), seen(&engine, &scan_pages[1]));
    let pdf = by_title(&target, "Lease");
    assert_eq!(seen(&target, &pdf[0]), seen(&engine, &pdf_pages[0]));
    assert!(seen(&target, &pdf[1]).is_empty());
}

#[test]
fn an_archive_with_a_marking_outside_the_rules_does_not_bring_that_document_in() {
    use std::io::{Read, Write};
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let (_, pages) = scanned(&engine, dir.path(), "Scan", 1);
    mark(&engine, &pages[0]);
    let archive = archived(&engine, dir.path());
    let mut source = zip::ZipArchive::new(std::fs::File::open(&archive).unwrap()).unwrap();
    let forged = dir.path().join("forged.brickscan.zip");
    let mut writer = zip::ZipWriter::new(std::fs::File::create(&forged).unwrap());
    for index in 0..source.len() {
        let mut file = source.by_index(index).unwrap();
        let name = file.name().unwrap().into_owned();
        let mut bytes = Vec::new();
        file.read_to_end(&mut bytes).unwrap();
        if name.ends_with("document.json") {
            let text = String::from_utf8(bytes).unwrap();
            assert!(text.contains("\"pink\""));
            bytes = text.replace("\"pink\"", "\"mauve\"").into_bytes();
        }
        writer
            .start_file(name, zip::write::SimpleFileOptions::default())
            .unwrap();
        writer.write_all(&bytes).unwrap();
    }
    writer.finish().unwrap();
    let target_dir = tempfile::tempdir().unwrap();
    let target = open(&target_dir, 2).unwrap();
    let report = target
        .import_archive(target.new_ticket(), forged.to_string_lossy().into_owned())
        .unwrap();
    assert_eq!(report.refused.len(), 1);
    assert!(target.list_documents(None).unwrap().is_empty());
}
