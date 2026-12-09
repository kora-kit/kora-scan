use brick_scan_pdf::{MAX_PASSWORD_BYTES, PdfError, inspect, protect};
use lopdf::{Document, LoadOptions, Object};

use crate::fixtures::red_box_pdf;

const KEY: [u8; 32] = [42; 32];

#[test]
fn a_protected_pdf_opens_only_with_its_password_and_uses_aes_256() {
    let plain = red_box_pdf(3, 300.0, 400.0);
    let locked = protect(&plain, "correct horse ✓", &KEY).unwrap();
    assert_eq!(inspect(&locked, 10).unwrap_err(), PdfError::Protected);
    let document = Document::load_mem(&locked).unwrap();
    let encrypt = document.get_encrypted().unwrap();
    assert_eq!(encrypt.get(b"V").and_then(Object::as_i64).unwrap(), 5);
    assert_eq!(encrypt.get(b"R").and_then(Object::as_i64).unwrap(), 6);
    assert!(Document::load_mem_with_options(&locked, LoadOptions::with_password("wrong")).is_err());
    let opened = Document::load_mem_with_options(&locked, LoadOptions::with_password("correct horse ✓")).unwrap();
    assert_eq!(opened.get_pages().len(), 3);
}

#[test]
fn the_password_never_appears_in_the_file() {
    let locked = protect(&red_box_pdf(1, 300.0, 400.0), "zebra-umbrella-42", &KEY).unwrap();
    assert!(!locked.windows(17).any(|w| w == b"zebra-umbrella-42"));
}

#[test]
fn an_empty_or_overlong_password_is_refused_rather_than_ignored() {
    let plain = red_box_pdf(1, 300.0, 400.0);
    assert_eq!(protect(&plain, "", &KEY).unwrap_err(), PdfError::BadPassword);
    let long = "a".repeat(MAX_PASSWORD_BYTES + 1);
    assert_eq!(protect(&plain, &long, &KEY).unwrap_err(), PdfError::BadPassword);
}
