use brick_scan_imaging::{CornerProblem, ImagingError, Point, Quad, RgbImage, rectify};
use image::Rgb;

use crate::scene::{A4, Camera, Pose, lum, ruled_grid};

const CELLS: usize = 10;

fn dark_centres(values: impl Iterator<Item = f64>, length: usize) -> Vec<f64> {
    let margin = length as f64 * 0.03;
    let mut centres = Vec::new();
    let mut run: Option<(usize, usize)> = None;
    for (i, v) in values.enumerate().chain(std::iter::once((length, 255.0))) {
        match (v < 128.0, run) {
            (true, None) => run = Some((i, i)),
            (true, Some((start, _))) => run = Some((start, i)),
            (false, Some((start, end))) => {
                let centre = (start + end) as f64 / 2.0 + 0.5;
                if centre > margin && centre < length as f64 - margin {
                    centres.push(centre);
                }
                run = None;
            }
            (false, None) => {}
        }
    }
    centres
}

fn assert_lines_straight_and_even(page: &RgbImage) {
    let (w, h) = (page.width() as usize, page.height() as usize);
    let between = |k: usize, length: usize| ((k as f64 + 0.5) / CELLS as f64 * length as f64) as u32;
    for k in [1, 4, 7] {
        let row = between(k, h);
        let centres = dark_centres((0..w).map(|x| lum(page.get_pixel(x as u32, row).0)), w);
        assert_eq!(centres.len(), CELLS - 1, "row {row}: {centres:?}");
        for (i, c) in centres.iter().enumerate() {
            let ideal = (i + 1) as f64 / CELLS as f64 * w as f64;
            assert!(
                (c - ideal).abs() <= 0.015 * w as f64,
                "row {row} line {i}: {c} vs {ideal}"
            );
        }
        let column = between(k, w);
        let centres = dark_centres((0..h).map(|y| lum(page.get_pixel(column, y as u32).0)), h);
        assert_eq!(centres.len(), CELLS - 1, "column {column}: {centres:?}");
        for (i, c) in centres.iter().enumerate() {
            let ideal = (i + 1) as f64 / CELLS as f64 * h as f64;
            assert!(
                (c - ideal).abs() <= 0.015 * h as f64,
                "column {column} line {i}: {c} vs {ideal}"
            );
        }
    }
}

#[test]
fn a_photographed_grid_comes_out_straight_evenly_spaced_and_in_proportion() {
    let camera = Camera::phone();
    for (tilt_degrees, swing_degrees, turn_degrees) in [
        (0.0, 0.0, 0.0),
        (25.0, 0.0, 10.0),
        (45.0, 0.0, 0.0),
        (-40.0, 0.0, -15.0),
        (25.0, 25.0, 5.0),
        (-20.0, -30.0, 0.0),
    ] {
        let pose = Pose {
            tilt_degrees,
            swing_degrees,
            turn_degrees,
            distance: 430.0,
        };
        let photo = camera.photograph(&pose, A4, ruled_grid(A4, CELLS, 3.2));
        let page = rectify(&photo, &camera.page_corners(&pose, A4)).unwrap();
        assert_lines_straight_and_even(&page);
        let proportion = f64::from(page.width()) / f64::from(page.height());
        let expected = A4.0 / A4.1;
        assert!(
            (proportion / expected - 1.0).abs() <= 0.03,
            "tilt {tilt_degrees}: {proportion}"
        );
    }
}

#[test]
fn the_result_has_no_more_pixels_than_the_region_it_came_from() {
    let camera = Camera::phone();
    let photo = RgbImage::from_pixel(camera.width, camera.height, Rgb([200, 200, 200]));
    for tilt_degrees in [0.0, 30.0, 45.0] {
        let pose = Pose {
            tilt_degrees,
            turn_degrees: 12.0,
            swing_degrees: 0.0,
            distance: 430.0,
        };
        let corners = camera.page_corners(&pose, A4);
        let page = rectify(&photo, &corners).unwrap();
        let pixels = f64::from(page.width()) * f64::from(page.height());
        assert!(pixels <= corners.area() + f64::from(page.width() + page.height()));
    }
    let skewed = Quad::new(
        Point::new(50.0, 40.0),
        Point::new(400.0, 120.0),
        Point::new(420.0, 600.0),
        Point::new(70.0, 520.0),
    );
    let page = rectify(&photo, &skewed).unwrap();
    assert!(
        f64::from(page.width()) * f64::from(page.height()) <= skewed.area() + f64::from(page.width() + page.height())
    );
}

#[test]
fn invalid_corners_are_rejected_with_their_reason() {
    let photo = RgbImage::from_pixel(400, 300, Rgb([200, 200, 200]));
    let p = Point::new;
    let cases = [
        (
            Quad::new(p(10.0, 10.0), p(390.0, 10.0), p(390.0, 290.0), p(10.0, f64::NAN)),
            CornerProblem::NotFinite,
        ),
        (
            Quad::new(p(-1.0, 10.0), p(390.0, 10.0), p(390.0, 290.0), p(10.0, 290.0)),
            CornerProblem::OutsideImage,
        ),
        (
            Quad::new(p(10.0, 10.0), p(390.0, 10.0), p(390.0, 301.0), p(10.0, 290.0)),
            CornerProblem::OutsideImage,
        ),
        (
            Quad::new(p(10.0, 10.0), p(390.0, 290.0), p(390.0, 10.0), p(10.0, 290.0)),
            CornerProblem::NotConvex,
        ),
        (
            Quad::new(p(10.0, 10.0), p(10.0, 290.0), p(390.0, 290.0), p(390.0, 10.0)),
            CornerProblem::NotConvex,
        ),
        (
            Quad::new(p(10.0, 10.0), p(200.0, 150.0), p(390.0, 10.0), p(200.0, 290.0)),
            CornerProblem::NotConvex,
        ),
        (
            Quad::new(p(10.0, 10.0), p(30.0, 10.0), p(30.0, 30.0), p(10.0, 30.0)),
            CornerProblem::TooSmall,
        ),
    ];
    for (corners, problem) in cases {
        assert_eq!(
            rectify(&photo, &corners),
            Err(ImagingError::InvalidCorners(problem)),
            "{corners:?}"
        );
    }
}

#[test]
fn default_and_full_image_corners_are_always_valid() {
    for (w, h) in [(1, 1), (10, 10), (4000, 3000), (3, 9000)] {
        Quad::full_image(w, h).validate(w, h).unwrap();
        Quad::default_corners(w, h).validate(w, h).unwrap();
    }
}
