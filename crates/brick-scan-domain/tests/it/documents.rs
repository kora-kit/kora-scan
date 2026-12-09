use std::fs;
use std::path::{Path, PathBuf};

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::types::{ScanCorners, ScanNewPage};
use image::{Rgb, RgbImage};

use crate::open;

pub fn page_png(dir: &Path, name: &str, shade: u8) -> PathBuf {
    let image = RgbImage::from_fn(120, 160, |x, y| {
        let on_page = (20..100).contains(&x) && (20..140).contains(&y);
        Rgb(if on_page { [235, 233, 228] } else { [60, 60, shade] })
    });
    let path = dir.join(format!("{name}.png"));
    image.save(&path).unwrap();
    path
}

pub fn import(engine: &ScanEngine, dir: &Path, name: &str) -> ScanNewPage {
    let imported = engine
        .import_image(page_png(dir, name, 70).to_string_lossy().into_owned())
        .unwrap();
    ScanNewPage {
        file_id: imported.file_id,
        corners: imported.detected,
        look: "clean_colour".into(),
        quarter_turns: 0,
    }
}

pub fn stored_files(dir: &tempfile::TempDir) -> Vec<Vec<u8>> {
    let mut files = fs::read_dir(dir.path().join("scan-files"))
        .unwrap()
        .map(|entry| fs::read(entry.unwrap().path()).unwrap())
        .collect::<Vec<_>>();
    files.sort();
    files
}

pub fn failure_code<T>(result: Result<T, brick_scan_domain::api::types::ScanFailure>) -> String {
    result.err().unwrap().code
}

#[test]
fn a_created_document_keeps_its_pages_in_order_across_reopening() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let pages: Vec<ScanNewPage> = ["a", "b", "c"].iter().map(|n| import(&engine, dir.path(), n)).collect();
    assert!(pages[0].corners.is_some());
    let files: Vec<String> = pages.iter().map(|p| p.file_id.clone()).collect();
    let document = engine.create_document(None, " Lease ".into(), pages).unwrap();
    assert_eq!((document.title.as_str(), document.page_count), ("Lease", 3));
    drop(engine);
    let detail = open(&dir, 1).unwrap().get_document(document.id.clone()).unwrap();
    assert_eq!(detail.pages.len(), 3);
    assert!(detail.pages.windows(2).all(|w| w[0].position < w[1].position));
    assert!(
        detail
            .pages
            .iter()
            .all(|p| (p.width, p.height) == (120, 160) && p.look == "clean_colour")
    );
    assert_eq!(stored_files(&dir).len(), files.len());
}

#[test]
fn stored_originals_are_encrypted_on_disk() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = import(&engine, dir.path(), "a");
    engine.create_document(None, "Lease".into(), vec![page]).unwrap();
    for bytes in stored_files(&dir) {
        assert!(!bytes.windows(4).any(|w| w == b"IHDR"));
    }
}

#[test]
fn unreadable_unsupported_and_oversized_files_are_refused_and_nothing_is_stored() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let text = dir.path().join("notes.txt");
    fs::write(&text, b"just some words").unwrap();
    let huge = dir.path().join("huge.png");
    let mut bytes = fs::read(page_png(dir.path(), "seed", 1)).unwrap();
    bytes.resize(50_000_001, 0);
    fs::write(&huge, bytes).unwrap();
    let path = |p: &Path| p.to_string_lossy().into_owned();
    assert_eq!(
        failure_code(engine.import_image(path(&dir.path().join("missing.png")))),
        "scan.image.not_found"
    );
    assert_eq!(failure_code(engine.import_image(path(&text))), "scan.image.unsupported");
    assert_eq!(
        failure_code(engine.import_image(path(&huge))),
        "scan.image.file_too_large"
    );
    assert!(stored_files(&dir).is_empty());
}

#[test]
fn invalid_documents_are_refused_and_their_images_stay_usable() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = import(&engine, dir.path(), "a");
    let outside = ScanNewPage {
        corners: Some(ScanCorners {
            top_left_x: -5.0,
            top_left_y: 0.0,
            top_right_x: 100.0,
            top_right_y: 0.0,
            bottom_right_x: 100.0,
            bottom_right_y: 150.0,
            bottom_left_x: 0.0,
            bottom_left_y: 150.0,
        }),
        ..page.clone()
    };
    let unknown = ScanNewPage {
        file_id: "0190f0f0-0000-7000-8000-000000000000".into(),
        ..page.clone()
    };
    let cases = [
        (None, " ", vec![page.clone()], "scan.document.invalid_title"),
        (None, "Lease", vec![], "scan.document.no_pages"),
        (None, "Lease", vec![unknown], "scan.image.not_found"),
        (None, "Lease", vec![page.clone(), page.clone()], "scan.image.not_found"),
        (None, "Lease", vec![outside], "scan.page.invalid_corners"),
        (
            Some("nowhere".to_owned()),
            "Lease",
            vec![page.clone()],
            "scan.folder.not_found",
        ),
    ];
    for (folder, title, pages, code) in cases {
        assert_eq!(failure_code(engine.create_document(folder, title.into(), pages)), code);
    }
    assert!(engine.list_documents(None).unwrap().is_empty());
    engine.create_document(None, "Lease".into(), vec![page]).unwrap();
}

