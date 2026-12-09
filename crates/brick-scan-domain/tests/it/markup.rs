use brick_scan_domain::api::engine::ScanEngine;

use crate::documents::{failure_code, import};
use crate::open;

fn one_page(engine: &ScanEngine, dir: &std::path::Path) -> String {
    let document = engine
        .create_document(None, "Notes".into(), vec![import(engine, dir, "a")])
        .unwrap();
    engine.get_document(document.id).unwrap().pages[0].id.clone()
}

fn close(a: f64, b: f64) -> bool {
    (a - b).abs() < 1e-9
}

#[test]
fn markings_list_in_drawing_order_and_survive_reopening() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = one_page(&engine, dir.path());
    let stroke = engine
        .add_stroke(
            page.clone(),
            "highlight".into(),
            "yellow".into(),
            0.03,
            vec![0.1, 0.2, 0.6, 0.2],
        )
        .unwrap();
    let note = engine
        .add_note(page.clone(), "ink".into(), 0.5, 0.75, "  Ask about the deposit ".into())
        .unwrap();
    assert_eq!(note.note.as_deref(), Some("Ask about the deposit"));
    drop(engine);
    let listed = open(&dir, 1).unwrap().list_markings(page).unwrap();
    let ids: Vec<&str> = listed.iter().map(|m| m.id.as_str()).collect();
    assert_eq!(ids, [stroke.id.as_str(), note.id.as_str()]);
    assert_eq!(listed[0].points, [0.1, 0.2, 0.6, 0.2]);
    assert_eq!((listed[1].x, listed[1].y), (Some(0.5), Some(0.75)));
}

#[test]
fn a_marking_stays_on_the_same_spot_of_the_paper_through_rotation() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = one_page(&engine, dir.path());
    engine
        .add_stroke(page.clone(), "pen".into(), "red".into(), 0.01, vec![0.1, 0.2, 0.3, 0.4])
        .unwrap();
    engine.rotate_page(page.clone(), 1).unwrap();
    let turned = engine.list_markings(page.clone()).unwrap().remove(0).points;
    let expected = [0.8, 0.1, 0.6, 0.3];
    assert!(turned.iter().zip(expected).all(|(a, b)| close(*a, b)), "{turned:?}");
    let added_turned = engine
        .add_note(page.clone(), "blue".into(), 0.8, 0.1, "Corner".into())
        .unwrap();
    for _ in 0..3 {
        engine.rotate_page(page.clone(), 1).unwrap();
    }
    let back = engine.list_markings(page).unwrap();
    assert!(
        back[0]
            .points
            .iter()
            .zip([0.1, 0.2, 0.3, 0.4])
            .all(|(a, b)| close(*a, b))
    );
    let at = back.iter().find(|m| m.id == added_turned.id).unwrap();
    assert!(
        close(at.x.unwrap(), 0.1) && close(at.y.unwrap(), 0.2),
        "{:?} {:?}",
        at.x,
        at.y
    );
}

#[test]
fn moving_keeps_a_marking_whole_and_inside_the_page() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = one_page(&engine, dir.path());
    let stroke = engine
        .add_stroke(page.clone(), "pen".into(), "ink".into(), 0.01, vec![0.1, 0.1, 0.3, 0.2])
        .unwrap();
    let moved = engine
        .update_marking(stroke.id.clone(), Some(0.9), Some(0.05), None, None, None)
        .unwrap();
    assert!(
        moved
            .points
            .iter()
            .zip([0.8, 0.15, 1.0, 0.25])
            .all(|(a, b)| close(*a, b)),
        "{:?}",
        moved.points
    );
    let recoloured = engine
        .update_marking(stroke.id.clone(), None, None, Some("green".into()), Some(0.02), None)
        .unwrap();
    assert_eq!((recoloured.colour.as_str(), recoloured.width), ("green", Some(0.02)));
    assert_eq!(recoloured.points, moved.points);
    engine.delete_marking(stroke.id.clone()).unwrap();
    assert!(engine.list_markings(page).unwrap().is_empty());
    assert_eq!(failure_code(engine.delete_marking(stroke.id)), "scan.markup.not_found");
}

