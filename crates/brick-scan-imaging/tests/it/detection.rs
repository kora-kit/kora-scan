use brick_scan_imaging::{Quad, RgbImage, detect_page};
use image::Rgb;

use crate::scene::{A4, Camera, PAPER, Pose, TABLE, printed_page};

fn poses() -> Vec<Pose> {
    [
        (0.0, 0.0),
        (0.0, 20.0),
        (30.0, 0.0),
        (30.0, -12.0),
        (45.0, 8.0),
        (-35.0, 15.0),
    ]
    .into_iter()
    .map(|(tilt_degrees, turn_degrees)| Pose {
        tilt_degrees,
        turn_degrees,
        swing_degrees: 0.0,
        distance: 430.0,
    })
    .collect()
}

fn worst_corner_error(found: &Quad, truth: &Quad) -> f64 {
    found
        .corners()
        .iter()
        .zip(truth.corners())
        .map(|(a, b)| a.distance(b))
        .fold(0.0, f64::max)
}

#[test]
fn photographed_pages_yield_their_corners_within_two_percent_of_the_diagonal() {
    let camera = Camera::phone();
    let diagonal = f64::from(camera.width).hypot(f64::from(camera.height));
    for pose in poses() {
        let truth = camera.page_corners(&pose, A4);
        truth.validate(camera.width, camera.height).unwrap();
        let photo = camera.photograph(&pose, A4, printed_page);
        let found = detect_page(&photo).unwrap_or_else(|| panic!("no page at tilt {}", pose.tilt_degrees));
        let error = worst_corner_error(&found, &truth);
        assert!(
            error <= 0.02 * diagonal,
            "tilt {} turn {}: off by {error:.1} px",
            pose.tilt_degrees,
            pose.turn_degrees
        );
    }
}

#[test]
fn a_dark_page_on_a_light_table_is_found_too() {
    let camera = Camera::phone();
    let pose = Pose {
        tilt_degrees: 20.0,
        turn_degrees: 10.0,
        swing_degrees: 0.0,
        distance: 430.0,
    };
    let photo = camera.photograph(&pose, A4, printed_page);
    let inverted = RgbImage::from_fn(photo.width(), photo.height(), |x, y| {
        Rgb(photo.get_pixel(x, y).0.map(|v| 255 - v))
    });
    let found = detect_page(&inverted).unwrap();
    let truth = camera.page_corners(&pose, A4);
    let diagonal = f64::from(camera.width).hypot(f64::from(camera.height));
    assert!(worst_corner_error(&found, &truth) <= 0.02 * diagonal);
}

#[test]
fn a_frame_with_no_page_finds_none() {
    let plain = RgbImage::from_pixel(480, 640, Rgb(TABLE));
    assert_eq!(detect_page(&plain), None);
    let paper_only = RgbImage::from_fn(480, 640, |x, y| {
        Rgb(printed_page(f64::from(x) * 0.43, f64::from(y) * 0.46))
    });
    assert_eq!(detect_page(&paper_only), None);
    let tiny = RgbImage::from_pixel(4, 4, Rgb(PAPER));
    assert_eq!(detect_page(&tiny), None);
}

#[test]
fn a_round_shape_is_not_taken_for_a_page() {
    let disc = RgbImage::from_fn(480, 640, |x, y| {
        let (dx, dy) = (f64::from(x) - 240.0, f64::from(y) - 320.0);
        Rgb(if dx.hypot(dy) < 180.0 { PAPER } else { TABLE })
    });
    assert_eq!(detect_page(&disc), None);
}

#[test]
fn found_corners_are_inside_convex_and_start_top_left_clockwise() {
    let camera = Camera::phone();
    for pose in poses() {
        let photo = camera.photograph(&pose, A4, printed_page);
        let found = detect_page(&photo).unwrap();
        found.validate(photo.width(), photo.height()).unwrap();
        let [tl, tr, br, bl] = found.corners();
        assert!(tl.x + tl.y <= tr.x + tr.y && tl.x + tl.y <= bl.x + bl.y && tl.x + tl.y <= br.x + br.y);
    }
}
