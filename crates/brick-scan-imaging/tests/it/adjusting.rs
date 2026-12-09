use std::collections::BTreeSet;

use brick_scan_imaging::{Adjustments, Look, RgbImage, finish_look, look_base, render_adjusted_look, render_look};
use image::Rgb;

use crate::scene::{INK, PAPER, lum};

fn page() -> RgbImage {
    RgbImage::from_fn(300, 400, |x, y| {
        let ink = (40..260).contains(&x) && (40..360).contains(&y) && (y / 6) % 4 == 0 && (x / 9) % 5 != 0;
        let grey = u8::try_from(100 + (x + y) % 60).unwrap();
        Rgb(if ink {
            INK
        } else if x < 20 {
            [grey; 3]
        } else {
            PAPER
        })
    })
}

fn mean(image: &RgbImage) -> f64 {
    image.pixels().map(|p| lum(p.0)).sum::<f64>() / f64::from(image.width() * image.height())
}

fn spread(image: &RgbImage) -> f64 {
    let mut values: Vec<f64> = image.pixels().map(|p| lum(p.0)).collect();
    values.sort_by(f64::total_cmp);
    let pick = |q: f64| values[((values.len() - 1) as f64 * q) as usize];
    pick(0.95) - pick(0.05)
}

fn adjusted(brightness: i32, contrast: i32) -> Adjustments {
    Adjustments::new(brightness, contrast).unwrap()
}

#[test]
fn unchanged_adjustments_give_the_plain_look() {
    for look in [Look::Original, Look::CleanColour, Look::Greyscale, Look::BlackWhite] {
        assert_eq!(
            render_adjusted_look(&page(), look, Adjustments::UNCHANGED),
            render_look(&page(), look)
        );
    }
}

#[test]
fn more_brightness_gives_a_lighter_page_and_less_a_darker_one() {
    let plain = mean(&render_adjusted_look(&page(), Look::Original, Adjustments::UNCHANGED));
    let lighter = mean(&render_adjusted_look(&page(), Look::Original, adjusted(40, 0)));
    let darker = mean(&render_adjusted_look(&page(), Look::Original, adjusted(-40, 0)));
    assert!(lighter > plain && plain > darker, "{darker} {plain} {lighter}");
}

#[test]
fn more_contrast_widens_the_tones_and_less_narrows_them() {
    let plain = spread(&render_adjusted_look(&page(), Look::Greyscale, Adjustments::UNCHANGED));
    let stronger = spread(&render_adjusted_look(&page(), Look::Greyscale, adjusted(0, 30)));
    let weaker = spread(&render_adjusted_look(&page(), Look::Greyscale, adjusted(0, -60)));
    assert!(stronger > plain && plain > weaker, "{weaker} {plain} {stronger}");
}

#[test]
fn black_and_white_stays_two_tone_and_brightness_moves_its_threshold() {
    let white_share = |image: &RgbImage| image.pixels().filter(|p| p.0 == [255; 3]).count();
    let plain = render_adjusted_look(&page(), Look::BlackWhite, Adjustments::UNCHANGED);
    let lighter = render_adjusted_look(&page(), Look::BlackWhite, adjusted(60, 20));
    let darker = render_adjusted_look(&page(), Look::BlackWhite, adjusted(-60, 20));
    for image in [&plain, &lighter, &darker] {
        let tones: BTreeSet<[u8; 3]> = image.pixels().map(|p| p.0).collect();
        assert!(tones.iter().all(|tone| *tone == [0; 3] || *tone == [255; 3]));
    }
    assert!(white_share(&lighter) > white_share(&plain));
    assert!(white_share(&darker) < white_share(&plain));
}

#[test]
fn adjustments_outside_the_range_are_refused() {
    assert!(Adjustments::new(101, 0).is_none());
    assert!(Adjustments::new(0, -101).is_none());
    assert!(Adjustments::new(-100, 100).is_some());
}

const EVERY_LOOK: [Look; 5] = [
    Look::Original,
    Look::ShadowFree,
    Look::CleanColour,
    Look::Greyscale,
    Look::BlackWhite,
];

#[test]
fn a_look_finished_from_its_base_equals_the_one_step_render() {
    for look in EVERY_LOOK {
        let base = look_base(&page(), look);
        for adjustments in [Adjustments::UNCHANGED, adjusted(35, -20), adjusted(-70, 55)] {
            assert_eq!(
                finish_look(&base, adjustments),
                render_adjusted_look(&page(), look, adjustments),
                "{look:?} {adjustments:?}"
            );
        }
    }
}

#[test]
fn only_black_and_white_splits_its_base_at_an_ink_threshold_and_that_base_is_the_grey_page() {
    for look in EVERY_LOOK {
        let base = look_base(&page(), look);
        assert_eq!(base.ink_threshold.is_some(), look == Look::BlackWhite, "{look:?}");
    }
    assert_eq!(
        look_base(&page(), Look::BlackWhite).tones,
        render_look(&page(), Look::Greyscale)
    );
}
