use brick_scan_domain::api::types::ScanNewPage;
use image::{Rgb, RgbImage};
use qrcode::{Color, QrCode};

use crate::documents::failure_code;
use crate::open;

fn code_page(texts: &[&str]) -> RgbImage {
    let module = 6_u32;
    let mut page = RgbImage::from_pixel(900, 600, Rgb([240, 236, 228]));
    for (n, text) in texts.iter().enumerate() {
        let code = QrCode::new(text.as_bytes()).unwrap();
        let width = code.width() as u32;
        for (i, colour) in code.to_colors().iter().enumerate() {
            if *colour == Color::Dark {
                let (x, y) = (i as u32 % width, i as u32 / width);
                for d in 0..module * module {
                    let left = 60 + n as u32 * 420 + x * module + d % module;
                    page.put_pixel(left, 120 + y * module + d / module, Rgb([25, 25, 35]));
                }
            }
        }
    }
    page
}

#[test]
fn codes_on_a_page_are_read_and_web_addresses_are_marked() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let path = dir.path().join("codes.png");
    code_page(&["https://example.org/menu", "tel:+15550100"])
        .save(&path)
        .unwrap();
    let imported = engine.import_image(path.to_string_lossy().into_owned()).unwrap();
    let document = engine
        .create_document(
            None,
            "Flyer".into(),
            vec![ScanNewPage {
                file_id: imported.file_id,
                corners: None,
                look: "black_white".into(),
                quarter_turns: 3,
            }],
        )
        .unwrap();
    let page = engine.get_document(document.id).unwrap().pages.remove(0).id;
    let mut codes: Vec<(Option<String>, bool)> = engine
        .read_codes(page)
        .unwrap()
        .into_iter()
        .map(|c| (c.text, c.web_address))
        .collect();
    codes.sort();
    assert_eq!(
        codes,
        [
            (Some("https://example.org/menu".to_owned()), true),
            (Some("tel:+15550100".to_owned()), false),
        ]
    );
    assert_eq!(failure_code(engine.read_codes("missing".into())), "scan.page.not_found");
}

#[test]
fn codes_in_a_pending_capture_are_read_until_it_is_removed() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let with_code = dir.path().join("menu.png");
    code_page(&["https://example.org/menu"]).save(&with_code).unwrap();
    let blank = dir.path().join("blank.png");
    code_page(&[]).save(&blank).unwrap();
    let menu = engine
        .add_capture(with_code.to_string_lossy().into_owned(), None, None)
        .unwrap()
        .file_id;
    let plain = engine
        .add_capture(blank.to_string_lossy().into_owned(), None, None)
        .unwrap()
        .file_id;
    let codes: Vec<(Option<String>, bool)> = engine
        .read_capture_codes(menu.clone())
        .unwrap()
        .into_iter()
        .map(|c| (c.text, c.web_address))
        .collect();
    assert_eq!(codes, [(Some("https://example.org/menu".to_owned()), true)]);
    assert!(engine.read_capture_codes(plain).unwrap().is_empty());
    engine.remove_capture(menu.clone()).unwrap();
    assert_eq!(failure_code(engine.read_capture_codes(menu)), "scan.image.not_found");
}
