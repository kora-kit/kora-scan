use brick_scan_domain::api::types::ScanPdfOptions;
use std::fs;
use std::path::{Path, PathBuf};

use brick_scan_domain::MAX_PDF_PAGES;
use brick_scan_domain::api::types::{ScanCorners, ScanPlacement, ScanSplitPart};
use lopdf::encryption::{EncryptionState, EncryptionVersion};
use lopdf::{Document, Object, Permissions, StringFormat};
use pdf_writer::{Content, Finish, Pdf, Rect, Ref};

use crate::documents::{failure_code, stored_files};
use crate::open;

pub fn pdf_bytes(pages: usize) -> Vec<u8> {
    let mut pdf = Pdf::new();
    let tree = Ref::new(2);
    let ids: Vec<Ref> = (0..pages).map(|i| Ref::new(10 + 2 * i as i32)).collect();
    pdf.catalog(Ref::new(1)).pages(tree);
    pdf.pages(tree).kids(ids.iter().copied()).count(pages as i32);
    for (i, id) in ids.iter().enumerate() {
        let content = Ref::new(11 + 2 * i as i32);
        pdf.page(*id)
            .media_box(Rect::new(0.0, 0.0, 600.0, 300.0))
            .parent(tree)
            .contents(content)
            .finish();
        let mut drawing = Content::new();
        drawing
            .set_fill_rgb(0.0, 0.0, 1.0)
            .rect(0.0, 0.0, 300.0, 300.0)
            .fill_nonzero();
        pdf.stream(content, &drawing.finish());
    }
    pdf.finish()
}

pub fn write(dir: &Path, name: &str, bytes: &[u8]) -> String {
    let path: PathBuf = dir.join(name);
    fs::write(&path, bytes).unwrap();
    path.to_string_lossy().into_owned()
}

fn protected(bytes: &[u8]) -> Vec<u8> {
    let mut document = Document::load_mem(bytes).unwrap();
    let id = Object::String(b"fixture".to_vec(), StringFormat::Hexadecimal);
    document.trailer.set("ID", Object::Array(vec![id.clone(), id]));
    let state = EncryptionState::try_from(EncryptionVersion::V2 {
        document: &document,
        owner_password: "owner",
        user_password: "",
        key_length: 128,
        permissions: Permissions::default(),
    })
    .unwrap();
    document.encrypt(&state).unwrap();
    let mut out = Vec::new();
    document.save_to(&mut out).unwrap();
    out
}

#[test]
fn an_imported_pdf_becomes_one_document_whose_pages_show_its_content() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let path = write(dir.path(), "in.pdf", &pdf_bytes(2));
    let document = engine.import_pdf(path, None, "Lease".into()).unwrap();
    assert!(document.imported_pdf);
    let detail = engine.get_document(document.id).unwrap();
    assert_eq!(detail.pages.len(), 2);
    let page = &detail.pages[1];
    assert!(page.from_pdf);
    assert_eq!(page.width, 2 * page.height);
    let jpeg = engine.render_page(page.id.clone(), 400).unwrap();
    let image = image::load_from_memory(&jpeg).unwrap().to_rgb8();
    assert_eq!((image.width(), image.height()), (400, 200));
    let left = image.get_pixel(50, 100).0;
    let right = image.get_pixel(350, 100).0;
    assert!(left[2] > 200 && left[0] < 60, "{left:?}");
    assert!(right.iter().all(|c| *c > 230), "{right:?}");
}

#[test]
fn the_received_pdf_is_kept_only_in_encrypted_storage() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let bytes = pdf_bytes(1);
    let path = write(dir.path(), "in.pdf", &bytes);
    engine.import_pdf(path.clone(), None, "Lease".into()).unwrap();
    fs::remove_file(path).unwrap();
    let stored = stored_files(&dir);
    assert_eq!(stored.len(), 1);
    assert!(!stored[0].windows(5).any(|w| w == b"%PDF-"));
}

