use brick_scan_pdf::{MAX_WATERMARK_CHARS, PdfError, inspect, render_page, watermark};
use lopdf::Document;

const FONT: &[u8] = include_bytes!("../../../brick-scan-imaging/assets/fonts/NotoSans-Regular.ttf");

use crate::fixtures::{red_box_pdf, standard_font_text_pdf};

#[test]
fn every_page_carries_the_text_and_keeps_what_it_showed() {
    let plain = red_box_pdf(3, 300.0, 400.0);
    let marked = watermark(&plain, "Copy for (A. Reader) \\ 2026", FONT).unwrap();
    let document = Document::load_mem(&marked).unwrap();
    assert_eq!(document.get_pages().len(), 3);
    for page in 1..=3 {
        let text = document.extract_text(&[page]).unwrap();
        assert!(text.contains("Copy for (A. Reader) \\ 2026"), "{text:?}");
    }
    let before = render_page(&plain, 1, 300).unwrap();
    let after = render_page(&marked, 1, 300).unwrap();
    assert_eq!(before.dimensions(), after.dimensions());
    let red = after.get_pixel(10, 290);
    assert!(red.0[0] > 200 && red.0[1] < 60, "{red:?}");
    assert_ne!(before, after);
    let changed = before.pixels().zip(after.pixels()).filter(|(a, b)| a != b).count();
    assert!(changed * 4 < (before.width() * before.height()) as usize, "{changed}");
}

#[test]
fn existing_text_and_fonts_survive_next_to_the_watermark() {
    let marked = watermark(&standard_font_text_pdf(), "DRAFT", FONT).unwrap();
    let document = Document::load_mem(&marked).unwrap();
    let text = document.extract_text(&[1]).unwrap();
    assert!(text.contains("DRAFT"), "{text:?}");
    assert!(text.trim().len() > "DRAFT".len(), "{text:?}");
    assert_eq!(inspect(&marked, 5).unwrap().pages.len(), 1);
}

#[test]
fn text_the_font_cannot_show_is_refused_instead_of_dropped() {
    let plain = red_box_pdf(1, 300.0, 400.0);
    assert_eq!(watermark(&plain, "機密", FONT).unwrap_err(), PdfError::UnsupportedText);
    assert_eq!(watermark(&plain, "   ", FONT).unwrap_err(), PdfError::UnsupportedText);
    let long = "a".repeat(MAX_WATERMARK_CHARS + 1);
    assert_eq!(watermark(&plain, &long, FONT).unwrap_err(), PdfError::UnsupportedText);
    for text in ["Für Zoë – café €5", "Копия для Анны", "Αντίγραφο"] {
        let marked = watermark(&plain, text, FONT).unwrap();
        let found = Document::load_mem(&marked).unwrap().extract_text(&[1]).unwrap();
        assert!(found.contains(text), "{found:?}");
    }
    assert!(watermark(&plain, "DRAFT", b"not a font").is_err());
}
