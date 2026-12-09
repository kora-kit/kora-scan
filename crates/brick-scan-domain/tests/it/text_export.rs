use std::fs;
use std::io::Read;
use std::process::Command;

use crate::documents::failure_code;
use crate::open;
use crate::text::{recognised, text_page};

fn part(path: &std::path::Path, name: &str) -> Vec<u8> {
    let mut archive = zip::ZipArchive::new(fs::File::open(path).unwrap()).unwrap();
    let mut bytes = Vec::new();
    archive.by_name(name).unwrap().read_to_end(&mut bytes).unwrap();
    bytes
}

#[test]
fn plain_text_has_each_page_under_its_marker_in_page_order() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 4).unwrap();
    let (document, _) = recognised(
        &engine,
        dir.path(),
        "Scan",
        &[&["Élève reçu", "Second line"], &[], &["Last page words"]],
    );
    let out = dir.path().join("scan.txt");
    let file = engine
        .export_plain_text(
            engine.new_ticket(),
            document.clone(),
            out.to_string_lossy().into_owned(),
            "— Page {page} —\n".into(),
        )
        .unwrap();
    assert_eq!((file.page_count, file.unread_pages), (3, 0));
    assert_eq!(
        fs::read_to_string(&out).unwrap(),
        "— Page 1 —\nÉlève reçu\nSecond line\n\n— Page 2 —\n\n— Page 3 —\nLast page words\n"
    );
    assert_eq!(
        failure_code(engine.export_plain_text(
            engine.new_ticket(),
            document,
            out.to_string_lossy().into_owned(),
            "Page {page}".into()
        )),
        "scan.export.write_failed"
    );
    assert_eq!(
        failure_code(engine.export_plain_text(
            engine.new_ticket(),
            "missing".into(),
            dir.path().join("x.txt").to_string_lossy().into_owned(),
            String::new()
        )),
        "scan.document.not_found"
    );
}

#[test]
fn unread_pages_are_counted_and_left_empty() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 4).unwrap();
    let page = text_page(&engine, dir.path(), "u", &["Not yet read"]);
    let document = engine.create_document(None, "Scan".into(), vec![page]).unwrap().id;
    let out = dir.path().join("scan.txt");
    let file = engine
        .export_plain_text(
            engine.new_ticket(),
            document,
            out.to_string_lossy().into_owned(),
            "{page}".into(),
        )
        .unwrap();
    assert_eq!(file.unread_pages, 1);
    assert_eq!(fs::read_to_string(&out).unwrap(), "1\n");
}

#[test]
fn a_word_file_holds_the_words_in_order_with_a_break_between_pages() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 4).unwrap();
    let (document, _) = recognised(
        &engine,
        dir.path(),
        "Scan",
        &[&["Rock & roll <live>", "Élève reçu"], &["Second page words"]],
    );
    let out = dir.path().join("scan.docx");
    engine
        .export_word(
            engine.new_ticket(),
            document.clone(),
            out.to_string_lossy().into_owned(),
            false,
        )
        .unwrap();
    let body = String::from_utf8(part(&out, "word/document.xml")).unwrap();
    let first = body.find("Rock &amp; roll &lt;live&gt;").unwrap();
    let second = body.find("Élève reçu").unwrap();
    let broken = body.find("w:type=\"page\"").unwrap();
    let third = body.find("Second page words").unwrap();
    assert!(first < second && second < broken && broken < third);
    assert_eq!(body.matches("w:type=\"page\"").count(), 1);
    assert!(zip::ZipArchive::new(fs::File::open(&out).unwrap()).unwrap().len() == 4);

    let pictured = dir.path().join("pictured.docx");
    engine
        .export_word(
            engine.new_ticket(),
            document,
            pictured.to_string_lossy().into_owned(),
            true,
        )
        .unwrap();
    let image = part(&pictured, "word/media/page2.jpeg");
    assert_eq!(image::load_from_memory(&image).unwrap().width(), 1000);
    let relations = String::from_utf8(part(&pictured, "word/_rels/document.xml.rels")).unwrap();
    assert!(relations.contains("media/page1.jpeg") && relations.contains("media/page2.jpeg"));
}

#[cfg(target_os = "macos")]
#[test]
fn the_system_text_converter_reads_the_word_file() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 4).unwrap();
    let (document, _) = recognised(&engine, dir.path(), "Scan", &[&["Rock & roll"], &["Second page words"]]);
    for (name, with_images) in [("plain.docx", false), ("pictured.docx", true)] {
        let out = dir.path().join(name);
        engine
            .export_word(
                engine.new_ticket(),
                document.clone(),
                out.to_string_lossy().into_owned(),
                with_images,
            )
            .unwrap();
        let read = Command::new("/usr/bin/textutil")
            .args(["-convert", "txt", "-stdout"])
            .arg(&out)
            .output()
            .unwrap();
        assert!(read.status.success());
        let text = String::from_utf8(read.stdout).unwrap();
        let first = text.find("Rock & roll").unwrap();
        assert!(first < text.find("Second page words").unwrap(), "{text:?}");
    }
}
