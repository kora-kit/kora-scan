use std::fs;
use std::path::Path;
use std::thread;
use std::time::Duration;

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::types::{ScanCorners, ScanNewPage, ScanPdfOptions, ScanTextLine};
use brick_scan_imaging::render_text;
use image::{Rgb, RgbImage, imageops};

use crate::documents::{failure_code, stored_files};
use crate::open;

pub fn text_page(engine: &ScanEngine, dir: &Path, name: &str, lines: &[&str]) -> ScanNewPage {
    let mut page = RgbImage::from_pixel(1000, 1400, Rgb([255, 255, 255]));
    for (row, text) in lines.iter().enumerate() {
        let ink = render_text(text, 48).unwrap();
        let mut dark = RgbImage::from_pixel(ink.width(), ink.height(), Rgb([255, 255, 255]));
        for (x, y, pixel) in ink.enumerate_pixels() {
            let shade = 255 - pixel[3];
            dark.put_pixel(x, y, Rgb([shade, shade, shade]));
        }
        imageops::overlay(&mut page, &dark, 90, 150 + 140 * i64::try_from(row).unwrap());
    }
    let path = dir.join(format!("{name}.png"));
    page.save(&path).unwrap();
    let imported = engine.import_image(path.to_string_lossy().into_owned()).unwrap();
    ScanNewPage {
        file_id: imported.file_id,
        corners: None,
        look: "original".into(),
        quarter_turns: 0,
    }
}

pub fn recognised(engine: &ScanEngine, dir: &Path, title: &str, pages: &[&[&str]]) -> (String, Vec<String>) {
    let new: Vec<ScanNewPage> = pages
        .iter()
        .enumerate()
        .map(|(n, lines)| text_page(engine, dir, &format!("{title}{n}"), lines))
        .collect();
    let document = engine
        .create_document_with_default_title(None, title.into(), new)
        .unwrap()
        .id;
    let states = engine
        .recognise_text(engine.new_ticket(), document.clone(), vec![])
        .unwrap();
    assert!(states.iter().all(|page| page.state == "done"));
    (document, states.into_iter().map(|page| page.page_id).collect())
}

pub fn texts(lines: &[ScanTextLine]) -> Vec<&str> {
    lines.iter().map(|line| line.text.as_str()).collect()
}

pub fn states(engine: &ScanEngine, document: &str) -> Vec<String> {
    engine
        .text_status(document.into())
        .unwrap()
        .into_iter()
        .map(|page| page.state)
        .collect()
}

#[test]
fn a_scanned_page_waits_for_recognition_then_holds_its_words_where_they_are() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 5).unwrap();
    let page = text_page(&engine, dir.path(), "a", &["Invoice for Northwind", "Total due 148.50"]);
    let document = engine.create_document(None, "Scan".into(), vec![page]).unwrap().id;
    assert_eq!(engine.pending_text().unwrap(), std::slice::from_ref(&document));
    assert_eq!(states(&engine, &document), ["none"]);
    let page_id = engine.text_status(document.clone()).unwrap()[0].page_id.clone();
    assert_eq!(
        failure_code(engine.page_text(page_id.clone())),
        "scan.text.not_recognised"
    );

    let done = engine
        .recognise_text(engine.new_ticket(), document.clone(), vec!["fr".into()])
        .unwrap();
    assert_eq!(done[0].state, "done");
    assert!(engine.pending_text().unwrap().is_empty());
    let lines = engine.page_text(page_id).unwrap();
    assert_eq!(texts(&lines), ["Invoice for Northwind", "Total due 148.50"]);
    assert!(!lines[1].low_confidence);
    assert!((lines[1].x - 0.09).abs() < 0.03 && (lines[1].y - 290.0 / 1400.0).abs() < 0.03);
}

