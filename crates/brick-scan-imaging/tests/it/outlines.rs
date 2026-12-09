use brick_scan_imaging::{Point, Quad, RgbImage, detect_page, find_outline};
use image::Rgb;

type Corners = [(f64, f64); 4];
type Ground = Box<dyn Fn(f64, f64) -> f64>;

struct Scene {
    width: u32,
    height: u32,
    shape: Corners,
    inside: Box<dyn Fn(f64, f64, f64) -> f64>,
    outside: Ground,
}

fn grain(x: u32, y: u32, seed: u32) -> f64 {
    let mut state = x
        .wrapping_mul(0x9E37_79B1)
        .wrapping_add(y.wrapping_mul(0x85EB_CA77))
        .wrapping_add(seed.wrapping_mul(0xC2B2_AE3D));
    for _ in 0..3 {
        state = state.wrapping_mul(1_664_525).wrapping_add(1_013_904_223);
        state ^= state >> 15;
    }
    f64::from(state >> 8) / f64::from(1_u32 << 24) - 0.5
}

fn turned(centre: (f64, f64), half: (f64, f64), degrees: f64) -> Corners {
    let (sin, cos) = degrees.to_radians().sin_cos();
    [(-1.0, -1.0), (1.0, -1.0), (1.0, 1.0), (-1.0, 1.0)].map(|(sx, sy)| {
        let (x, y) = (sx * half.0, sy * half.1);
        (centre.0 + x * cos - y * sin, centre.1 + x * sin + y * cos)
    })
}

fn depth_inside(shape: &Corners, x: f64, y: f64) -> f64 {
    (0..4)
        .map(|i| {
            let (a, b) = (shape[i], shape[(i + 1) % 4]);
            let length = (b.0 - a.0).hypot(b.1 - a.1);
            ((b.0 - a.0) * (y - a.1) - (b.1 - a.1) * (x - a.0)) / length
        })
        .fold(f64::MAX, f64::min)
}

impl Scene {
    fn plain(width: u32, height: u32, shape: Corners, page: f64, desk: f64) -> Self {
        Self {
            width,
            height,
            shape,
            inside: Box::new(move |_, _, _| page),
            outside: Box::new(move |_, _| desk),
        }
    }

    fn light(&self, x: f64, y: f64) -> f64 {
        let depth = depth_inside(&self.shape, x, y);
        if depth >= 0.0 {
            (self.inside)(x, y, depth)
        } else {
            (self.outside)(x, y)
        }
    }

    fn luma(&self, stride: u32, seed: u32, noise: f64) -> Vec<u8> {
        let mut bytes = vec![0_u8; (stride * self.height) as usize];
        for y in 0..self.height {
            for x in 0..stride {
                let value = if x < self.width {
                    let (fx, fy) = (f64::from(x), f64::from(y));
                    let mean = [(0.25, 0.25), (0.75, 0.25), (0.25, 0.75), (0.75, 0.75)]
                        .iter()
                        .map(|(dx, dy)| self.light(fx + dx, fy + dy))
                        .sum::<f64>()
                        / 4.0;
                    mean + noise * grain(x, y, seed)
                } else {
                    255.0 * (grain(x, y, 99) + 0.5)
                };
                bytes[(y * stride + x) as usize] = value.round().clamp(0.0, 255.0) as u8;
            }
        }
        bytes
    }

    fn outline(&self, seed: u32, noise: f64) -> Option<Quad> {
        find_outline(&self.luma(self.width, seed, noise), self.width, self.height, self.width)
    }

    fn truth(&self) -> Corners {
        self.shape
            .map(|(x, y)| (x / f64::from(self.width), y / f64::from(self.height)))
    }
}

fn worst_miss(found: &Quad, truth: &Corners) -> f64 {
    truth
        .iter()
        .map(|&(x, y)| {
            found
                .corners()
                .iter()
                .map(|p| p.distance(Point::new(x, y)))
                .fold(f64::MAX, f64::min)
        })
        .fold(0.0, f64::max)
}

fn assert_outlined(scene: &Scene, noise: f64, what: &str) {
    let found = scene.outline(1, noise).unwrap_or_else(|| panic!("{what}: no outline"));
    let miss = worst_miss(&found, &scene.truth());
    assert!(miss <= 0.02, "{what}: off by {miss:.3} of the frame, found {found:?}");
}

fn dotted_mat(x: f64, y: f64) -> f64 {
    let (cx, cy) = (x.rem_euclid(22.0) - 11.0, y.rem_euclid(22.0) - 11.0);
    if cx.hypot(cy) < 5.0 { 168.0 } else { 204.0 }
}