#[test]
fn markings_outside_the_rules_are_refused_and_nothing_is_stored() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = one_page(&engine, dir.path());
    let invalid = "scan.markup.invalid";
    let stroke = |kind: &str, colour: &str, width: f64, points: Vec<f64>| {
        failure_code(engine.add_stroke(page.clone(), kind.into(), colour.into(), width, points))
    };
    assert_eq!(stroke("pen", "yellow", 0.01, vec![0.1, 0.1]), invalid);
    assert_eq!(stroke("pen", "ink", 0.0, vec![0.1, 0.1]), invalid);
    assert_eq!(stroke("pen", "ink", 0.01, vec![]), invalid);
    assert_eq!(stroke("pen", "ink", 0.01, vec![0.1, 1.2]), invalid);
    assert_eq!(stroke("pen", "ink", 0.01, vec![f64::NAN, 0.2]), invalid);
    assert_eq!(stroke("circle", "ink", 0.01, vec![0.1, 0.1]), invalid);
    assert_eq!(
        failure_code(engine.add_note(page.clone(), "ink".into(), 0.5, 0.5, "x".repeat(2001))),
        "scan.markup.note_too_long"
    );
    assert_eq!(
        failure_code(engine.add_note(page.clone(), "ink".into(), 0.5, 0.5, "  ".into())),
        invalid
    );
    assert_eq!(
        failure_code(engine.add_note("missing".into(), "ink".into(), 0.5, 0.5, "Hi".into())),
        "scan.page.not_found"
    );
    assert!(engine.list_markings(page.clone()).unwrap().is_empty());
    let note = engine
        .add_note(page.clone(), "ink".into(), 0.5, 0.5, "Hi".into())
        .unwrap();
    assert_eq!(
        failure_code(engine.update_marking(note.id, None, None, None, None, Some("y".repeat(2001)))),
        "scan.markup.note_too_long"
    );
    assert_eq!(engine.list_markings(page).unwrap()[0].note.as_deref(), Some("Hi"));
}

#[test]
fn a_page_holds_five_hundred_markings_and_refuses_the_next() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = one_page(&engine, dir.path());
    for _ in 0..500 {
        engine
            .add_stroke(page.clone(), "pen".into(), "ink".into(), 0.01, vec![0.5, 0.5])
            .unwrap();
    }
    assert_eq!(
        failure_code(engine.add_stroke(page.clone(), "pen".into(), "ink".into(), 0.01, vec![0.5, 0.5])),
        "scan.markup.too_many"
    );
    assert_eq!(engine.list_markings(page).unwrap().len(), 500);
}

#[test]
fn deleting_a_page_removes_its_markings_and_leaves_the_other_pages() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let pages = vec![import(&engine, dir.path(), "a"), import(&engine, dir.path(), "b")];
    let document = engine.create_document(None, "Two".into(), pages).unwrap();
    let ids: Vec<String> = engine
        .get_document(document.id.clone())
        .unwrap()
        .pages
        .into_iter()
        .map(|p| p.id)
        .collect();
    for id in &ids {
        engine
            .add_note(id.clone(), "ink".into(), 0.5, 0.5, "Here".into())
            .unwrap();
    }
    engine.delete_page(document.id, ids[0].clone()).unwrap();
    assert_eq!(
        failure_code(engine.list_markings(ids[0].clone())),
        "scan.page.not_found"
    );
    assert_eq!(engine.list_markings(ids[1].clone()).unwrap().len(), 1);
}

fn pdf_options(markings: bool) -> brick_scan_domain::api::types::ScanPdfOptions {
    brick_scan_domain::api::types::ScanPdfOptions {
        paper: "fit_image".into(),
        target_bytes: None,
        password: None,
        watermark: None,
        text_layer: false,
        markings,
    }
}

fn exported(engine: &ScanEngine, dir: &std::path::Path, document: &str, name: &str, markings: bool) -> Vec<u8> {
    let out = dir.join(name);
    engine
        .export_pdf(
            engine.new_ticket(),
            document.into(),
            out.to_string_lossy().into_owned(),
            pdf_options(markings),
        )
        .unwrap();
    std::fs::read(out).unwrap()
}

fn red(pixel: &image::Rgb<u8>) -> bool {
    pixel.0[0] > 150 && pixel.0[1] < 110 && pixel.0[2] < 110
}

fn at(image: &image::RgbImage, x: f64, y: f64) -> image::Rgb<u8> {
    *image.get_pixel(
        (x * f64::from(image.width())) as u32,
        (y * f64::from(image.height())) as u32,
    )
}

fn note_texts(pdf: &[u8]) -> Vec<String> {
    let document = lopdf::Document::load_mem(pdf).unwrap();
    let mut texts = Vec::new();
    for id in document.get_pages().values() {
        let Ok(annotations) = document.get_dictionary(*id).unwrap().get(b"Annots") else {
            continue;
        };
        for annotation in annotations.as_array().unwrap() {
            let note = document.get_dictionary(annotation.as_reference().unwrap()).unwrap();
            let lopdf::Object::String(bytes, _) = note.get(b"Contents").unwrap() else {
                panic!("contents is not a string");
            };
            let units: Vec<u16> = bytes[2..]
                .chunks(2)
                .map(|pair| u16::from_be_bytes([pair[0], pair[1]]))
                .collect();
            texts.push(String::from_utf16(&units).unwrap());
        }
    }
    texts
}

