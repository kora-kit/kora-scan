use brick_scan_domain::api::types::ScanNewPage;
use lopdf::Document;

use crate::documents::{failure_code, import, stored_files};
use crate::open;

#[test]
fn a_print_file_waits_encrypted_and_is_gone_once_taken() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 8).unwrap();
    let pages: Vec<ScanNewPage> = (0..2).map(|n| import(&engine, dir.path(), &format!("p{n}"))).collect();
    let document = engine.create_document(None, "Lease".into(), pages).unwrap().id;
    let before = stored_files(&dir);
    let file = engine
        .prepare_print(engine.new_ticket(), document.clone(), "a4".into())
        .unwrap();
    assert_eq!(file.page_count, 2);
    let waiting = stored_files(&dir);
    assert_eq!(waiting.len(), before.len() + 1);
    assert!(
        waiting
            .iter()
            .all(|bytes| !bytes.windows(5).any(|window| window == b"%PDF-"))
    );
    let bytes = engine.take_print(file.file_id.clone()).unwrap();
    assert_eq!(u64::try_from(bytes.len()).unwrap(), file.byte_size);
    assert_eq!(Document::load_mem(&bytes).unwrap().get_pages().len(), 2);
    assert_eq!(stored_files(&dir), before);
    assert_eq!(
        failure_code(engine.take_print(file.file_id)),
        "scan.print.file_not_found"
    );
    assert_eq!(engine.get_document(document).unwrap().pages.len(), 2);
}

#[test]
fn a_print_file_nobody_took_is_swept_and_stored_files_cannot_be_taken() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 8).unwrap();
    let page = import(&engine, dir.path(), "p");
    let original = page.file_id.clone();
    let document = engine.create_document(None, "Lease".into(), vec![page]).unwrap().id;
    let before = stored_files(&dir);
    engine
        .prepare_print(engine.new_ticket(), document.clone(), "letter".into())
        .unwrap();
    assert_eq!(failure_code(engine.take_print(original)), "scan.print.file_not_found");
    drop(engine);
    let engine = open(&dir, 8).unwrap();
    assert_eq!(stored_files(&dir), before);
    assert_eq!(
        failure_code(engine.prepare_print(engine.new_ticket(), "nope".into(), "a4".into())),
        "scan.document.not_found"
    );
}
