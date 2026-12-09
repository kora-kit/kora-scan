use brick_scan_domain::api::types::ScanPdfOptions;
use std::path::Path;

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::types::ScanNewPage;
use brick_scan_domain::pdf::{A4_POINTS, LETTER_POINTS};
use lopdf::{Document, Object, ObjectId};

use crate::documents::{failure_code, import};
use crate::open;

struct Sheet {
    media: (f32, f32),
    image: (i64, i64),
    drawn: (f32, f32),
}

fn scan(engine: &ScanEngine, dir: &Path, pages: usize) -> String {
    let pages: Vec<ScanNewPage> = (0..pages).map(|n| import(engine, dir, &format!("p{n}"))).collect();
    engine.create_document(None, "Lease 2026".into(), pages).unwrap().id
}

fn export(engine: &ScanEngine, document: &str, paper: &str, destination: &Path) -> Result<u32, String> {
    let ticket = engine.new_ticket();
    engine
        .export_pdf(
            ticket,
            document.into(),
            destination.to_string_lossy().into_owned(),
            ScanPdfOptions {
                paper: paper.into(),
                target_bytes: None,
                password: None,
                watermark: None,
                text_layer: false,
                markings: true,
            },
        )
        .map(|file| file.page_count)
        .map_err(|failure| failure.code)
}

fn number(object: &Object) -> f32 {
    object.as_float().unwrap()
}

fn sheets(path: &Path) -> Vec<Sheet> {
    let pdf = Document::load(path).unwrap();
    pdf.get_pages()
        .values()
        .map(|&id: &ObjectId| {
            let page = pdf.get_dictionary(id).unwrap();
            let media = page.get(b"MediaBox").unwrap().as_array().unwrap();
            let images = pdf.get_page_images(id).unwrap();
            let content = String::from_utf8(pdf.get_page_content(id)).unwrap();
            let matrix: Vec<f32> = content
                .lines()
                .find(|line| line.ends_with(" cm"))
                .unwrap()
                .split_whitespace()
                .take(6)
                .map(|n| n.parse().unwrap())
                .collect();
            image::load_from_memory(images[0].content).unwrap();
            Sheet {
                media: (number(&media[2]), number(&media[3])),
                image: (images[0].width, images[0].height),
                drawn: (matrix[0], matrix[3]),
            }
        })
        .collect()
}

fn ratio((w, h): (f32, f32)) -> f32 {
    w / h
}

#[test]
fn a_fit_to_image_export_has_one_page_per_page_shaped_like_its_image() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let document = scan(&engine, dir.path(), 3);
    let second = engine.get_document(document.clone()).unwrap().pages[1].id.clone();
    engine.rotate_page(second, 1).unwrap();
    let out = dir.path().join("lease.pdf");
    assert_eq!(export(&engine, &document, "fit_image", &out), Ok(3));
    let sheets = sheets(&out);
    assert_eq!(sheets.len(), 3);
    for sheet in &sheets {
        let image = (sheet.image.0 as f32, sheet.image.1 as f32);
        assert!((ratio(sheet.media) - ratio(image)).abs() < 0.01);
    }
    assert!(sheets[0].media.1 > sheets[0].media.0);
    assert!(sheets[1].media.0 > sheets[1].media.1);
}

#[test]
fn paper_exports_are_that_paper_size_with_images_unstretched() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let document = scan(&engine, dir.path(), 2);
    for (paper, size) in [("a4", A4_POINTS), ("letter", LETTER_POINTS)] {
        let out = dir.path().join(format!("{paper}.pdf"));
        export(&engine, &document, paper, &out).unwrap();
        for sheet in sheets(&out) {
            assert!((sheet.media.0 - size.0).abs() < 0.5 && (sheet.media.1 - size.1).abs() < 0.5);
            let image = (sheet.image.0 as f32, sheet.image.1 as f32);
            assert!((ratio(sheet.drawn) - ratio(image)).abs() < 0.01);
            assert!(sheet.drawn.0 <= size.0 && sheet.drawn.1 <= size.1);
        }
    }
}

#[test]
fn an_export_names_only_its_title_and_producer() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let document = scan(&engine, dir.path(), 1);
    let out = dir.path().join("lease.pdf");
    export(&engine, &document, "a4", &out).unwrap();
    let pdf = Document::load(&out).unwrap();
    let info_id = pdf.trailer.get(b"Info").unwrap().as_reference().unwrap();
    let info = pdf.get_dictionary(info_id).unwrap();
    let keys: Vec<&[u8]> = info.iter().map(|(key, _)| key.as_slice()).collect();
    assert_eq!(keys, [b"Title".as_slice(), b"Producer".as_slice()]);
    assert_eq!(info.get(b"Title").unwrap().as_str().unwrap(), b"Lease 2026");
    assert!(
        info.get(b"Producer")
            .unwrap()
            .as_str()
            .unwrap()
            .starts_with(b"Brick Scan ")
    );
}

#[test]
fn a_cancelled_export_leaves_no_file() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let document = scan(&engine, dir.path(), 2);
    let out = dir.path().join("lease.pdf");
    let ticket = engine.new_ticket();
    assert!(engine.cancel_ticket(ticket));
    let result = engine.export_pdf(
        ticket,
        document,
        out.to_string_lossy().into_owned(),
        ScanPdfOptions {
            paper: "a4".into(),
            target_bytes: None,
            password: None,
            watermark: None,
            text_layer: false,
            markings: true,
        },
    );
    assert_eq!(failure_code(result), "command.cancelled");
    let left: Vec<_> = std::fs::read_dir(dir.path())
        .unwrap()
        .map(|entry| entry.unwrap().file_name().to_string_lossy().into_owned())
        .filter(|name| name.starts_with("lease"))
        .collect();
    assert!(left.is_empty(), "{left:?}");
}

