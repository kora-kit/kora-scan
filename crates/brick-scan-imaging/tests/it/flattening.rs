use brick_scan_imaging::{RgbImage, Surface, estimate_surface, flatten};
use image::Rgb;

const WIDTH: u32 = 1200;
const HEIGHT: u32 = 1600;
const FIRST: u32 = 150;
const GAP: u32 = 48;
const LINES: u32 = 28;

fn written() -> RgbImage {
    RgbImage::from_fn(WIDTH, HEIGHT, |x, y| {
        let line = y.checked_sub(FIRST - 7).map(|down| (down / GAP, down % GAP));
        let inked = match line {
            Some((line, within)) if line < LINES && within < 14 => {
                let word = (x + line * 37) % 140;
                (80..WIDTH - 80).contains(&x) && word < 110 && (x + line * 5) % 9 < 6
            }
            _ => false,
        };
        Rgb(if inked { [30, 30, 35] } else { [235, 233, 228] })
    })
}

fn bent(flat: &RgbImage) -> RgbImage {
    RgbImage::from_fn(WIDTH, HEIGHT, |x, y| {
        let u = 2.0 * f64::from(x) / f64::from(WIDTH) - 1.0;
        let v = f64::from(y) / f64::from(HEIGHT);
        let shift = (0.015 + 0.03 * v) * (u * u - 1.0) * f64::from(HEIGHT);
        let from = (f64::from(y) - shift).round().clamp(0.0, f64::from(HEIGHT - 1)) as u32;
        *flat.get_pixel(x, from)
    })
}

fn wander(page: &RgbImage) -> f64 {
    (0..LINES)
        .map(|line| {
            let middle = FIRST + line * GAP;
            let heights: Vec<f64> = (1..11)
                .filter_map(|band| {
                    let rows = middle - GAP / 2..middle + GAP / 2;
                    let (mut weight, mut moment) = (0.0, 0.0);
                    for y in rows {
                        for x in band * 100..band * 100 + 100 {
                            if page.get_pixel(x, y)[0] < 130 {
                                weight += 1.0;
                                moment += f64::from(y);
                            }
                        }
                    }
                    (weight > 50.0).then(|| moment / weight)
                })
                .collect();
            let lowest = heights.iter().copied().fold(f64::MAX, f64::min);
            let highest = heights.iter().copied().fold(f64::MIN, f64::max);
            highest - lowest
        })
        .fold(0.0, f64::max)
}

#[test]
fn lines_bent_over_a_curve_come_out_level() {
    let curved = bent(&written());
    assert!(wander(&curved) > 10.0, "{}", wander(&curved));
    let surface = estimate_surface(&curved).unwrap();
    let flat = flatten(&curved, &surface);
    assert_eq!(flat.dimensions(), curved.dimensions());
    assert!(wander(&flat) <= 4.0, "{}", wander(&flat));
}

#[test]
fn a_flat_page_stays_as_it_is() {
    let page = written();
    let surface = estimate_surface(&page).unwrap();
    let flat = flatten(&page, &surface);
    assert!(wander(&flat) <= 2.0, "{}", wander(&flat));
    let moved = page
        .pixels()
        .zip(flat.pixels())
        .filter(|(a, b)| (i32::from(a[0]) - i32::from(b[0])).abs() > 60)
        .count();
    assert!(moved * 100 < (WIDTH * HEIGHT) as usize, "{moved}");
}

#[test]
fn a_page_without_lines_gives_no_surface() {
    let blank = RgbImage::from_pixel(WIDTH, HEIGHT, Rgb([235, 233, 228]));
    assert_eq!(estimate_surface(&blank), None);
    let one_line = RgbImage::from_fn(WIDTH, HEIGHT, |x, y| {
        Rgb(if (800..814).contains(&y) && x % 9 < 6 {
            [30, 30, 35]
        } else {
            [235, 233, 228]
        })
    });
    assert_eq!(estimate_surface(&one_line), None);
    let blot = RgbImage::from_fn(WIDTH, HEIGHT, |x, y| {
        let inside = (i64::from(x) - 600).pow(2) + (i64::from(y) - 800).pow(2) < 300 * 300;
        Rgb(if inside { [30, 30, 35] } else { [235, 233, 228] })
    });
    assert_eq!(estimate_surface(&blot), None);
}

#[test]
fn an_empty_surface_changes_nothing() {
    let page = written();
    assert_eq!(flatten(&page, &Surface::default()), page);
}
