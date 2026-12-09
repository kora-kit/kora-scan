use std::collections::BTreeSet;

use brick_scan_imaging::{Look, RgbImage, render_look, rotate_quarter_turns};
use image::Rgb;

use crate::scene::{INK, PAPER, lum};

const W: u32 = 600;
const H: u32 = 800;

fn is_word(x: u32, y: u32) -> bool {
    let (line, word) = ((y + 40) % 28, (x + 20) % 50);
    (40..H - 40).contains(&y) && (30..W - 30).contains(&x) && line < 8 && word < 36
}

fn lit(rgb: [u8; 3], light: f64) -> Rgb<u8> {
    Rgb(rgb.map(|v| (f64::from(v) * light).round() as u8))
}

fn shadowed_page() -> RgbImage {
    RgbImage::from_fn(W, H, |x, y| {
        let light = 1.0 - 0.55 * f64::from(x) / f64::from(W) - 0.1 * f64::from(y) / f64::from(H);
        lit(if is_word(x, y) { INK } else { PAPER }, light)
    })
}

fn clean_page() -> RgbImage {
    RgbImage::from_fn(W, H, |x, y| Rgb(if is_word(x, y) { INK } else { PAPER }))
}

struct Stats {
    background_spread: f64,
    contrast_per_band: Vec<f64>,
}

fn stats(page: &RgbImage) -> Stats {
    let bands = 4;
    let mut paper = vec![(0.0, 0.0_f64); bands];
    let mut ink = vec![(0.0, 0.0_f64); bands];
    let mut paper_values = Vec::new();
    for (x, y, p) in page.enumerate_pixels() {
        let band = (x * bands as u32 / W) as usize;
        let v = lum(p.0);
        let near_word = (x.saturating_sub(2)..=x + 2).any(|nx| (y.saturating_sub(2)..=y + 2).any(|ny| is_word(nx, ny)));
        if is_word(x, y) {
            ink[band].0 += v;
            ink[band].1 += 1.0;
        } else if !near_word {
            paper[band].0 += v;
            paper[band].1 += 1.0;
            paper_values.push(v);
        }
    }
    paper_values.sort_by(f64::total_cmp);
    let pick = |q: f64| paper_values[((paper_values.len() - 1) as f64 * q) as usize];
    Stats {
        background_spread: pick(0.98) - pick(0.02),
        contrast_per_band: (0..bands)
            .map(|b| paper[b].0 / paper[b].1 - ink[b].0 / ink[b].1)
            .collect(),
    }
}

#[test]
fn cleaning_a_shadowed_page_evens_the_background_without_losing_contrast() {
    let page = shadowed_page();
    let before = stats(&page);
    for look in [Look::ShadowFree, Look::CleanColour, Look::Greyscale] {
        let after = stats(&render_look(&page, look));
        assert!(after.background_spread < before.background_spread / 2.0, "{look:?}");
        for (b, a) in before.contrast_per_band.iter().zip(&after.contrast_per_band) {
            assert!(a >= b, "{look:?}: contrast {a} below {b}");
        }
    }
}

#[test]
fn an_already_clean_page_keeps_at_least_its_contrast() {
    let page = clean_page();
    let before = stats(&page);
    for look in [Look::CleanColour, Look::Greyscale, Look::BlackWhite] {
        let after = stats(&render_look(&page, look));
        for (b, a) in before.contrast_per_band.iter().zip(&after.contrast_per_band) {
            assert!(a >= b, "{look:?}");
        }
    }
}

#[test]
fn black_and_white_holds_exactly_two_pixel_values() {
    let values: BTreeSet<[u8; 3]> = render_look(&shadowed_page(), Look::BlackWhite)
        .pixels()
        .map(|p| p.0)
        .collect();
    assert_eq!(values, BTreeSet::from([[0, 0, 0], [255, 255, 255]]));
}

