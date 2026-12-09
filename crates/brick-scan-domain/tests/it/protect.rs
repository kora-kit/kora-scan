use brick_scan_domain::api::types::ScanPdfOptions;
use std::fs;

use brick_scan_domain::api::types::ScanNewPage;
use lopdf::{Document, LoadOptions};

use crate::documents::{failure_code, import};
use crate::open;

fn lease(engine: &brick_scan_domain::api::engine::ScanEngine, dir: &std::path::Path) -> String {
    let pages: Vec<ScanNewPage> = (0..2).map(|n| import(engine, dir, &format!("p{n}"))).collect();
    engine.create_document(None, "Lease".into(), pages).unwrap().id
}

#[test]
fn a_password_export_cannot_be_read_without_the_password() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 5).unwrap();
    let document = lease(&engine, dir.path());
    let out = dir.path().join("locked.pdf");
    let file = engine
        .export_pdf(
            engine.new_ticket(),
            document,
            out.to_string_lossy().into_owned(),
            ScanPdfOptions {
                paper: "a4".into(),
                target_bytes: None,
                password: Some("tulip-7".into()),
                watermark: None,
                text_layer: false,
                markings: true,
            },
        )
        .unwrap();
    assert_eq!(file.page_count, 2);
    let bytes = fs::read(&out).unwrap();
    assert!(Document::load_mem(&bytes).unwrap().is_encrypted());
    assert!(Document::load_mem_with_options(&bytes, LoadOptions::with_password("tulip-8")).is_err());
    let opened = Document::load_mem_with_options(&bytes, LoadOptions::with_password("tulip-7")).unwrap();
    assert_eq!(opened.get_pages().len(), 2);
}

#[test]
fn an_empty_password_is_refused_and_nothing_unprotected_is_written() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 5).unwrap();
    let document = lease(&engine, dir.path());
    let out = dir.path().join("open.pdf");
    let refused = engine.export_pdf(
        engine.new_ticket(),
        document,
        out.to_string_lossy().into_owned(),
        ScanPdfOptions {
            paper: "a4".into(),
            target_bytes: None,
            password: Some(String::new()),
            watermark: None,
            text_layer: false,
            markings: true,
        },
    );
    assert_eq!(failure_code(refused), "scan.export.bad_password");
    assert!(!out.exists());
}

#[test]
fn a_size_limit_counts_the_encrypted_file() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 5).unwrap();
    let document = crate::compress::photo_document(&engine, dir.path(), 1);
    let export = |name: &str, target: Option<u64>, password: Option<String>| {
        engine
            .export_pdf(
                engine.new_ticket(),
                document.clone(),
                dir.path().join(name).to_string_lossy().into_owned(),
                ScanPdfOptions {
                    paper: "a4".into(),
                    target_bytes: target,
                    password,
                    watermark: None,
                    text_layer: false,
                    markings: true,
                },
            )
            .unwrap()
    };
    let plain = export("plain.pdf", None, None);
    let locked = export("locked.pdf", Some(plain.byte_size), Some("tulip-7".into()));
    assert!(locked.byte_size > plain.byte_size);
    assert!(locked.over_target);
    assert_eq!(
        fs::metadata(dir.path().join("locked.pdf")).unwrap().len(),
        locked.byte_size
    );
}