#[test]
fn imported_pages_keep_their_content_and_refuse_corners_and_looks() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let path = write(dir.path(), "in.pdf", &pdf_bytes(1));
    let document = engine.import_pdf(path, None, "Lease".into()).unwrap();
    let page = engine.get_document(document.id).unwrap().pages.remove(0);
    let corners = ScanCorners {
        top_left_x: 1.0,
        top_left_y: 1.0,
        top_right_x: 100.0,
        top_right_y: 1.0,
        bottom_right_x: 100.0,
        bottom_right_y: 100.0,
        bottom_left_x: 1.0,
        bottom_left_y: 100.0,
    };
    assert_eq!(
        failure_code(engine.set_corners(page.id.clone(), Some(corners))),
        "scan.page.imported_pdf"
    );
    assert_eq!(
        failure_code(engine.set_look(page.id.clone(), "greyscale".into())),
        "scan.page.imported_pdf"
    );
    assert_eq!(engine.rotate_page(page.id, 1).unwrap().quarter_turns, 1);
}

#[test]
fn each_unreadable_pdf_is_refused_with_its_reason_and_stores_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let whole = pdf_bytes(1);
    let cases = [
        ("note.pdf", b"just some text".to_vec(), "scan.pdf.unsupported"),
        ("cut.pdf", whole[..20].to_vec(), "scan.pdf.damaged"),
        ("locked.pdf", protected(&whole), "scan.pdf.protected"),
        ("long.pdf", pdf_bytes(MAX_PDF_PAGES + 1), "scan.pdf.too_many_pages"),
    ];
    for (name, bytes, code) in cases {
        let path = write(dir.path(), name, &bytes);
        assert_eq!(failure_code(engine.import_pdf(path, None, "x".into())), code, "{name}");
    }
    assert!(engine.list_documents(None).unwrap().is_empty());
    assert!(stored_files(&dir).is_empty());
}

#[test]
fn exporting_an_imported_pdf_copies_its_pages_with_the_users_edits() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let path = write(dir.path(), "in.pdf", &pdf_bytes(3));
    let document = engine.import_pdf(path, None, "Lease".into()).unwrap();
    let pages = engine.get_document(document.id.clone()).unwrap().pages;
    engine.delete_page(document.id.clone(), pages[0].id.clone()).unwrap();
    engine.rotate_page(pages[2].id.clone(), 1).unwrap();
    let out = dir.path().join("out.pdf");
    let file = engine
        .export_pdf(
            engine.new_ticket(),
            document.id,
            out.to_string_lossy().into_owned(),
            ScanPdfOptions {
                paper: "a4".into(),
                target_bytes: None,
                password: None,
                watermark: None,
                text_layer: false,
                markings: true,
            },
        )
        .unwrap();
    assert_eq!(file.page_count, 2);
    let exported = Document::load_mem(&fs::read(out).unwrap()).unwrap();
    let rotations: Vec<i64> = exported
        .get_pages()
        .values()
        .map(|id| {
            exported
                .get_dictionary(*id)
                .unwrap()
                .get(b"Rotate")
                .map_or(0, |r| r.as_i64().unwrap())
        })
        .collect();
    assert_eq!(rotations, [0, 90]);
    assert!(!exported.objects.values().any(|object| {
        object.as_stream().is_ok_and(|s| {
            s.dict
                .get(b"Subtype")
                .is_ok_and(|k| k.as_name().is_ok_and(|n| n == b"Image"))
        })
    }));
}

#[test]
fn a_scan_merged_with_an_imported_pdf_keeps_every_page_and_both_sources() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let scanned = engine
        .create_document(
            None,
            "Receipt".into(),
            vec![crate::documents::import(&engine, dir.path(), "a")],
        )
        .unwrap();
    let path = write(dir.path(), "in.pdf", &pdf_bytes(2));
    let imported = engine.import_pdf(path, None, "Lease".into()).unwrap();
    let merged = engine
        .merge_documents(
            engine.new_ticket(),
            vec![scanned.id.clone(), imported.id.clone()],
            None,
            "Both".into(),
        )
        .unwrap();
    assert!(merged.imported_pdf);
    let pages = engine.get_document(merged.id).unwrap().pages;
    assert_eq!(pages.len(), 3);
    assert!(pages.iter().all(|page| page.from_pdf));
    let last = engine.render_page(pages[2].id.clone(), 200).unwrap();
    let image = image::load_from_memory(&last).unwrap().to_rgb8();
    let left = image.get_pixel(20, image.height() / 2).0;
    assert!(left[2] > 200 && left[0] < 60, "{left:?}");
    assert_eq!(engine.get_document(scanned.id).unwrap().pages.len(), 1);
    assert_eq!(engine.get_document(imported.id).unwrap().pages.len(), 2);
}