#[test]
fn an_exported_pdf_draws_strokes_keeps_notes_as_annotations_and_can_leave_both_out() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let document = engine
        .create_document(None, "Notes".into(), vec![import(&engine, dir.path(), "a")])
        .unwrap()
        .id;
    let page = engine.get_document(document.clone()).unwrap().pages[0].id.clone();
    let bare = exported(&engine, dir.path(), &document, "bare.pdf", true);
    engine
        .add_stroke(
            page.clone(),
            "pen".into(),
            "red".into(),
            0.08,
            vec![0.2, 0.25, 0.8, 0.25],
        )
        .unwrap();
    engine
        .add_note(page.clone(), "ink".into(), 0.5, 0.75, "Ask about the deposit".into())
        .unwrap();
    let marked = exported(&engine, dir.path(), &document, "marked.pdf", true);
    let shown = brick_scan_pdf::render_page(&marked, 0, 600).unwrap();
    assert!(red(&at(&shown, 0.5, 0.25)), "{:?}", at(&shown, 0.5, 0.25));
    assert!(!red(&at(&shown, 0.5, 0.75)));
    assert_eq!(note_texts(&marked), ["Ask about the deposit"]);
    let text = lopdf::Document::load_mem(&marked).unwrap().extract_text(&[1]).unwrap();
    assert!(!text.contains("deposit"), "{text:?}");
    let without = exported(&engine, dir.path(), &document, "without.pdf", false);
    assert!(note_texts(&without).is_empty());
    assert_eq!(
        brick_scan_pdf::render_page(&without, 0, 600).unwrap(),
        brick_scan_pdf::render_page(&bare, 0, 600).unwrap()
    );
}

#[test]
fn previews_and_exported_images_show_strokes_and_the_plain_preview_does_not() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let document = engine
        .create_document(None, "Notes".into(), vec![import(&engine, dir.path(), "a")])
        .unwrap()
        .id;
    let page = engine.get_document(document.clone()).unwrap().pages[0].id.clone();
    let plain_before = engine.render_page_unmarked(page.clone(), 400).unwrap();
    engine
        .add_stroke(
            page.clone(),
            "pen".into(),
            "red".into(),
            0.08,
            vec![0.2, 0.25, 0.8, 0.25],
        )
        .unwrap();
    engine.rotate_page(page.clone(), 1).unwrap();
    let decoded = |bytes: &[u8]| image::load_from_memory(bytes).unwrap().to_rgb8();
    let preview = decoded(&engine.render_page(page.clone(), 400).unwrap());
    assert!(red(&at(&preview, 0.75, 0.5)), "{:?}", at(&preview, 0.75, 0.5));
    assert!(!red(&at(&preview, 0.25, 0.5)));
    let plain = decoded(&engine.render_page_unmarked(page.clone(), 400).unwrap());
    assert!(!red(&at(&plain, 0.75, 0.5)));
    engine.rotate_page(page.clone(), 3).unwrap();
    assert_eq!(engine.render_page_unmarked(page, 400).unwrap(), plain_before);
    let folder = dir.path().join("out");
    std::fs::create_dir(&folder).unwrap();
    let files = engine
        .export_images(
            engine.new_ticket(),
            document,
            None,
            "png".into(),
            folder.to_string_lossy().into_owned(),
            "Notes".into(),
        )
        .unwrap();
    let image = image::open(&files[0]).unwrap().to_rgb8();
    assert!(red(&at(&image, 0.5, 0.25)), "{:?}", at(&image, 0.5, 0.25));
}

#[test]
fn markings_on_an_imported_pdf_page_are_exported_and_the_stored_pdf_is_untouched() {
    use pdf_writer::{Content, Finish, Pdf, Rect, Ref};
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let mut pdf = Pdf::new();
    pdf.catalog(Ref::new(1)).pages(Ref::new(2));
    pdf.pages(Ref::new(2)).kids([Ref::new(10)]).count(1);
    pdf.page(Ref::new(10))
        .media_box(Rect::new(0.0, 0.0, 600.0, 300.0))
        .parent(Ref::new(2))
        .contents(Ref::new(11))
        .finish();
    let mut drawing = Content::new();
    drawing
        .set_fill_rgb(0.0, 0.0, 1.0)
        .rect(0.0, 0.0, 100.0, 300.0)
        .fill_nonzero();
    pdf.stream(Ref::new(11), &drawing.finish());
    let path = dir.path().join("in.pdf");
    std::fs::write(&path, pdf.finish()).unwrap();
    let document = engine
        .import_pdf(path.to_string_lossy().into_owned(), None, "Lease".into())
        .unwrap()
        .id;
    let page = engine.get_document(document.clone()).unwrap().pages[0].id.clone();
    let stored = crate::documents::stored_files(&dir);
    engine.rotate_page(page.clone(), 1).unwrap();
    engine
        .add_stroke(page.clone(), "pen".into(), "red".into(), 0.1, vec![0.5, 0.6, 0.5, 0.9])
        .unwrap();
    engine
        .add_note(page, "ink".into(), 0.5, 0.5, "Sign here".into())
        .unwrap();
    let marked = exported(&engine, dir.path(), &document, "marked.pdf", true);
    let shown = brick_scan_pdf::render_page(&marked, 0, 600).unwrap();
    assert_eq!(shown.dimensions(), (300, 600));
    assert!(red(&at(&shown, 0.5, 0.75)), "{:?}", at(&shown, 0.5, 0.75));
    assert!(!red(&at(&shown, 0.5, 0.3)));
    assert_eq!(note_texts(&marked), ["Sign here"]);
    assert_eq!(crate::documents::stored_files(&dir), stored);
}
