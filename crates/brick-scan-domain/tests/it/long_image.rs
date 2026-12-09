use std::path::Path;

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::types::{ScanLongImage, ScanLongImageOptions, ScanNewPage};

use crate::documents::import;
use crate::open;

fn scan(engine: &ScanEngine, dir: &Path, pages: usize) -> String {
    let pages: Vec<ScanNewPage> = (0..pages).map(|n| import(engine, dir, &format!("p{n}"))).collect();
    engine.create_document(None, "Lease".into(), pages).unwrap().id
}

fn long_image(
    engine: &ScanEngine,
    document: &str,
    page_ids: Option<Vec<String>>,
    gap: bool,
    width: u32,
    folder: &Path,
) -> Result<ScanLongImage, String> {
    engine
        .export_long_image(
            engine.new_ticket(),
            document.into(),
            ScanLongImageOptions { page_ids, gap, width },
            folder.to_string_lossy().into_owned(),
            "Lease".into(),
        )
        .map_err(|failure| failure.code)
}

fn page_ids(engine: &ScanEngine, document: &str) -> Vec<String> {
    engine
        .get_document(document.into())
        .unwrap()
        .pages
        .into_iter()
        .map(|page| page.id)
        .collect()
}

#[test]
fn a_long_picture_is_one_readable_file_as_tall_as_its_pages_together() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let document = scan(&engine, dir.path(), 3);
    let ids = page_ids(&engine, &document);
    let one = tempfile::tempdir().unwrap();
    let single = long_image(&engine, &document, Some(vec![ids[0].clone()]), false, 600, one.path()).unwrap();
    let all = tempfile::tempdir().unwrap();
    let whole = long_image(&engine, &document, None, false, 600, all.path()).unwrap();
    assert_eq!((whole.page_count, whole.width), (3, 600));
    assert_eq!(whole.height, single.height * 3);
    let opened = image::open(&whole.path).unwrap();
    assert_eq!((opened.width(), opened.height()), (whole.width, whole.height));
    assert_eq!(std::fs::read_dir(all.path()).unwrap().count(), 1);
    let spaced = tempfile::tempdir().unwrap();
    let gapped = long_image(&engine, &document, None, true, 600, spaced.path()).unwrap();
    assert!(gapped.height > whole.height);
    assert_eq!(engine.get_document(document).unwrap().pages.len(), 3);
}

#[test]
fn a_long_picture_over_the_height_limit_is_refused_and_writes_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let document = scan(&engine, dir.path(), 12);
    let ids = page_ids(&engine, &document);
    let out = tempfile::tempdir().unwrap();
    assert_eq!(
        long_image(&engine, &document, None, true, 1440, out.path()).err(),
        Some("scan.export.too_tall".into())
    );
    assert_eq!(std::fs::read_dir(out.path()).unwrap().count(), 0);
    let fewer = Some(ids[..2].to_vec());
    let made = long_image(&engine, &document, fewer, true, 1440, out.path()).unwrap();
    assert_eq!(made.page_count, 2);
    let narrow = tempfile::tempdir().unwrap();
    assert!(long_image(&engine, &document, None, true, 480, narrow.path()).is_ok());
}

#[test]
fn a_long_picture_of_unknown_pages_or_documents_is_refused() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let document = scan(&engine, dir.path(), 1);
    let out = tempfile::tempdir().unwrap();
    assert_eq!(
        long_image(&engine, "nope", None, false, 600, out.path()).err(),
        Some("scan.document.not_found".into())
    );
    assert_eq!(
        long_image(&engine, &document, Some(vec!["nope".into()]), false, 600, out.path()).err(),
        Some("scan.page.not_found".into())
    );
    assert_eq!(
        long_image(&engine, &document, Some(Vec::new()), false, 600, out.path()).err(),
        Some("scan.document.no_pages".into())
    );
    assert!(long_image(&engine, &document, None, false, 100, out.path()).is_err());
    assert_eq!(std::fs::read_dir(out.path()).unwrap().count(), 0);
}
