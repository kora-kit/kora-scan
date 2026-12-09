use brick_scan_imaging::{Point, Quad, detect_page, find_outline};

use crate::clutter::{Clutter, Subject};

const FILLS: [f64; 5] = [0.25, 0.35, 0.55, 0.75, 0.95];
const WORK_SIDES: [u32; 8] = [280, 320, 334, 384, 400, 420, 480, 640];
const TURNS: [f64; 3] = [0.0, 8.0, 20.0];
const SUBJECTS: [Subject; 2] = [Subject::Card, Subject::Sheet];
const ALLOWED_MISS: f64 = 0.03;

fn miss_of_diagonal(found: &[Point; 4], scene: &Clutter) -> f64 {
    let diagonal = f64::from(scene.width).hypot(f64::from(scene.height));
    let truth = scene.corners().unwrap();
    truth
        .iter()
        .map(|&(x, y)| {
            found
                .iter()
                .map(|p| p.distance(Point::new(x, y)))
                .fold(f64::MAX, f64::min)
        })
        .fold(0.0, f64::max)
        / diagonal
}

fn live_outline(scene: &Clutter) -> Option<[Point; 4]> {
    let quad: Quad = find_outline(&scene.luma(), scene.width, scene.height, scene.width)?;
    let (w, h) = (f64::from(scene.width), f64::from(scene.height));
    Some(quad.corners().map(|p| Point::new(p.x * w, p.y * h)))
}

fn grid(subject: Subject, fills: &[f64]) -> Vec<Clutter> {
    let mut scenes = Vec::new();
    for &fill in fills {
        for side in WORK_SIDES {
            for degrees in TURNS {
                scenes.push(Clutter::live(side, subject, fill, degrees));
            }
        }
    }
    scenes
}

fn failures(scenes: &[Clutter], find: impl Fn(&Clutter) -> Option<[Point; 4]>) -> Vec<String> {
    scenes
        .iter()
        .filter_map(|scene| {
            let what = format!(
                "{:?} fill {} side {} turn {}",
                scene.subject, scene.fill, scene.width, scene.degrees
            );
            match find(scene) {
                None => Some(format!("{what}: nothing found")),
                Some(found) => {
                    let miss = miss_of_diagonal(&found, scene);
                    (miss > ALLOWED_MISS).then(|| format!("{what}: off by {miss:.3} of the diagonal"))
                }
            }
        })
        .collect()
}

fn assert_outlined(scenes: &[Clutter], at_least: usize, find: impl Fn(&Clutter) -> Option<[Point; 4]>) {
    let failed = failures(scenes, find);
    assert!(
        scenes.len() - failed.len() >= at_least,
        "only {} of {} scenes outlined, {at_least} expected:\n{}",
        scenes.len() - failed.len(),
        scenes.len(),
        failed.join("\n")
    );
}

#[test]
fn a_sheet_on_busy_fabric_is_outlined_across_sizes_working_sizes_and_turns() {
    assert_outlined(&grid(Subject::Sheet, &FILLS), 114, live_outline);
}

#[test]
fn a_card_filling_half_the_frame_or_more_is_outlined_on_busy_fabric() {
    assert_outlined(&grid(Subject::Card, &[0.55, 0.75, 0.95]), 64, live_outline);
}

#[test]
fn a_small_card_on_busy_fabric_is_outlined_in_part_of_the_scenes() {
    assert_outlined(&grid(Subject::Card, &[0.25, 0.35]), 19, live_outline);
}

#[test]
fn a_captured_photo_of_busy_fabric_gives_the_corners() {
    let mut scenes = Vec::new();
    for subject in SUBJECTS {
        for fill in FILLS {
            for degrees in TURNS {
                scenes.push(Clutter {
                    height: 900,
                    ..Clutter::live(1200, subject, fill, degrees)
                });
            }
        }
    }
    assert_outlined(&scenes, 26, |scene| {
        detect_page(&scene.photo()).map(|quad| quad.corners())
    });
}

#[test]
fn a_sleeved_card_on_a_plain_desk_is_outlined_at_every_working_size() {
    for fill in [0.35, 0.55] {
        let scenes: Vec<Clutter> = (240..=640)
            .step_by(20)
            .map(|side| Clutter {
                plain: true,
                ..Clutter::live(side, Subject::Card, fill, 3.0)
            })
            .collect();
        assert_outlined(&scenes, scenes.len(), live_outline);
    }
}

#[test]
fn busy_fabric_alone_has_no_outline() {
    for side in WORK_SIDES {
        for seed in 0..12 {
            let scene = Clutter {
                seed,
                ..Clutter::live(side, Subject::Nothing, 0.0, 0.0)
            };
            assert_eq!(
                find_outline(&scene.luma(), scene.width, scene.height, scene.width),
                None,
                "side {side} seed {seed}"
            );
        }
    }
    let photo = Clutter {
        height: 900,
        ..Clutter::live(1200, Subject::Nothing, 0.0, 0.0)
    }
    .photo();
    assert_eq!(detect_page(&photo), None);
}