#[test]
fn black_and_white_keeps_thin_strokes_whole_and_filled_areas_solid() {
    let page = RgbImage::from_fn(W, H, |x, y| {
        let light = 1.0 - 0.4 * f64::from(y) / f64::from(H);
        let filled = (100..300).contains(&x) && (100..320).contains(&y);
        let hairline = y == 500 && (50..550).contains(&x);
        let diagonal = (400..700).contains(&y) && x == y - 300;
        lit(
            if filled || hairline || diagonal {
                [60, 60, 66]
            } else {
                PAPER
            },
            light,
        )
    });
    let bw = render_look(&page, Look::BlackWhite);
    let black = |x: u32, y: u32| bw.get_pixel(x, y).0 == [0, 0, 0];
    assert!((50..550).all(|x| black(x, 500)), "hairline broken");
    assert!((400..700).all(|y| black(y - 300, y)), "diagonal broken");
    assert!(
        (103..297).all(|x| (103..317).all(|y| black(x, y))),
        "filled area turned hollow"
    );
}

#[test]
fn ink_keeps_its_colour_in_the_cleaned_colour_look() {
    let red = [190, 40, 40];
    let blue = [40, 60, 180];
    let page = RgbImage::from_fn(W, H, |x, y| {
        let light = 1.0 - 0.4 * f64::from(x) / f64::from(W);
        let ink = if x < W / 2 { red } else { blue };
        lit(if is_word(x, y) { ink } else { PAPER }, light)
    });
    let cleaned = render_look(&page, Look::CleanColour);
    for (x, y, p) in cleaned
        .enumerate_pixels()
        .filter(|(x, y, _)| is_word(*x, *y))
        .step_by(97)
    {
        let [r, g, b] = p.0.map(i32::from);
        if x < W / 2 {
            assert!(r > g + 60 && r > b + 60, "red at {x},{y} became {:?}", p.0);
        } else {
            assert!(b > r + 60 && b > g + 40, "blue at {x},{y} became {:?}", p.0);
        }
    }
}

#[test]
fn greyscale_has_no_colour_left() {
    assert!(
        render_look(&shadowed_page(), Look::Greyscale)
            .pixels()
            .all(|p| p.0[0] == p.0[1] && p.0[1] == p.0[2])
    );
}

#[test]
fn a_look_rendered_after_other_looks_equals_the_look_rendered_straight_from_the_original() {
    let original = shadowed_page();
    let looks = [
        Look::Original,
        Look::ShadowFree,
        Look::CleanColour,
        Look::Greyscale,
        Look::BlackWhite,
    ];
    let direct: Vec<RgbImage> = looks.iter().map(|&look| render_look(&original, look)).collect();
    for sequence in [[3, 1, 4, 0], [2, 4, 1, 3], [0, 3, 1, 1]] {
        for index in sequence {
            assert_eq!(render_look(&original, looks[index]), direct[index]);
        }
    }
}

#[test]
fn four_quarter_turns_give_back_the_starting_image() {
    let page = shadowed_page();
    let mut turned = page.clone();
    for _ in 0..4 {
        turned = rotate_quarter_turns(&turned, 1);
    }
    assert_eq!(turned, page);
    assert_eq!(rotate_quarter_turns(&page, 4), page);
    assert_eq!(
        rotate_quarter_turns(&page, 2),
        rotate_quarter_turns(&rotate_quarter_turns(&page, 1), 1)
    );
    assert_eq!(rotate_quarter_turns(&page, 1).dimensions(), (H, W));
}

#[test]
fn the_shadow_free_look_keeps_tinted_paper_tinted() {
    let cream = [236, 222, 186];
    let page = RgbImage::from_fn(W, H, |x, y| {
        let light = 1.0 - 0.5 * f64::from(x) / f64::from(W);
        lit(if is_word(x, y) { INK } else { cream }, light)
    });
    let even = render_look(&page, Look::ShadowFree);
    let samples: Vec<[u8; 3]> = [(40, 20), (W / 2, 20), (W - 40, 20), (W - 40, H - 20)]
        .iter()
        .map(|&(x, y)| even.get_pixel(x, y).0)
        .collect();
    for [r, g, b] in &samples {
        assert!(i32::from(*r) - i32::from(*b) > 30, "paper lost its tint: {samples:?}");
        assert!(*r < 250 && *g < 245, "paper was pushed to white: {samples:?}");
    }
    let lightest = samples.iter().map(|p| lum(*p)).fold(f64::MIN, f64::max);
    let darkest = samples.iter().map(|p| lum(*p)).fold(f64::MAX, f64::min);
    assert!(lightest - darkest < 12.0, "shadow left: {samples:?}");
}
