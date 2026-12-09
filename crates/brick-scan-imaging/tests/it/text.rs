use brick_scan_imaging::{ImagingError, MAX_TEXT_CHARS, RgbaImage, render_text};

fn inked(ink: &RgbaImage) -> usize {
    ink.pixels().filter(|pixel| pixel.0[3] > 128).count()
}

#[test]
fn text_becomes_ink_of_the_asked_height_that_grows_with_its_length() {
    let short = render_text("Paid", 80).unwrap();
    let long = render_text("Paid in full", 80).unwrap();
    assert_eq!((short.height(), long.height()), (80, 80));
    assert!(long.width() > short.width() * 2);
    assert!(inked(&short) > 200);
    assert!(inked(&long) > inked(&short));
    assert!(short.pixels().all(|pixel| pixel.0[..3] == [0, 0, 0]));
    assert_eq!(render_text("  Paid  ", 80).unwrap(), short);
}

#[test]
fn tall_and_hanging_letters_are_not_cut_off() {
    let ink = render_text("Ågjpqy|ÉÑ", 120).unwrap();
    let edge = |y: u32| (0..ink.width()).filter(|&x| ink.get_pixel(x, y).0[3] > 0).count();
    assert_eq!(edge(0), 0);
    assert_eq!(edge(ink.height() - 1), 0);
}

#[test]
fn greek_and_cyrillic_are_drawn_and_missing_letters_are_refused() {
    assert!(inked(&render_text("Оплачено 09.12.2026", 64).unwrap()) > 200);
    assert!(inked(&render_text("Εγκρίθηκε", 64).unwrap()) > 200);
    assert_eq!(render_text("承認", 64).unwrap_err(), ImagingError::UnsupportedCharacter);
    assert_eq!(render_text("a\tb", 64).unwrap_err(), ImagingError::UnsupportedCharacter);
    assert_eq!(render_text("   ", 64).unwrap_err(), ImagingError::BadTextLength);
    let long = "a".repeat(MAX_TEXT_CHARS + 1);
    assert_eq!(render_text(&long, 64).unwrap_err(), ImagingError::BadTextLength);
    assert!(render_text(&"W".repeat(MAX_TEXT_CHARS), 64).is_ok());
}