fn striped_wood(x: f64, y: f64) -> f64 {
    let seam = y.rem_euclid(58.0) < 2.5 || (x + 3.0 * (y / 58.0).floor() * 41.0).rem_euclid(230.0) < 2.5;
    if seam {
        104.0
    } else {
        150.0 + 14.0 * (y * 0.45).sin() + 6.0 * (y * 1.3 + x * 0.02).sin()
    }
}

fn checkerboard(x: f64, y: f64) -> f64 {
    let dark = ((x / 34.0).floor() + (y / 34.0).floor()).rem_euclid(2.0) < 1.0;
    if dark { 28.0 } else { 232.0 }
}

#[test]
fn a_dark_page_on_a_light_desk_is_outlined() {
    let shape = turned((320.0, 240.0), (150.0, 110.0), 6.0);
    assert_outlined(&Scene::plain(640, 480, shape, 38.0, 214.0), 4.0, "dark on light");
    assert_outlined(&Scene::plain(640, 480, shape, 214.0, 38.0), 4.0, "light on dark");
}

#[test]
fn a_page_turned_thirty_degrees_is_outlined_either_way_round() {
    for degrees in [30.0, -30.0] {
        let shape = turned((320.0, 240.0), (170.0, 115.0), degrees);
        assert_outlined(&Scene::plain(640, 480, shape, 226.0, 60.0), 6.0, "light turned");
        assert_outlined(&Scene::plain(640, 480, shape, 52.0, 190.0), 6.0, "dark turned");
    }
}

#[test]
fn a_page_seen_in_perspective_is_outlined() {
    let shape = [(214.0, 96.0), (452.0, 112.0), (540.0, 402.0), (118.0, 372.0)];
    assert_outlined(&Scene::plain(640, 480, shape, 222.0, 74.0), 6.0, "perspective");
}

#[test]
fn a_low_contrast_page_is_outlined() {
    let shape = turned((300.0, 250.0), (160.0, 120.0), -9.0);
    assert_outlined(&Scene::plain(640, 480, shape, 196.0, 164.0), 4.0, "low contrast");
}

#[test]
fn a_page_on_a_noisy_patterned_background_is_outlined() {
    let shape = turned((330.0, 236.0), (160.0, 118.0), 14.0);
    let scene = Scene {
        outside: Box::new(|x, y| dotted_mat(x, y) - 90.0),
        ..Scene::plain(640, 480, shape, 232.0, 0.0)
    };
    assert_outlined(&scene, 36.0, "noisy dotted background");
}

#[test]
fn a_mid_contrast_object_on_a_patterned_mat_is_outlined() {
    let shape = turned((310.0, 250.0), (180.0, 130.0), 11.0);
    let scene = Scene {
        outside: Box::new(dotted_mat),
        ..Scene::plain(640, 480, shape, 76.0, 0.0)
    };
    assert_outlined(&scene, 10.0, "object on mat");
}

#[test]
fn a_soft_shadow_across_the_desk_does_not_hide_the_page() {
    let shape = turned((320.0, 240.0), (165.0, 120.0), -17.0);
    let shade = |x: f64, y: f64| 55.0 * ((x + 0.6 * y) / 928.0 - 0.5);
    let scene = Scene {
        width: 640,
        height: 480,
        shape,
        inside: Box::new(move |x, y, _| 205.0 + shade(x, y)),
        outside: Box::new(move |x, y| 118.0 + 1.6 * shade(x, y)),
    };
    assert_outlined(&scene, 6.0, "shadow");
}

#[test]
fn a_dark_framed_checkerboard_on_striped_wood_is_outlined_at_its_frame() {
    for degrees in [0.0, 4.0] {
        let shape = turned((320.0, 230.0), (220.0, 140.0), degrees);
        let scene = Scene {
            width: 640,
            height: 480,
            shape,
            inside: Box::new(|x, y, depth| if depth < 12.0 { 24.0 } else { checkerboard(x, y) }),
            outside: Box::new(striped_wood),
        };
        assert_outlined(&scene, 8.0, "framed checkerboard");
    }
}

