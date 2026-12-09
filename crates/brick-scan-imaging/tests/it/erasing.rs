use brick_scan_imaging::{EraseStroke, RgbImage, erase_coverage, fill_erased};
use image::Rgb;

fn paper(width: u32, height: u32) -> RgbImage {
    RgbImage::from_fn(width, height, |x, y| {
        let grain = ((x * 7 + y * 13) % 5) as u8;
        let shade = 200 + (x * 30 / width) as u8 + grain;
        Rgb([shade, shade, shade - 6])
    })
}

fn blob(page: &mut RgbImage, centre: (i64, i64), radius: i64) {
    for y in centre.1 - radius..=centre.1 + radius {
        for x in centre.0 - radius..=centre.0 + radius {
            if (x - centre.0).pow(2) + (y - centre.1).pow(2) <= radius * radius {
                page.put_pixel(x as u32, y as u32, Rgb([30, 20, 25]));
            }
        }
    }
}

fn over(points: &[(f64, f64)], width: f64) -> Vec<EraseStroke> {
    vec![EraseStroke {
        points: points.to_vec(),
        width,
    }]
}

#[test]
fn an_erased_blob_takes_the_shade_of_the_paper_around_it_and_nothing_else_changes() {
    let clean = paper(300, 400);
    let mut page = clean.clone();
    blob(&mut page, (150, 200), 20);
    let dirty = page.clone();
    let strokes = over(&[(0.5, 0.5)], 0.2);
    fill_erased(&mut page, &strokes);
    let mut inside = 0;
    for (x, y, pixel) in page.enumerate_pixels() {
        let distance = ((f64::from(x) + 0.5 - 150.0).powi(2) + (f64::from(y) + 0.5 - 200.0).powi(2)).sqrt();
        if distance <= 30.0 {
            inside += 1;
            let wanted = clean.get_pixel(x, y);
            for channel in 0..3 {
                let gap = (i32::from(pixel[channel]) - i32::from(wanted[channel])).abs();
                assert!(gap <= 20, "{x},{y}: {pixel:?} against {wanted:?}");
            }
        } else {
            assert_eq!(pixel, dirty.get_pixel(x, y), "{x},{y} is outside the mask");
        }
    }
    assert!(inside > 2500);
}

#[test]
fn a_mask_reaching_the_page_edge_is_filled_from_the_side_that_has_paper() {
    let mut page = paper(200, 200);
    for y in 80..120 {
        for x in 0..30 {
            page.put_pixel(x, y, Rgb([190, 120, 100]));
        }
    }
    fill_erased(&mut page, &over(&[(0.0, 0.5), (0.15, 0.5)], 0.3));
    for y in 80..120 {
        for x in 0..30 {
            let pixel = page.get_pixel(x, y);
            assert!(pixel[0] >= 185 && pixel[1] >= 185, "{x},{y}: {pixel:?}");
        }
    }
}

#[test]
fn no_strokes_and_unsound_strokes_leave_the_page_as_it_was() {
    let clean = paper(120, 90);
    let mut page = clean.clone();
    fill_erased(&mut page, &[]);
    fill_erased(&mut page, &over(&[(f64::NAN, 0.5)], 0.1));
    fill_erased(&mut page, &over(&[(0.5, 0.5)], f64::INFINITY));
    assert_eq!(page, clean);
}

#[test]
fn coverage_is_the_share_of_the_page_under_the_strokes() {
    assert_eq!(erase_coverage(&[], 300, 400), 0.0);
    let band = erase_coverage(&over(&[(0.0, 0.5), (1.0, 0.5)], 0.5), 400, 400);
    assert!((band - 0.5).abs() < 0.03, "{band}");
    let all = erase_coverage(&over(&[(0.5, 0.0), (0.5, 1.0)], 2.0), 300, 600);
    assert!(all > 0.99, "{all}");
    let twice = erase_coverage(
        &[
            over(&[(0.0, 0.5), (1.0, 0.5)], 0.5),
            over(&[(0.0, 0.5), (1.0, 0.5)], 0.5),
        ]
        .concat(),
        400,
        400,
    );
    assert!((twice - band).abs() < 1e-9);
}