#[test]
fn an_imported_pdf_splits_into_new_pdfs_by_range() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let path = write(dir.path(), "in.pdf", &pdf_bytes(3));
    let imported = engine.import_pdf(path, None, "Lease".into()).unwrap();
    let parts = engine
        .split_document(
            engine.new_ticket(),
            imported.id.clone(),
            vec![
                ScanSplitPart {
                    first: 1,
                    last: 1,
                    title: "Cover".into(),
                },
                ScanSplitPart {
                    first: 2,
                    last: 3,
                    title: "Body".into(),
                },
            ],
        )
        .unwrap();
    let counts: Vec<u32> = parts.iter().map(|part| part.page_count).collect();
    assert_eq!(counts, [1, 2]);
    assert!(parts.iter().all(|part| part.imported_pdf));
    assert_eq!(engine.get_document(imported.id).unwrap().pages.len(), 3);
}

#[test]
fn signing_an_imported_pdf_bakes_only_the_signed_page() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let path = write(dir.path(), "in.pdf", &pdf_bytes(2));
    let imported = engine.import_pdf(path, None, "Lease".into()).unwrap();
    let pages = engine.get_document(imported.id.clone()).unwrap().pages;
    let signed = engine
        .place_signatures(
            engine.new_ticket(),
            imported.id.clone(),
            vec![ScanPlacement {
                page_id: pages[1].id.clone(),
                signature_id: None,
                text: None,
                left: 0.6,
                top: 0.2,
                width: 0.3,
                turn: 0.0,
            }],
            Some(crate::signatures::scribble()),
            6.0,
            "Lease (signed)".into(),
        )
        .unwrap();
    assert!(signed.imported_pdf);
    assert_eq!(signed.page_count, 2);
    let out = dir.path().join("signed.pdf");
    engine
        .export_pdf(
            engine.new_ticket(),
            signed.id,
            out.to_string_lossy().into_owned(),
            ScanPdfOptions {
                paper: "a4".into(),
                target_bytes: None,
                password: None,
                watermark: None,
                text_layer: false,
                markings: true,
            },
        )
        .unwrap();
    let exported = Document::load_mem(&fs::read(out).unwrap()).unwrap();
    let images = exported
        .objects
        .values()
        .filter(|object| {
            object.as_stream().is_ok_and(|s| {
                s.dict
                    .get(b"Subtype")
                    .is_ok_and(|k| k.as_name().is_ok_and(|n| n == b"Image"))
            })
        })
        .count();
    assert_eq!(images, 1);
    assert_eq!(engine.get_document(imported.id).unwrap().pages.len(), 2);
}

#[test]
fn an_imported_pdf_travels_through_the_data_archive_with_its_edits() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let path = write(dir.path(), "in.pdf", &pdf_bytes(3));
    let imported = engine.import_pdf(path, None, "Lease".into()).unwrap();
    let pages = engine.get_document(imported.id.clone()).unwrap().pages;
    engine.delete_page(imported.id, pages[0].id.clone()).unwrap();
    engine.rotate_page(pages[1].id.clone(), 1).unwrap();
    let archive = dir.path().join("all.zip");
    engine
        .export_archive(engine.new_ticket(), None, true, archive.to_string_lossy().into_owned())
        .unwrap();

    let other = tempfile::tempdir().unwrap();
    let target = open(&other, 2).unwrap();
    let report = target
        .import_archive(target.new_ticket(), archive.to_string_lossy().into_owned())
        .unwrap();
    assert_eq!(report.documents, 1);
    assert!(report.refused.is_empty());
    let document = target.list_documents(None).unwrap().remove(0);
    assert!(document.imported_pdf);
    let restored = target.get_document(document.id).unwrap().pages;
    assert_eq!(restored.len(), 2);
    assert_eq!(restored[0].width, restored[0].height / 2);
    assert_eq!(restored[1].width, 2 * restored[1].height);
}
