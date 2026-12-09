use brick_scan_pdf::{PdfError, PickedPage, assemble, inspect, render_page};
use lopdf::Document;

use crate::fixtures::{box_pdf, red_box_pdf};

fn pick(source: usize, index: usize, quarter_turns: u8) -> PickedPage {
    PickedPage {
        source,
        index,
        quarter_turns,
    }
}

#[test]
fn chosen_pages_from_several_pdfs_come_out_in_the_asked_order_and_turn() {
    let red = red_box_pdf(3, 200.0, 100.0);
    let blue = box_pdf(1, 300.0, 100.0, [0.0, 0.0, 1.0]);
    let out = assemble(&[&red, &blue], &[pick(1, 0, 0), pick(0, 2, 1), pick(0, 0, 0)]).unwrap();
    let sizes: Vec<(f32, f32)> = inspect(&out, 10)
        .unwrap()
        .pages
        .iter()
        .map(|page| (page.width, page.height))
        .collect();
    assert_eq!(sizes, [(300.0, 100.0), (100.0, 200.0), (200.0, 100.0)]);
    let first = render_page(&out, 0, 300).unwrap();
    let left = first.get_pixel(10, 50).0;
    assert!(left[2] > 200 && left[0] < 60, "{left:?}");
}

#[test]
fn copied_pages_keep_their_drawing_instead_of_becoming_images() {
    let red = red_box_pdf(2, 200.0, 100.0);
    let out = assemble(&[&red], &[pick(0, 1, 0)]).unwrap();
    let document = Document::load_mem(&out).unwrap();
    assert_eq!(document.get_pages().len(), 1);
    let has_image = document.objects.values().any(|object| {
        object.as_stream().is_ok_and(|stream| {
            stream
                .dict
                .get(b"Subtype")
                .is_ok_and(|kind| kind.as_name().is_ok_and(|n| n == b"Image"))
        })
    });
    assert!(!has_image);
    assert!(out.len() < red.len() * 2);
}

#[test]
fn a_page_that_is_not_in_its_pdf_is_refused() {
    let red = red_box_pdf(1, 100.0, 100.0);
    assert_eq!(
        assemble(&[&red], &[pick(0, 3, 0)]),
        Err(PdfError::PageMissing { index: 3 })
    );
    assert_eq!(assemble(&[&red], &[]), Err(PdfError::NoPages));
}