#[test]
fn an_export_never_overwrites_an_existing_file() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let document = scan(&engine, dir.path(), 1);
    let out = dir.path().join("lease.pdf");
    std::fs::write(&out, b"keep me").unwrap();
    assert_eq!(
        export(&engine, &document, "a4", &out),
        Err("scan.export.write_failed".into())
    );
    assert_eq!(std::fs::read(&out).unwrap(), b"keep me");
}

#[test]
fn an_unknown_paper_or_document_is_refused() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let document = scan(&engine, dir.path(), 1);
    let out = dir.path().join("x.pdf");
    assert_eq!(
        export(&engine, &document, "a3", &out),
        Err("scan.pdf.unknown_paper".into())
    );
    assert_eq!(
        export(&engine, "nope", "a4", &out),
        Err("scan.document.not_found".into())
    );
    assert!(!out.exists());
}

fn export_images(
    engine: &ScanEngine,
    document: &str,
    pages: Option<Vec<String>>,
    format: &str,
    folder: &Path,
) -> Result<Vec<String>, String> {
    engine
        .export_images(
            engine.new_ticket(),
            document.into(),
            pages,
            format.into(),
            folder.to_string_lossy().into_owned(),
            "Lease".into(),
        )
        .map_err(|failure| failure.code)
}

fn names(folder: &Path) -> Vec<String> {
    let mut names: Vec<String> = std::fs::read_dir(folder)
        .unwrap()
        .map(|entry| entry.unwrap().file_name().to_string_lossy().into_owned())
        .collect();
    names.sort();
    names
}

#[test]
fn image_export_writes_one_readable_file_per_chosen_page_in_page_order() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let document = scan(&engine, dir.path(), 3);
    let ids: Vec<String> = engine
        .get_document(document.clone())
        .unwrap()
        .pages
        .into_iter()
        .map(|p| p.id)
        .collect();
    let all = tempfile::tempdir().unwrap();
    let written = export_images(&engine, &document, None, "png", all.path()).unwrap();
    assert_eq!(names(all.path()), ["Lease 1.png", "Lease 2.png", "Lease 3.png"]);
    for path in &written {
        assert_eq!(
            image::ImageFormat::from_path(path).unwrap(),
            image::guess_format(&std::fs::read(path).unwrap()).unwrap()
        );
    }
    let some = tempfile::tempdir().unwrap();
    let chosen = Some(vec![ids[2].clone(), ids[0].clone()]);
    export_images(&engine, &document, chosen, "jpeg", some.path()).unwrap();
    assert_eq!(names(some.path()), ["Lease 1.jpg", "Lease 2.jpg"]);
    let first = image::open(some.path().join("Lease 1.jpg")).unwrap();
    assert_eq!(
        image::guess_format(&std::fs::read(some.path().join("Lease 1.jpg")).unwrap()).unwrap(),
        image::ImageFormat::Jpeg
    );
    assert!(first.width() > 0);
}

#[test]
fn a_refused_or_cancelled_image_export_leaves_the_folder_empty() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let document = scan(&engine, dir.path(), 2);
    let out = tempfile::tempdir().unwrap();
    let unknown = Some(vec!["nope".to_owned()]);
    assert_eq!(
        export_images(&engine, &document, unknown, "png", out.path()),
        Err("scan.page.not_found".into())
    );
    assert_eq!(
        export_images(&engine, &document, None, "gif", out.path()),
        Err("scan.export.unknown_image_format".into())
    );
    let ticket = engine.new_ticket();
    engine.cancel_ticket(ticket);
    let cancelled = engine.export_images(
        ticket,
        document,
        None,
        "png".into(),
        out.path().to_string_lossy().into_owned(),
        "Lease".into(),
    );
    assert_eq!(failure_code(cancelled), "command.cancelled");
    assert!(names(out.path()).is_empty());
}

#[test]
fn image_export_refuses_a_folder_that_is_not_empty() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let document = scan(&engine, dir.path(), 1);
    let out = tempfile::tempdir().unwrap();
    std::fs::write(out.path().join("Lease 1.png"), b"keep me").unwrap();
    assert_eq!(
        export_images(&engine, &document, None, "png", out.path()),
        Err("scan.export.write_failed".into())
    );
    assert_eq!(std::fs::read(out.path().join("Lease 1.png")).unwrap(), b"keep me");
}

#[test]
fn a_page_with_a_size_preset_exports_at_that_physical_size_and_proportion() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let document = scan(&engine, dir.path(), 2);
    let pages = engine.get_document(document.clone()).unwrap().pages;
    engine.set_page_size(pages[0].id.clone(), Some("id_1".into())).unwrap();
    let out = dir.path().join("card.pdf");
    export(&engine, &document, "fit_image", &out).unwrap();
    let sheets = sheets(&out);
    let card = &sheets[0];
    let (long, short) = (card.media.0.max(card.media.1), card.media.0.min(card.media.1));
    assert!(
        (long - 242.65).abs() < 0.5 && (short - 153.0).abs() < 0.5,
        "{:?}",
        card.media
    );
    assert!((ratio(card.media) - ratio((card.image.0 as f32, card.image.1 as f32))).abs() < 0.01);
    assert!((sheets[1].media.0.max(sheets[1].media.1) - A4_POINTS.1).abs() < 0.5);
}