#[test]
fn a_page_of_text_is_outlined_at_the_paper_not_the_text() {
    let shape = turned((320.0, 240.0), (130.0, 180.0), 3.0);
    let scene = Scene {
        outside: Box::new(|_, _| 70.0),
        inside: Box::new(|x, y, depth| {
            let written = depth > 22.0 && y.rem_euclid(15.0) < 5.0 && x.rem_euclid(31.0) < 24.0;
            if written { 34.0 } else { 236.0 }
        }),
        ..Scene::plain(640, 480, shape, 0.0, 0.0)
    };
    assert_outlined(&scene, 6.0, "text page");
}

#[test]
fn padding_bytes_after_each_row_do_not_change_the_outline() {
    let shape = turned((640.0, 360.0), (330.0, 210.0), 8.0);
    let scene = Scene::plain(1280, 720, shape, 224.0, 58.0);
    let tight = find_outline(&scene.luma(1280, 3, 6.0), 1280, 720, 1280).unwrap();
    let padded = find_outline(&scene.luma(1344, 3, 6.0), 1280, 720, 1344).unwrap();
    assert_eq!(tight, padded);
    assert!(worst_miss(&padded, &scene.truth()) <= 0.02);
}

#[test]
fn a_large_frame_gives_the_outline_of_its_small_copy() {
    let small = Scene::plain(480, 270, turned((240.0, 135.0), (120.0, 80.0), 12.0), 220.0, 64.0);
    let large = Scene::plain(3840, 2160, small.shape.map(|(x, y)| (x * 8.0, y * 8.0)), 220.0, 64.0);
    let from_small = small.outline(5, 6.0).unwrap();
    let from_large = find_outline(&large.luma(3904, 5, 6.0), 3840, 2160, 3904).unwrap();
    let apart = from_small
        .corners()
        .iter()
        .zip(from_large.corners())
        .map(|(a, b)| a.distance(b))
        .fold(0.0, f64::max);
    assert!(apart <= 0.01, "corners {apart:.4} apart");
    assert!(worst_miss(&from_large, &large.truth()) <= 0.02);
}

#[test]
fn texture_without_a_page_has_no_outline() {
    let nowhere = [(-9.0, -9.0), (-8.0, -9.0), (-8.0, -8.0), (-9.0, -8.0)];
    let backgrounds: [(&str, Ground, f64); 4] = [
        ("noise", Box::new(|_, _| 128.0), 90.0),
        ("dotted mat", Box::new(dotted_mat), 12.0),
        ("striped wood", Box::new(striped_wood), 10.0),
        ("shaded desk", Box::new(|x, y| 60.0 + (x + y) / 8.0), 6.0),
    ];
    for (what, outside, noise) in backgrounds {
        let scene = Scene {
            outside,
            ..Scene::plain(640, 480, nowhere, 0.0, 0.0)
        };
        assert_eq!(scene.outline(2, noise), None, "{what}");
    }
}

#[test]
fn sensor_noise_between_frames_barely_moves_the_outline() {
    let shape = turned((322.0, 244.0), (172.0, 121.0), 9.0);
    let scenes = [
        Scene::plain(640, 480, shape, 214.0, 72.0),
        Scene {
            outside: Box::new(dotted_mat),
            ..Scene::plain(640, 480, shape, 76.0, 0.0)
        },
    ];
    for scene in scenes {
        let first = scene.outline(10, 14.0).unwrap();
        for seed in 11..19 {
            let next = scene.outline(seed, 14.0).unwrap();
            let moved = first
                .corners()
                .iter()
                .zip(next.corners())
                .map(|(a, b)| a.distance(b))
                .fold(0.0, f64::max);
            assert!(moved < 0.015, "moved {moved:.4}");
        }
    }
}

#[test]
fn a_photo_of_a_framed_checkerboard_finds_the_frame_after_capture() {
    let shape = turned((300.0, 400.0), (210.0, 150.0), -5.0);
    let scene = Scene {
        width: 600,
        height: 800,
        shape,
        inside: Box::new(|x, y, depth| if depth < 14.0 { 24.0 } else { checkerboard(x, y) }),
        outside: Box::new(striped_wood),
    };
    let luma = scene.luma(600, 4, 8.0);
    let photo = RgbImage::from_fn(600, 800, |x, y| {
        let v = luma[(y * 600 + x) as usize];
        Rgb([v, v, v])
    });
    let found = detect_page(&photo).unwrap();
    let miss = shape
        .iter()
        .map(|&(x, y)| {
            found
                .corners()
                .iter()
                .map(|p| p.distance(Point::new(x, y)))
                .fold(f64::MAX, f64::min)
        })
        .fold(0.0, f64::max);
    assert!(miss <= 0.02 * 1000.0, "off by {miss:.1} px");
}
