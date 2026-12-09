use brick_scan_pdf::{LayerLine, render_page, text_layer};
use lopdf::Document;

use crate::fixtures::standard_font_text_pdf;

const FONT: &[u8] = include_bytes!("../../../brick-scan-imaging/assets/fonts/NotoSans-Regular.ttf");

fn line(text: &str, y: f64) -> LayerLine {
    LayerLine {
        text: text.into(),
        x: 20.0,
        y,
        width: 200.0,
        height: 14.0,
    }
}

#[test]
fn hidden_text_is_found_by_an_extractor_and_changes_nothing_that_is_seen() {
    let plain = standard_font_text_pdf();
    let layered = text_layer(
        &plain,
        &[vec![line("Reçu de Genève ☺ 148.50", 70.0), line("Second line", 40.0)]],
        FONT,
    )
    .unwrap();
    let text = Document::load_mem(&layered).unwrap().extract_text(&[1]).unwrap();
    assert!(text.contains("Reçu de Genève"), "{text:?}");
    assert!(text.contains("148.50") && text.contains("Second line") && text.contains("WWWWW"));
    assert_eq!(
        render_page(&layered, 0, 300).unwrap(),
        render_page(&plain, 0, 300).unwrap()
    );
}

#[test]
fn pages_without_lines_are_left_alone() {
    let plain = standard_font_text_pdf();
    assert_eq!(text_layer(&plain, &[vec![]], FONT).unwrap(), plain);
    let unusable = LayerLine {
        width: f64::NAN,
        ..line("Lost", 10.0)
    };
    let layered = text_layer(&plain, &[vec![unusable]], FONT).unwrap();
    assert!(
        !Document::load_mem(&layered)
            .unwrap()
            .extract_text(&[1])
            .unwrap()
            .contains("Lost")
    );
}