#[test]
fn recognised_words_are_only_ever_stored_encrypted() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 5).unwrap();
    recognised(&engine, dir.path(), "Scan", &[&["Zanzibar quarterly"]]);
    drop(engine);
    let mut stored = stored_files(&dir);
    for entry in fs::read_dir(dir.path()).unwrap() {
        let path = entry.unwrap().path();
        if path.is_file() && path.extension().is_none_or(|kind| kind != "png") {
            stored.push(fs::read(path).unwrap());
        }
    }
    assert!(stored.len() > 1);
    for bytes in stored {
        let lower = bytes.to_ascii_lowercase();
        assert!(!lower.windows(8).any(|window| window == b"zanzibar"));
    }
}

#[test]
fn stopping_keeps_finished_pages_and_resuming_reads_only_the_rest() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 5).unwrap();
    let pages: Vec<ScanNewPage> = (0..4)
        .map(|n| text_page(&engine, dir.path(), &format!("p{n}"), &[&format!("Chapter {n} begins")]))
        .collect();
    let document = engine.create_document(None, "Book".into(), pages).unwrap().id;
    let ticket = engine.new_ticket();
    let stopped = thread::scope(|scope| {
        let run = scope.spawn(|| engine.recognise_text(ticket, document.clone(), vec![]).unwrap());
        while engine
            .ticket_progress(ticket)
            .is_some_and(|progress| progress.done == 0)
        {
            thread::sleep(Duration::from_millis(5));
        }
        engine.cancel_ticket(ticket);
        run.join().unwrap()
    });
    assert_eq!(stopped[0].state, "done");
    assert_eq!(stopped[3].state, "stopped");
    let first = engine.page_text(stopped[0].page_id.clone()).unwrap();
    assert_eq!(texts(&first), ["Chapter 0 begins"]);
    assert!(engine.pending_text().unwrap().is_empty());

    let again = engine
        .recognise_text(engine.new_ticket(), document.clone(), vec![])
        .unwrap();
    assert_eq!(again[3].state, "stopped");
    let resumed = engine
        .resume_text(engine.new_ticket(), document.clone(), vec![])
        .unwrap();
    assert!(resumed.iter().all(|page| page.state == "done"));
    assert_eq!(
        texts(&engine.page_text(resumed[3].page_id.clone()).unwrap()),
        ["Chapter 3 begins"]
    );
    assert_eq!(
        texts(&engine.page_text(resumed[0].page_id.clone()).unwrap()),
        ["Chapter 0 begins"]
    );
}

#[test]
fn stopping_everything_marks_waiting_pages_and_a_retry_reads_one_page_again() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 5).unwrap();
    let (document, pages) = recognised(&engine, dir.path(), "Scan", &[&["First page"], &["Second page"]]);
    engine.retry_page_text(pages[1].clone()).unwrap();
    assert_eq!(states(&engine, &document), ["done", "none"]);
    assert_eq!(engine.pending_text().unwrap(), std::slice::from_ref(&document));
    let ticket = engine.new_ticket();
    engine.cancel_ticket(ticket);
    let stopped = engine.recognise_text(ticket, document.clone(), vec![]).unwrap();
    assert_eq!(stopped[1].state, "stopped");
    engine
        .resume_text(engine.new_ticket(), document.clone(), vec![])
        .unwrap();
    assert_eq!(states(&engine, &document), ["done", "done"]);
    assert_eq!(engine.stop_text(None).unwrap(), 0);
    assert_eq!(
        failure_code(engine.stop_text(Some("missing".into()))),
        "scan.document.not_found"
    );
    assert_eq!(
        failure_code(engine.retry_page_text("missing".into())),
        "scan.page.not_found"
    );
}

