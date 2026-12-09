use brick_scan_imaging::{FoundCode, MAX_CODE_CHARS, RgbImage, find_codes};
use image::Rgb;
use qrcode::{Color, QrCode};

pub fn page_with_codes(texts: &[&str]) -> RgbImage {
    let module = 8;
    let codes: Vec<QrCode> = texts.iter().map(|t| QrCode::new(t.as_bytes()).unwrap()).collect();
    let side = codes.iter().map(|c| (c.width() as u32 + 8) * module).max().unwrap_or(0);
    let mut page = RgbImage::from_pixel(side * codes.len().max(1) as u32 + 40, side + 40, Rgb([245, 240, 230]));
    for (n, code) in codes.iter().enumerate() {
        let colours = code.to_colors();
        let width = code.width() as u32;
        let left = 20 + n as u32 * side + 4 * module;
        for (i, colour) in colours.iter().enumerate() {
            if *colour == Color::Dark {
                let (cx, cy) = (i as u32 % width, i as u32 / width);
                for dy in 0..module {
                    for dx in 0..module {
                        page.put_pixel(
                            left + cx * module + dx,
                            20 + 4 * module + cy * module + dy,
                            Rgb([20, 20, 30]),
                        );
                    }
                }
            }
        }
    }
    page
}

#[test]
fn every_code_on_a_page_is_read() {
    let mut found = find_codes(&page_with_codes(&[
        "https://example.org/a?b=1",
        "WIFI:S:home;T:WPA;P:pw;;",
    ]));
    found.sort_by_key(|f| format!("{f:?}"));
    assert_eq!(
        found,
        [
            FoundCode::Text("WIFI:S:home;T:WPA;P:pw;;".into()),
            FoundCode::Text("https://example.org/a?b=1".into()),
        ]
    );
}

#[test]
fn a_page_without_codes_finds_none() {
    assert!(find_codes(&RgbImage::from_pixel(400, 300, Rgb([250, 250, 250]))).is_empty());
}

#[test]
fn long_content_is_cut_to_the_limit() {
    let long = "7".repeat(MAX_CODE_CHARS + 500);
    let found = find_codes(&page_with_codes(&[&long]));
    let [FoundCode::Text(text)] = found.as_slice() else {
        panic!("{found:?}");
    };
    assert_eq!(text.chars().count(), MAX_CODE_CHARS);
}

#[test]
fn control_characters_are_dropped_but_line_breaks_kept() {
    let found = find_codes(&page_with_codes(&["a\u{7}b\nc\u{1b}[2J"]));
    assert_eq!(found, [FoundCode::Text("ab\nc[2J".into())]);
}
