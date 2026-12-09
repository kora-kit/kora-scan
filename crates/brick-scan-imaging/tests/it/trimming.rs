use brick_scan_imaging::{
    Finish, Look, MIN_TRIM_FRACTION, Retouch, RgbImage, Trim, TrimProblem, render_finished, render_page,
    rotate_quarter_turns, trim_page,
};
use image::Rgb;

fn page() -> RgbImage {
    RgbImage::from_fn(400, 600, |x, y| {
        Rgb([(x % 256) as u8, (y % 256) as u8, ((x + y) % 256) as u8])
    })
}

const MIDDLE: Trim = Trim {
    x: 0.25,
    y: 0.1,
    width: 0.5,
    height: 0.6,
};

fn finished(trim: Option<Trim>, quarter_turns: u8) -> RgbImage {
    render_finished(
        &page(),
        None,
        Look::Original,
        quarter_turns,
        None,
        &Retouch::default(),
        &Finish {
            trim,
            ..Finish::default()
        },
    )
    .unwrap()
}

#[test]
fn a_trim_keeps_exactly_the_chosen_part_of_the_page() {
    let trimmed = finished(Some(MIDDLE), 0);
    assert_eq!((trimmed.width(), trimmed.height()), (200, 360));
    assert_eq!(trimmed.get_pixel(0, 0), page().get_pixel(100, 60));
    assert_eq!(trimmed.get_pixel(199, 359), page().get_pixel(299, 419));
}

#[test]
fn no_trim_and_a_whole_page_trim_give_the_whole_page() {
    let whole = render_page(&page(), None, Look::Original, 0, None, &Retouch::default()).unwrap();
    assert_eq!(finished(None, 0), whole);
    assert_eq!(finished(Some(Trim::WHOLE), 0), whole);
}

#[test]
fn rotation_turns_the_trimmed_page() {
    for turns in 1..4 {
        assert_eq!(
            finished(Some(MIDDLE), turns),
            rotate_quarter_turns(&finished(Some(MIDDLE), 0), turns)
        );
    }
}

#[test]
fn a_turned_trim_on_a_turned_page_keeps_the_same_content() {
    for turns in 0..4 {
        let turned_page = rotate_quarter_turns(&page(), turns);
        assert_eq!(
            trim_page(&turned_page, &MIDDLE.turned(turns)),
            rotate_quarter_turns(&trim_page(&page(), &MIDDLE), turns)
        );
    }
}

#[test]
fn a_trim_below_the_readable_minimum_is_refused() {
    let thin = Trim {
        width: MIN_TRIM_FRACTION / 2.0,
        ..MIDDLE
    };
    assert_eq!(thin.validate(400, 600), Err(TrimProblem::TooSmall));
    assert_eq!(MIDDLE.validate(400, 600), Ok(()));
    assert_eq!(MIDDLE.validate(40, 60), Err(TrimProblem::TooSmall));
}

#[test]
fn a_trim_reaching_outside_the_page_is_refused() {
    let outside = Trim { x: 0.6, ..MIDDLE };
    assert_eq!(outside.validate(400, 600), Err(TrimProblem::OutsidePage));
    let broken = Trim { x: f64::NAN, ..MIDDLE };
    assert_eq!(broken.validate(400, 600), Err(TrimProblem::OutsidePage));
}