#[test]
fn a_document_over_the_page_limit_is_refused() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = import(&engine, dir.path(), "a");
    let pages = (0..=200)
        .map(|i| {
            if i == 0 {
                page.clone()
            } else {
                import(&engine, dir.path(), &format!("p{i}"))
            }
        })
        .collect::<Vec<_>>();
    let mut within = pages.clone();
    within.pop();
    assert_eq!(
        failure_code(engine.create_document(None, "Big".into(), pages)),
        "scan.document.too_many_pages"
    );
    assert_eq!(
        engine.create_document(None, "Big".into(), within).unwrap().page_count,
        200
    );
}

#[test]
fn documents_are_listed_only_where_they_are_filed() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let folder = engine.create_folder("Taxes".into()).unwrap();
    let filed = engine
        .create_document(
            Some(folder.id.clone()),
            "Return".into(),
            vec![import(&engine, dir.path(), "a")],
        )
        .unwrap();
    let loose = engine
        .create_document(None, "Receipt".into(), vec![import(&engine, dir.path(), "b")])
        .unwrap();
    let ids = |folder: Option<String>| -> Vec<String> {
        engine
            .list_documents(folder)
            .unwrap()
            .into_iter()
            .map(|d| d.id)
            .collect()
    };
    assert_eq!(ids(Some(folder.id.clone())), [filed.id]);
    assert_eq!(ids(None), [loose.id]);
    assert_eq!(
        failure_code(engine.list_documents(Some("nowhere".into()))),
        "scan.folder.not_found"
    );
}

#[test]
fn renaming_and_moving_persist_and_missing_targets_change_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let folder = engine.create_folder("Taxes".into()).unwrap();
    let document = engine
        .create_document(None, "Return".into(), vec![import(&engine, dir.path(), "a")])
        .unwrap();
    engine
        .rename_document(document.id.clone(), "Return 2026".into())
        .unwrap();
    engine
        .move_document(document.id.clone(), Some(folder.id.clone()))
        .unwrap();
    assert_eq!(
        failure_code(engine.move_document(document.id.clone(), Some("nowhere".into()))),
        "scan.folder.not_found"
    );
    assert_eq!(
        failure_code(engine.rename_document(document.id.clone(), "".into())),
        "scan.document.invalid_title"
    );
    assert_eq!(
        failure_code(engine.rename_document("nope".into(), "X".into())),
        "scan.document.not_found"
    );
    drop(engine);
    let listed = open(&dir, 1).unwrap().list_documents(Some(folder.id)).unwrap();
    assert_eq!(listed.len(), 1);
    assert_eq!(listed[0].title, "Return 2026");
}

#[test]
fn a_deleted_document_is_hidden_and_its_files_stay_until_removed_for_good() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let gone = engine
        .create_document(
            None,
            "Old".into(),
            vec![import(&engine, dir.path(), "a"), import(&engine, dir.path(), "b")],
        )
        .unwrap();
    let kept = engine
        .create_document(None, "New".into(), vec![import(&engine, dir.path(), "c")])
        .unwrap();
    engine.delete_document(gone.id.clone()).unwrap();
    assert_eq!(stored_files(&dir).len(), 3);
    assert_eq!(
        failure_code(engine.get_document(gone.id.clone())),
        "scan.document.not_found"
    );
    assert_eq!(
        failure_code(engine.delete_document(gone.id.clone())),
        "scan.document.not_found"
    );
    assert_eq!(engine.list_documents(None).unwrap().len(), 1);
    assert_eq!(engine.purge_deleted(Some(gone.id)).unwrap(), 1);
    assert_eq!(stored_files(&dir).len(), 1);
    assert_eq!(engine.get_document(kept.id).unwrap().pages.len(), 1);
}

#[test]
fn deleting_a_folder_moves_its_documents_out_or_deletes_them_as_chosen() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let keep = engine.create_folder("Keep".into()).unwrap();
    let drop_all = engine.create_folder("Drop".into()).unwrap();
    let moved = engine
        .create_document(
            Some(keep.id.clone()),
            "Moved".into(),
            vec![import(&engine, dir.path(), "a")],
        )
        .unwrap();
    let gone = engine
        .create_document(
            Some(drop_all.id.clone()),
            "Gone".into(),
            vec![import(&engine, dir.path(), "b")],
        )
        .unwrap();
    engine.delete_folder(keep.id, false).unwrap();
    engine.delete_folder(drop_all.id, true).unwrap();
    let root: Vec<String> = engine.list_documents(None).unwrap().into_iter().map(|d| d.id).collect();
    assert_eq!(root, [moved.id]);
    let deleted: Vec<String> = engine
        .list_deleted()
        .unwrap()
        .into_iter()
        .map(|d| d.document.id)
        .collect();
    assert_eq!(deleted, [gone.id]);
    assert!(engine.list_folders().unwrap().is_empty());
}

#[test]
fn images_never_placed_in_a_document_are_removed_at_next_open() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let abandoned = import(&engine, dir.path(), "a");
    let kept = import(&engine, dir.path(), "b");
    engine.create_document(None, "Kept".into(), vec![kept]).unwrap();
    assert_eq!(stored_files(&dir).len(), 2);
    drop(engine);
    let reopened = open(&dir, 1).unwrap();
    assert_eq!(stored_files(&dir).len(), 1);
    assert_eq!(
        failure_code(reopened.create_document(None, "Late".into(), vec![abandoned])),
        "scan.image.not_found"
    );
}
