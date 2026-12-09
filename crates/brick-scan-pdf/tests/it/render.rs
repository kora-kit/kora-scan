use brick_scan_pdf::{PdfError, render_page};

use crate::fixtures::red_box_pdf;

#[test]
fn a_page_renders_at_the_asked_size_with_its_content() {
    let image = render_page(&red_box_pdf(1, 200.0, 100.0), 0, 400).unwrap();
    assert_eq!((image.width(), image.height()), (400, 200));
    let left = image.get_pixel(50, 100).0;
    let right = image.get_pixel(350, 100).0;
    assert!(left[0] > 200 && left[1] < 60 && left[2] < 60, "{left:?}");
    assert!(right.iter().all(|channel| *channel > 240), "{right:?}");
}

#[test]
fn a_page_past_the_end_is_refused() {
    assert_eq!(
        render_page(&red_box_pdf(2, 100.0, 100.0), 2, 100),
        Err(PdfError::PageMissing { index: 2 })
    );
}

#[test]
fn text_in_a_standard_font_that_is_not_embedded_is_drawn() {
    let image = render_page(&crate::fixtures::standard_font_text_pdf(), 0, 600).unwrap();
    let dark = image.pixels().filter(|p| p.0.iter().all(|&v| v < 80)).count();
    let share = dark as f64 / f64::from(image.width() * image.height());
    assert!(share > 0.05, "{share}");
}
