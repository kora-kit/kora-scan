use brick_scan_pdf::{MarkNote, MarkStroke, PageMarks, PickedPage, assemble, mark_up, render_page};
use lopdf::{Document, Object};

use crate::fixtures::box_pdf;

const WHITE: [f32; 3] = [1.0, 1.0, 1.0];

fn stroke(points: &[(f64, f64)], rgb: [f64; 3], highlight: bool) -> MarkStroke {
    MarkStroke {
        points: points.to_vec(),
        width: 0.04,
        rgb,
        highlight,
    }
}

fn redness(pixel: &image::Rgb<u8>) -> bool {
    pixel.0[0] > 180 && pixel.0[1] < 90 && pixel.0[2] < 90
}

#[test]
fn a_stroke_is_drawn_where_it_was_placed_and_only_on_its_page() {
    let plain = box_pdf(2, 300.0, 400.0, WHITE);
    let marks = PageMarks {
        strokes: vec![stroke(&[(0.2, 0.25), (0.8, 0.25)], [0.9, 0.1, 0.1], false)],
        ..PageMarks::default()
    };
    let marked = mark_up(&plain, &[PageMarks::default(), marks]).unwrap();
    assert_eq!(
        render_page(&marked, 0, 300).unwrap(),
        render_page(&plain, 0, 300).unwrap()
    );
    let page = render_page(&marked, 1, 400).unwrap();
    assert_eq!(page.dimensions(), (300, 400));
    assert!(redness(page.get_pixel(150, 100)), "{:?}", page.get_pixel(150, 100));
    assert!(!redness(page.get_pixel(150, 300)));
    assert!(!redness(page.get_pixel(30, 100)));
}

#[test]
fn a_stroke_follows_the_page_when_it_is_shown_turned() {
    let plain = box_pdf(1, 300.0, 400.0, WHITE);
    let turned = assemble(
        &[&plain],
        &[PickedPage {
            source: 0,
            index: 0,
            quarter_turns: 1,
        }],
    )
    .unwrap();
    let marks = PageMarks {
        strokes: vec![stroke(&[(0.5, 0.1), (0.5, 0.3)], [0.9, 0.1, 0.1], false)],
        ..PageMarks::default()
    };
    let page = render_page(&mark_up(&turned, &[marks]).unwrap(), 0, 400).unwrap();
    assert_eq!(page.dimensions(), (400, 300));
    assert!(redness(page.get_pixel(200, 60)), "{:?}", page.get_pixel(200, 60));
    assert!(!redness(page.get_pixel(200, 200)));
    assert!(!redness(page.get_pixel(60, 60)));
}

#[test]
fn a_highlight_tints_the_paper_and_leaves_dark_content_dark() {
    let dark = box_pdf(1, 300.0, 400.0, [0.1, 0.1, 0.1]);
    let light = box_pdf(1, 300.0, 400.0, WHITE);
    let marks = PageMarks {
        strokes: vec![stroke(&[(0.2, 0.5), (0.8, 0.5)], [1.0, 0.92, 0.2], true)],
        ..PageMarks::default()
    };
    let on_light = render_page(&mark_up(&light, std::slice::from_ref(&marks)).unwrap(), 0, 400).unwrap();
    let tinted = on_light.get_pixel(150, 200);
    assert!(tinted.0[2] < 220 && tinted.0[0] > 200, "{tinted:?}");
    let on_dark = render_page(&mark_up(&dark, &[marks]).unwrap(), 0, 400).unwrap();
    let kept = on_dark.get_pixel(100, 200);
    assert!(kept.0.iter().all(|c| *c < 80), "{kept:?}");
}

#[test]
fn a_note_becomes_a_text_annotation_at_its_place_and_is_not_drawn() {
    let plain = box_pdf(1, 300.0, 400.0, WHITE);
    let marks = PageMarks {
        notes: vec![MarkNote {
            x: 0.5,
            y: 0.25,
            text: "Vérifier le dépôt ✓".into(),
            rgb: [0.1, 0.1, 0.2],
        }],
        ..PageMarks::default()
    };
    let marked = mark_up(&plain, &[marks]).unwrap();
    let document = Document::load_mem(&marked).unwrap();
    let page_id = document.get_pages()[&1];
    let annotations = document
        .get_dictionary(page_id)
        .unwrap()
        .get(b"Annots")
        .unwrap()
        .as_array()
        .unwrap()
        .clone();
    assert_eq!(annotations.len(), 1);
    let note = document.get_dictionary(annotations[0].as_reference().unwrap()).unwrap();
    assert_eq!(note.get(b"Subtype").unwrap().as_name().unwrap(), b"Text");
    let Object::String(bytes, _) = note.get(b"Contents").unwrap() else {
        panic!("contents is not a string");
    };
    let units: Vec<u16> = bytes[2..]
        .chunks(2)
        .map(|pair| u16::from_be_bytes([pair[0], pair[1]]))
        .collect();
    assert_eq!(
        (&bytes[..2], String::from_utf16(&units).unwrap().as_str()),
        (&[0xFE, 0xFF][..], "Vérifier le dépôt ✓")
    );
    let rect: Vec<f32> = note
        .get(b"Rect")
        .unwrap()
        .as_array()
        .unwrap()
        .iter()
        .map(|n| n.as_float().unwrap())
        .collect();
    assert!(
        (rect[0] - 150.0).abs() < 0.5 && (rect[3] - 300.0).abs() < 0.5,
        "{rect:?}"
    );
    assert_eq!(document.extract_text(&[1]).unwrap().trim(), "");
}

#[test]
fn pages_without_markings_keep_their_bytes() {
    let plain = box_pdf(2, 300.0, 400.0, WHITE);
    assert_eq!(
        mark_up(&plain, &[PageMarks::default(), PageMarks::default()]).unwrap(),
        plain
    );
}
