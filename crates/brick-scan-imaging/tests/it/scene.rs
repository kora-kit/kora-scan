use brick_scan_imaging::{Point, Quad, RgbImage};
use image::Rgb;

pub const A4: (f64, f64) = (210.0, 297.0);
pub const PAPER: [u8; 3] = [236, 234, 228];
pub const INK: [u8; 3] = [30, 32, 38];
pub const TABLE: [u8; 3] = [70, 64, 58];

pub struct Camera {
    pub width: u32,
    pub height: u32,
    pub focal: f64,
}

pub struct Pose {
    pub tilt_degrees: f64,
    pub swing_degrees: f64,
    pub turn_degrees: f64,
    pub distance: f64,
}

type Vec3 = [f64; 3];

fn dot(a: Vec3, b: Vec3) -> f64 {
    a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
}

fn cross(a: Vec3, b: Vec3) -> Vec3 {
    [
        a[1] * b[2] - a[2] * b[1],
        a[2] * b[0] - a[0] * b[2],
        a[0] * b[1] - a[1] * b[0],
    ]
}

struct Plane {
    origin: Vec3,
    across: Vec3,
    down: Vec3,
}

impl Pose {
    fn plane(&self) -> Plane {
        let (t, r) = (self.tilt_degrees.to_radians(), self.turn_degrees.to_radians());
        let s = self.swing_degrees.to_radians();
        let tilted = |v: Vec3| [v[0], v[1] * t.cos() - v[2] * t.sin(), v[1] * t.sin() + v[2] * t.cos()];
        let tilt = |v: Vec3| {
            let v = tilted(v);
            [v[0] * s.cos() + v[2] * s.sin(), v[1], -v[0] * s.sin() + v[2] * s.cos()]
        };
        let turn = |v: Vec3| [v[0] * r.cos() - v[1] * r.sin(), v[0] * r.sin() + v[1] * r.cos(), v[2]];
        Plane {
            origin: [0.0, 0.0, self.distance],
            across: turn(tilt([1.0, 0.0, 0.0])),
            down: turn(tilt([0.0, 1.0, 0.0])),
        }
    }
}

impl Camera {
    pub fn phone() -> Self {
        Self {
            width: 480,
            height: 640,
            focal: 520.0,
        }
    }

    fn project(&self, plane: &Plane, page_x: f64, page_y: f64) -> Point {
        let p: Vec3 = std::array::from_fn(|i| plane.origin[i] + page_x * plane.across[i] + page_y * plane.down[i]);
        Point::new(
            self.focal * p[0] / p[2] + f64::from(self.width) / 2.0,
            self.focal * p[1] / p[2] + f64::from(self.height) / 2.0,
        )
    }

    pub fn page_corners(&self, pose: &Pose, size: (f64, f64)) -> Quad {
        let plane = pose.plane();
        let (hw, hh) = (size.0 / 2.0, size.1 / 2.0);
        Quad::new(
            self.project(&plane, -hw, -hh),
            self.project(&plane, hw, -hh),
            self.project(&plane, hw, hh),
            self.project(&plane, -hw, hh),
        )
    }

    pub fn photograph(&self, pose: &Pose, size: (f64, f64), page: impl Fn(f64, f64) -> [u8; 3]) -> RgbImage {
        let plane = pose.plane();
        let normal = cross(plane.across, plane.down);
        let (cx, cy) = (f64::from(self.width) / 2.0, f64::from(self.height) / 2.0);
        let look = |sx: f64, sy: f64| -> [u8; 3] {
            let ray = [(sx - cx) / self.focal, (sy - cy) / self.focal, 1.0];
            let t = dot(normal, plane.origin) / dot(normal, ray);
            if t <= 0.0 {
                return TABLE;
            }
            let offset: Vec3 = std::array::from_fn(|i| ray[i] * t - plane.origin[i]);
            let (x, y) = (
                dot(offset, plane.across) + size.0 / 2.0,
                dot(offset, plane.down) + size.1 / 2.0,
            );
            if (0.0..=size.0).contains(&x) && (0.0..=size.1).contains(&y) {
                page(x, y)
            } else {
                TABLE
            }
        };
        RgbImage::from_fn(self.width, self.height, |px, py| {
            let mut sum = [0_u32; 3];
            for (dx, dy) in [(0.25, 0.25), (0.75, 0.25), (0.25, 0.75), (0.75, 0.75)] {
                let c = look(f64::from(px) + dx, f64::from(py) + dy);
                for (s, v) in sum.iter_mut().zip(c) {
                    *s += u32::from(v);
                }
            }
            Rgb(sum.map(|s| u8::try_from(s / 4).unwrap()))
        })
    }
}

pub fn printed_page(x: f64, y: f64) -> [u8; 3] {
    let line = (y - 30.0).rem_euclid(14.0);
    let word = (x - 20.0).rem_euclid(26.0);
    let in_text = (20.0..190.0).contains(&x) && (30.0..270.0).contains(&y);
    if in_text && line < 4.0 && word < 20.0 {
        INK
    } else {
        PAPER
    }
}

pub fn ruled_grid(size: (f64, f64), cells: usize, thickness: f64) -> impl Fn(f64, f64) -> [u8; 3] {
    move |x, y| {
        let near = |v: f64, length: f64| {
            let step = length / cells as f64;
            (1..cells).any(|k| (v - step * k as f64).abs() < thickness / 2.0)
        };
        if near(x, size.0) || near(y, size.1) { INK } else { PAPER }
    }
}

pub fn lum(rgb: [u8; 3]) -> f64 {
    0.299 * f64::from(rgb[0]) + 0.587 * f64::from(rgb[1]) + 0.114 * f64::from(rgb[2])
}
