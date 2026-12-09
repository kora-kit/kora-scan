use std::fs;

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::types::{ScanExportedFile, ScanFailure, ScanNewPage, ScanPdfOptions};
use lopdf::{Document, LoadOptions};

use crate::documents::{failure_code, import, stored_files};
use crate::open;

fn lease(engine: &ScanEngine, dir: &std::path::Path) -> String {
    let pages: Vec<ScanNewPage> = (0..2).map(|n| import(engine, dir, &format!("p{n}"))).collect();
    engine.create_document(None, "Lease".into(), pages).unwrap().id
}

fn export(
    engine: &ScanEngine,
    document: &str,
    out: &std::path::Path,
    watermark: Option<&str>,
    password: Option<&str>,
) -> Result<ScanExportedFile, ScanFailure> {
    engine.export_pdf(
        engine.new_ticket(),
        document.into(),
        out.to_string_lossy().into_owned(),
        ScanPdfOptions {
            paper: "a4".into(),
            target_bytes: None,
            password: password.map(Into::into),
            watermark: watermark.map(Into::into),
            text_layer: false,
            markings: true,
        },
    )
}

#[test]
fn a_watermark_is_on_every_exported_page_and_nowhere_in_storage() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 6).unwrap();
    let document = lease(&engine, dir.path());
    let stored = stored_files(&dir);
    let out = dir.path().join("marked.pdf");
    export(&engine, &document, &out, Some("Copy for Okapi Ltd"), None).unwrap();
    let pdf = Document::load(&out).unwrap();
    for page in 1..=2 {
        assert!(pdf.extract_text(&[page]).unwrap().contains("Copy for Okapi Ltd"));
    }
    assert_eq!(stored_files(&dir), stored);
    let plain = dir.path().join("plain.pdf");
    export(&engine, &document, &plain, None, None).unwrap();
    let pdf = Document::load(&plain).unwrap();
    assert_eq!(pdf.extract_text(&[1, 2]).unwrap().trim(), "");
}

#[test]
fn a_watermark_and_a_password_go_together() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 6).unwrap();
    let document = lease(&engine, dir.path());
    let out = dir.path().join("both.pdf");
    export(&engine, &document, &out, Some("DRAFT"), Some("tulip-7")).unwrap();
    let bytes = fs::read(&out).unwrap();
    let opened = Document::load_mem_with_options(&bytes, LoadOptions::with_password("tulip-7")).unwrap();
    assert!(opened.extract_text(&[2]).unwrap().contains("DRAFT"));
}

#[test]
fn a_watermark_the_font_cannot_show_stops_the_export() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 6).unwrap();
    let document = lease(&engine, dir.path());
    let out = dir.path().join("none.pdf");
    assert_eq!(
        failure_code(export(&engine, &document, &out, Some("機密"), None)),
        "scan.export.watermark_text"
    );
    assert!(!out.exists());
    export(&engine, &document, &out, Some("Копия для Анны"), None).unwrap();
    let pdf = Document::load(&out).unwrap();
    assert!(pdf.extract_text(&[2]).unwrap().contains("Копия для Анны"));
}