#[test]
fn a_turned_page_keeps_its_boxes_over_the_same_words() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 5).unwrap();
    let words = ["Turn me around", "Second line here"];
    let (_, pages) = recognised(&engine, dir.path(), "Upright", &[&words]);
    let upright = engine.page_text(pages[0].clone()).unwrap();

    let lying = image::open(dir.path().join("Upright0.png")).unwrap().rotate270();
    let path = dir.path().join("lying.png");
    lying.save(&path).unwrap();
    let file_id = engine
        .import_image(path.to_string_lossy().into_owned())
        .unwrap()
        .file_id;
    let page = ScanNewPage {
        file_id,
        corners: None,
        look: "original".into(),
        quarter_turns: 1,
    };
    let document = engine.create_document(None, "Lying".into(), vec![page]).unwrap().id;
    let stood = engine.recognise_text(engine.new_ticket(), document, vec![]).unwrap();
    let read = engine.page_text(stood[0].page_id.clone()).unwrap();
    assert_eq!(texts(&read), words);
    for (a, b) in upright.iter().zip(&read) {
        for (left, right) in [(a.x, b.x), (a.y, b.y), (a.width, b.width), (a.height, b.height)] {
            assert!((left - right).abs() < 0.03, "{left} {right}");
        }
    }

    engine.rotate_page(stood[0].page_id.clone(), 1).unwrap();
    let turned = engine.page_text(stood[0].page_id.clone()).unwrap();
    assert_eq!(texts(&turned), words);
    for (a, b) in upright.iter().zip(&turned) {
        assert!(b.height > b.width);
        assert!((b.x - (1.0 - a.y - a.height)).abs() < 0.03, "{} {}", a.y, b.x);
        assert!((b.y - a.x).abs() < 0.03, "{} {}", a.x, b.y);
    }
}

#[test]
fn new_corners_discard_the_text_and_unknown_languages_are_refused() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 5).unwrap();
    let (document, pages) = recognised(&engine, dir.path(), "Scan", &[&["Cropped away later"]]);
    let corners = ScanCorners {
        top_left_x: 10.0,
        top_left_y: 10.0,
        top_right_x: 900.0,
        top_right_y: 10.0,
        bottom_right_x: 900.0,
        bottom_right_y: 1300.0,
        bottom_left_x: 10.0,
        bottom_left_y: 1300.0,
    };
    engine.set_corners(pages[0].clone(), Some(corners)).unwrap();
    assert_eq!(states(&engine, &document), ["none"]);
    assert_eq!(engine.pending_text().unwrap(), std::slice::from_ref(&document));
    assert_eq!(
        failure_code(engine.recognise_text(engine.new_ticket(), document.clone(), vec!["ja".into()])),
        "scan.text.unsupported_language"
    );
    assert_eq!(states(&engine, &document), ["none"]);
    assert_eq!(
        failure_code(engine.recognise_text(engine.new_ticket(), "missing".into(), vec![])),
        "scan.document.not_found"
    );
}

#[test]
fn an_exported_pdf_carries_the_recognised_words_on_their_pages_unless_declined() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 5).unwrap();
    let (document, _) = recognised(
        &engine,
        dir.path(),
        "Scan",
        &[&["Élève reçu à Genève"], &["Second sheet total 148.50"]],
    );
    let unread = text_page(&engine, dir.path(), "unread", &["Never recognised"]);
    let other = engine.create_document(None, "Unread".into(), vec![unread]).unwrap().id;
    let export = |id: &str, name: &str, paper: &str, text_layer: bool| {
        let out = dir.path().join(name);
        let options = ScanPdfOptions {
            paper: paper.into(),
            target_bytes: None,
            password: None,
            watermark: Some("Copy".into()),
            text_layer,
            markings: true,
        };
        engine
            .export_pdf(
                engine.new_ticket(),
                id.into(),
                out.to_string_lossy().into_owned(),
                options,
            )
            .unwrap();
        lopdf::Document::load(&out).unwrap()
    };
    for paper in ["a4", "fit_image"] {
        let pdf = export(&document, &format!("{paper}.pdf"), paper, true);
        assert_eq!(pdf.get_pages().len(), 2);
        assert!(pdf.extract_text(&[1]).unwrap().contains("Élève reçu à Genève"));
        let second = pdf.extract_text(&[2]).unwrap();
        assert!(second.contains("Second sheet total 148.50") && !second.contains("Genève"));
    }
    let bare = export(&document, "bare.pdf", "a4", false);
    assert!(!bare.extract_text(&[1]).unwrap().contains("Genève"));
    let unread = export(&other, "unread.pdf", "a4", true);
    assert!(!unread.extract_text(&[1]).unwrap().contains("Never"));
}
