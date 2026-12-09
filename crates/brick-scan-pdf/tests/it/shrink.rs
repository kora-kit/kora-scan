use brick_scan_pdf::{Shrink, inspect, render_page, shrink_images};
use lopdf::{Document, Object};
use miniz_oxide::deflate::compress_to_vec_zlib;
use pdf_writer::{Content, Filter, Finish, Name, Pdf, Rect, Ref};

const SIDE: u32 = 1200;

fn speckled(seed: u32) -> Vec<u8> {
    let mut state = seed;
    (0..SIDE * SIDE * 3)
        .map(|i| {
            state = state.wrapping_mul(1_103_515_245).wrapping_add(12_345);
            let base = if (i / 3) % SIDE < SIDE / 2 { 200 } else { 60 };
            base + (state >> 28) as u8
        })
        .collect()
}

fn photo_pdf(with_mask: bool) -> Vec<u8> {
    let mut pdf = Pdf::new();
    let (catalog, tree, page_id, content, image, mask) = (
        Ref::new(1),
        Ref::new(2),
        Ref::new(3),
        Ref::new(4),
        Ref::new(5),
        Ref::new(6),
    );
    pdf.catalog(catalog).pages(tree);
    pdf.pages(tree).kids([page_id]).count(1);
    let mut page = pdf.page(page_id);
    page.media_box(Rect::new(0.0, 0.0, 600.0, 600.0))
        .parent(tree)
        .contents(content);
    page.resources().x_objects().pair(Name(b"Im1"), image);
    page.finish();
    let mut drawing = Content::new();
    drawing
        .save_state()
        .transform([500.0, 0.0, 0.0, 500.0, 50.0, 50.0])
        .x_object(Name(b"Im1"))
        .restore_state();
    drawing
        .set_fill_rgb(0.0, 0.0, 1.0)
        .rect(0.0, 0.0, 20.0, 20.0)
        .fill_nonzero();
    pdf.stream(content, &drawing.finish());
    let pixels = compress_to_vec_zlib(&speckled(7), 6);
    let mut xobject = pdf.image_xobject(image, &pixels);
    xobject.filter(Filter::FlateDecode);
    xobject.width(SIDE as i32).height(SIDE as i32).bits_per_component(8);
    xobject.color_space().device_rgb();
    if with_mask {
        xobject.s_mask(mask);
    }
    xobject.finish();
    if with_mask {
        let alpha = compress_to_vec_zlib(&vec![255_u8; (SIDE * SIDE) as usize], 6);
        let mut soft = pdf.image_xobject(mask, &alpha);
        soft.filter(Filter::FlateDecode);
        soft.width(SIDE as i32).height(SIDE as i32).bits_per_component(8);
        soft.color_space().device_gray();
        soft.finish();
    }
    pdf.finish()
}

fn image_streams(bytes: &[u8]) -> Vec<(i64, i64, Vec<u8>)> {
    let document = Document::load_mem(bytes).unwrap();
    document
        .objects
        .values()
        .filter_map(|object| match object {
            Object::Stream(stream)
                if stream
                    .dict
                    .get(b"Subtype")
                    .and_then(Object::as_name)
                    .is_ok_and(|n| n == b"Image") =>
            {
                Some((
                    stream.dict.get(b"Width").unwrap().as_i64().unwrap(),
                    stream.dict.get(b"Height").unwrap().as_i64().unwrap(),
                    stream.dict.get(b"Filter").unwrap().as_name().unwrap_or(b"").to_vec(),
                ))
            }
            _ => None,
        })
        .collect()
}

#[test]
fn a_photo_inside_a_pdf_is_made_smaller_and_still_draws() {
    let original = photo_pdf(false);
    let smaller = shrink_images(
        &original,
        Shrink {
            max_side: 600,
            quality: 50,
        },
    )
    .unwrap();
    assert!(
        smaller.len() * 3 < original.len(),
        "{} vs {}",
        smaller.len(),
        original.len()
    );
    assert_eq!(image_streams(&smaller), vec![(600, 600, b"DCTDecode".to_vec())]);
    assert_eq!(inspect(&smaller, 10).unwrap().pages.len(), 1);
    let page = render_page(&smaller, 0, 300).unwrap();
    let light = page.get_pixel(60, 150);
    let dark = page.get_pixel(240, 150);
    assert!(light.0[0] > 150 && dark.0[0] < 130, "{light:?} {dark:?}");
    let corner = page.get_pixel(3, 297);
    assert!(corner.0[2] > 200 && corner.0[0] < 60, "{corner:?}");
}

#[test]
fn a_soft_mask_is_left_as_it_was() {
    let shrunk = shrink_images(
        &photo_pdf(true),
        Shrink {
            max_side: 600,
            quality: 50,
        },
    )
    .unwrap();
    let mut images = image_streams(&shrunk);
    images.sort();
    assert_eq!(
        images,
        vec![
            (600, 600, b"DCTDecode".to_vec()),
            (SIDE as i64, SIDE as i64, b"FlateDecode".to_vec())
        ]
    );
}

#[test]
fn a_pdf_without_pictures_keeps_its_drawing() {
    let plain = crate::fixtures::red_box_pdf(2, 300.0, 400.0);
    let shrunk = shrink_images(
        &plain,
        Shrink {
            max_side: 600,
            quality: 50,
        },
    )
    .unwrap();
    assert_eq!(inspect(&shrunk, 10).unwrap().pages.len(), 2);
    assert_eq!(
        render_page(&shrunk, 1, 200).unwrap(),
        render_page(&plain, 1, 200).unwrap()
    );
}
