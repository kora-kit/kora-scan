use brick_scan_ocr::{BundledRecogniser, OcrError, Recogniser};
use image::{Rgb, RgbImage};

use crate::pages::page;

#[test]
fn known_words_are_read_in_reading_order_with_boxes_over_them() {
    let recogniser = BundledRecogniser::load().unwrap();
    let image = page(
        1240,
        1754,
        &[
            ("Invoice 2026 for Northwind", 56, 120, 200),
            ("Total due 148.50", 44, 120, 420),
            ("Thank you", 44, 120, 900),
            ("Page one", 44, 800, 900),
        ],
    );
    let lines = recogniser.recognise(&image).unwrap();
    let texts: Vec<&str> = lines.iter().map(|line| line.text.as_str()).collect();
    assert_eq!(
        texts,
        [
            "Invoice 2026 for Northwind",
            "Total due 148.50",
            "Thank you",
            "Page one"
        ]
    );
    let total = &lines[1];
    assert!(total.confidence > 0.8, "{}", total.confidence);
    assert!((total.x - 120.0 / 1240.0).abs() < 0.03, "{total:?}");
    assert!((total.y - 420.0 / 1754.0).abs() < 0.03, "{total:?}");
    assert!(
        total.height < 0.06 && total.width > 0.2 && total.width < 0.5,
        "{total:?}"
    );
}

#[test]
fn french_accents_are_read() {
    let recogniser = BundledRecogniser::load().unwrap();
    let image = page(1240, 600, &[("Élève reçu à la théâtre où", 56, 100, 200)]);
    let lines = recogniser.recognise(&image).unwrap();
    assert_eq!(lines.len(), 1);
    assert_eq!(lines[0].text, "Élève reçu à la théâtre où");
}

#[test]
fn a_page_without_text_is_read_as_empty_and_a_speck_is_refused() {
    let recogniser = BundledRecogniser::load().unwrap();
    let blank = RgbImage::from_pixel(800, 1100, Rgb([250, 250, 250]));
    assert_eq!(recogniser.recognise(&blank).unwrap(), []);
    let speck = RgbImage::from_pixel(20, 20, Rgb([250, 250, 250]));
    assert_eq!(recogniser.recognise(&speck).unwrap_err(), OcrError::PageSize);
}

#[test]
fn every_other_offered_language_is_read_with_its_own_letters() {
    let recogniser = BundledRecogniser::load().unwrap();
    let samples = [
        ("de", "Größe über Straße Äpfel"),
        ("es", "Año señor está aquí"),
        ("it", "Città perché più così"),
        ("pt", "Não coração às avó"),
        ("nl", "Één geïnd reünie"),
        ("sv", "Smörgås på Åland"),
        ("da", "Rødgrød på fløde Ærø"),
        ("nb", "Blåbær på Røros"),
        ("fi", "Hyvää päivää Äiti"),
        ("pl", "Zażółć gęślą jaźń"),
        ("tr", "Çığlık İstanbul şöyle"),
        ("ro", "Înțelegere și țară"),
        ("hu", "Árvíztűrő tükörfúrógép"),
    ];
    let mut offered: Vec<&str> = recogniser.languages().to_vec();
    offered.retain(|code| !["en", "fr"].contains(code));
    assert_eq!(offered, samples.map(|(code, _)| code));
    for (code, text) in samples {
        let image = page(1240, 600, &[(text, 56, 100, 200)]);
        let lines = recogniser.recognise(&image).unwrap();
        let read: Vec<&str> = lines.iter().map(|line| line.text.as_str()).collect();
        assert_eq!(read, [text], "{code}");
    }
}
