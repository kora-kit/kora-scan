use std::fs;
use std::path::Path;

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::types::{ScanDocument, ScanFailure, ScanNewPage, ScanPdfOptions, ScanRedactionBox};
use image::RgbImage;
use lopdf::Document;
use pdf_writer::{Content, Finish, Name, Pdf, Rect, Ref, Str};

use crate::documents::{failure_code, import, stored_files};
use crate::open;

const MARKER: &[u8] = b"ZEBRAMARK";

fn scanned(engine: &ScanEngine, dir: &Path) -> String {
    let pages: Vec<ScanNewPage> = (0..2).map(|n| import(engine, dir, &format!("p{n}"))).collect();
    engine.create_document(None, "Lease".into(), pages).unwrap().id
}

fn page_ids(engine: &ScanEngine, document: &str) -> Vec<String> {
    let pages = engine.get_document(document.into()).unwrap().pages;
    pages.into_iter().map(|page| page.id).collect()
}

fn shown(engine: &ScanEngine, page: &str) -> RgbImage {
    image::load_from_memory(&engine.render_page(page.into(), 400).unwrap())
        .unwrap()
        .to_rgb8()
}

fn area(page: &str, x: f64, y: f64, width: f64, height: f64) -> ScanRedactionBox {
    ScanRedactionBox {
        page_id: page.into(),
        x,
        y,
        width,
        height,
    }
}

fn redact(engine: &ScanEngine, document: &str, boxes: Vec<ScanRedactionBox>) -> Result<ScanDocument, ScanFailure> {
    engine.redact_document(engine.new_ticket(), document.into(), boxes, "Lease (redacted)".into())
}

fn marked_pdf() -> Vec<u8> {
    let mut pdf = Pdf::new();
    let (tree, font) = (Ref::new(2), Ref::new(3));
    let ids = [Ref::new(10), Ref::new(12)];
    pdf.catalog(Ref::new(1)).pages(tree);
    pdf.pages(tree).kids(ids).count(2);
    pdf.type1_font(font).base_font(Name(b"Helvetica"));
    for (id, words) in ids.into_iter().zip([MARKER, b"OPENPAGE".as_slice()]) {
        let content = Ref::new(id.get() + 1);
        let mut page = pdf.page(id);
        page.media_box(Rect::new(0.0, 0.0, 400.0, 200.0))
            .parent(tree)
            .contents(content);
        page.resources().fonts().pair(Name(b"F1"), font);
        page.finish();
        let mut text = Content::new();
        text.begin_text()
            .set_font(Name(b"F1"), 40.0)
            .next_line(20.0, 80.0)
            .show(Str(words))
            .end_text();
        pdf.stream(content, &text.finish());
    }
    pdf.finish()
}

fn exported(engine: &ScanEngine, dir: &Path, document: &str, name: &str) -> Document {
    let out = dir.join(name);
    let options = ScanPdfOptions {
        paper: "fit_image".into(),
        target_bytes: None,
        password: None,
        watermark: None,
        text_layer: false,
        markings: true,
    };
    engine
        .export_pdf(
            engine.new_ticket(),
            document.into(),
            out.to_string_lossy().into_owned(),
            options,
        )
        .unwrap();
    let mut pdf = Document::load_mem(&fs::read(out).unwrap()).unwrap();
    pdf.decompress();
    pdf
}

fn holds_marker(pdf: &Document) -> bool {
    pdf.objects.values().any(|object| {
        object
            .as_stream()
            .is_ok_and(|stream| stream.content.windows(MARKER.len()).any(|window| window == MARKER))
    })
}

#[test]
fn a_redacted_scan_is_black_in_the_box_in_every_view_of_the_new_document() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 7).unwrap();
    let source = scanned(&engine, dir.path());
    let pages = page_ids(&engine, &source);
    let before: Vec<RgbImage> = pages.iter().map(|page| shown(&engine, page)).collect();
    let made = redact(&engine, &source, vec![area(&pages[0], 0.25, 0.25, 0.5, 0.25)]).unwrap();
    assert_eq!(made.page_count, 2);
    let new_pages = page_ids(&engine, &made.id);
    let after = shown(&engine, &new_pages[0]);
    let original = image::load_from_memory(&engine.render_original(new_pages[0].clone(), 400).unwrap())
        .unwrap()
        .to_rgb8();
    for view in [&after, &original] {
        let (width, height) = view.dimensions();
        let inside = view.get_pixel(width / 2, height * 3 / 8);
        assert!(inside.0.iter().all(|&channel| channel < 24), "{inside:?}");
        let outside = view.get_pixel(width / 2, height * 7 / 8);
        assert!(outside.0.iter().any(|&channel| channel > 48), "{outside:?}");
    }
    assert_eq!(shown(&engine, &new_pages[1]), before[1]);
    let still: Vec<RgbImage> = pages.iter().map(|page| shown(&engine, page)).collect();
    assert_eq!(still, before);
}

#[test]
fn a_redacted_pdf_page_keeps_no_text_while_other_pages_are_copied() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 7).unwrap();
    let path = dir.path().join("in.pdf");
    fs::write(&path, marked_pdf()).unwrap();
    let source = engine
        .import_pdf(path.to_string_lossy().into_owned(), None, "Lease".into())
        .unwrap();
    let pages = page_ids(&engine, &source.id);
    let made = redact(&engine, &source.id, vec![area(&pages[0], 0.0, 0.4, 0.2, 0.2)]).unwrap();
    let pdf = exported(&engine, dir.path(), &made.id, "redacted.pdf");
    assert_eq!(pdf.get_pages().len(), 2);
    assert!(!holds_marker(&pdf));
    assert!(!pdf.extract_text(&[1]).unwrap_or_default().contains("ZEBRAMARK"));
    assert!(pdf.extract_text(&[2]).unwrap().contains("OPENPAGE"));
    assert!(holds_marker(&exported(&engine, dir.path(), &source.id, "source.pdf")));
}

#[test]
fn a_redaction_that_cannot_be_done_is_refused_and_stores_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 7).unwrap();
    let source = scanned(&engine, dir.path());
    let pages = page_ids(&engine, &source);
    let stored = stored_files(&dir);
    let page = pages[0].as_str();
    assert_eq!(failure_code(redact(&engine, &source, vec![])), "scan.redact.empty");
    for outside in [
        area(page, 0.8, 0.1, 0.3, 0.1),
        area(page, -0.1, 0.1, 0.3, 0.1),
        area(page, 0.1, 0.95, 0.3, 0.1),
        area(page, f64::NAN, 0.1, 0.3, 0.1),
    ] {
        assert_eq!(
            failure_code(redact(&engine, &source, vec![outside])),
            "scan.redact.out_of_page"
        );
    }
    assert_eq!(
        failure_code(redact(&engine, &source, vec![area(page, 0.1, 0.1, 0.3, 0.001)])),
        "scan.redact.too_small"
    );
    assert_eq!(
        failure_code(redact(&engine, &source, vec![area("nope", 0.1, 0.1, 0.3, 0.1)])),
        "scan.page.not_found"
    );
    assert_eq!(stored_files(&dir), stored);
    assert_eq!(engine.list_documents(None).unwrap().len(), 1);
}
