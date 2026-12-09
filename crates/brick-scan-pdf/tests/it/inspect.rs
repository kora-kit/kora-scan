use brick_scan_pdf::{PdfError, inspect};

use crate::fixtures::{encrypted, red_box_pdf};

#[test]
fn a_pdf_lists_each_page_with_its_size() {
    let outline = inspect(&red_box_pdf(3, 200.0, 100.0), 10).unwrap();
    assert_eq!(outline.pages.len(), 3);
    assert!(
        outline
            .pages
            .iter()
            .all(|page| page.width == 200.0 && page.height == 100.0)
    );
}

#[test]
fn a_pdf_over_the_page_limit_is_refused_before_rendering() {
    assert_eq!(
        inspect(&red_box_pdf(4, 100.0, 100.0), 3),
        Err(PdfError::TooManyPages { pages: 4, limit: 3 })
    );
}

#[test]
fn bytes_that_are_not_a_pdf_are_refused_as_such() {
    assert_eq!(inspect(b"\x89PNG\r\n\x1a\n not a pdf", 10), Err(PdfError::NotPdf));
}

#[test]
fn a_truncated_pdf_is_refused_as_damaged() {
    let whole = red_box_pdf(1, 100.0, 100.0);
    let cut = &whole[..12];
    assert_eq!(inspect(cut, 10), Err(PdfError::Damaged));
}

#[test]
fn an_encrypted_pdf_is_refused_with_or_without_an_open_password() {
    let plain = red_box_pdf(1, 100.0, 100.0);
    assert_eq!(inspect(&encrypted(&plain, "secret"), 10), Err(PdfError::Protected));
    assert_eq!(inspect(&encrypted(&plain, ""), 10), Err(PdfError::Protected));
}
