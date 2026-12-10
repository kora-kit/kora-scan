use image::{Rgb, RgbImage};

use crate::ImagingError;
use crate::geometry::{Point, Quad};
use crate::raster::sample_bilinear;

const MIN_ASPECT: f64 = 0.02;
const MAX_ASPECT: f64 = 50.0;
const DEGENERATE: f64 = 1e-12;
const TYPICAL_FOCAL_PER_LONG_SIDE: f64 = 0.8;
const MAX_FOCAL_DEPARTURE: f64 = 2.0;

pub fn rectify(image: &RgbImage, corners: &Quad) -> Result<RgbImage, ImagingError> {
    corners
        .validate(image.width(), image.height())
        .map_err(ImagingError::InvalidCorners)?;
    let (out_w, out_h) = rectified_size(corners, image.width(), image.height());
    let (width, height) = (f64::from(out_w), f64::from(out_h));
    let map = UnitSquareToQuad::new(corners);
    Ok(RgbImage::from_fn(out_w, out_h, |ox, oy| {
        let u = (f64::from(ox) + 0.5) / width;
        let v = (f64::from(oy) + 0.5) / height;
        let source = map.apply(u, v);
        Rgb(sample_bilinear(image, source.x - 0.5, source.y - 0.5))
    }))
}

pub fn rectified_size(corners: &Quad, width: u32, height: u32) -> (u32, u32) {
    let aspect = page_aspect(corners, width, height);
    let area = corners.area();
    let side = |value: f64| {
        if value.is_finite() {
            value.floor().clamp(1.0, f64::from(u32::MAX)) as u32
        } else {
            1
        }
    };
    (side((area * aspect).sqrt()), side((area / aspect).sqrt()))
}

fn page_aspect(corners: &Quad, width: u32, height: u32) -> f64 {
    let edge_aspect = edge_aspect(corners);
    let centre = Point::new(f64::from(width) / 2.0, f64::from(height) / 2.0);
    let typical_focal = TYPICAL_FOCAL_PER_LONG_SIDE * f64::from(width.max(height));
    let estimated = projective_aspect(corners, centre, typical_focal).unwrap_or(edge_aspect);
    if estimated.is_finite() && (MIN_ASPECT..=MAX_ASPECT).contains(&estimated) {
        estimated
    } else {
        edge_aspect.clamp(MIN_ASPECT, MAX_ASPECT)
    }
}

fn edge_aspect(q: &Quad) -> f64 {
    let horizontal = q.top_left.distance(q.top_right) + q.bottom_left.distance(q.bottom_right);
    let vertical = q.top_left.distance(q.bottom_left) + q.top_right.distance(q.bottom_right);
    horizontal / vertical
}

fn projective_aspect(q: &Quad, centre: Point, typical_focal: f64) -> Option<f64> {
    let homogeneous = |p: Point| [p.x - centre.x, p.y - centre.y, 1.0];
    let (m1, m2, m3, m4) = (
        homogeneous(q.top_left),
        homogeneous(q.top_right),
        homogeneous(q.bottom_left),
        homogeneous(q.bottom_right),
    );
    let k2 = dot(cross(m1, m4), m3) / dot(cross(m2, m4), m3);
    let k3 = dot(cross(m1, m4), m2) / dot(cross(m3, m4), m2);
    let n2 = sub(scale(m2, k2), m1);
    let n3 = sub(scale(m3, k3), m1);
    let focal_squared = focal_squared_from_vanishing_points(n2, n3)
        .filter(|f2| {
            let ratio = f2.sqrt() / typical_focal;
            (1.0 / MAX_FOCAL_DEPARTURE..=MAX_FOCAL_DEPARTURE).contains(&ratio)
        })
        .unwrap_or(typical_focal * typical_focal);
    let norm = |n: [f64; 3]| (n[0].powi(2) + n[1].powi(2)) / focal_squared + n[2].powi(2);
    let ratio = (norm(n2) / norm(n3)).sqrt();
    ratio.is_finite().then_some(ratio)
}

fn focal_squared_from_vanishing_points(n2: [f64; 3], n3: [f64; 3]) -> Option<f64> {
    let denominator = n2[2] * n3[2];
    if denominator.abs() < DEGENERATE {
        return None;
    }
    let focal_squared = -(n2[0] * n3[0] + n2[1] * n3[1]) / denominator;
    (focal_squared.is_finite() && focal_squared > 0.0).then_some(focal_squared)
}

fn cross(a: [f64; 3], b: [f64; 3]) -> [f64; 3] {
    [
        a[1] * b[2] - a[2] * b[1],
        a[2] * b[0] - a[0] * b[2],
        a[0] * b[1] - a[1] * b[0],
    ]
}

fn dot(a: [f64; 3], b: [f64; 3]) -> f64 {
    a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
}

fn sub(a: [f64; 3], b: [f64; 3]) -> [f64; 3] {
    [a[0] - b[0], a[1] - b[1], a[2] - b[2]]
}

fn scale(a: [f64; 3], k: f64) -> [f64; 3] {
    [a[0] * k, a[1] * k, a[2] * k]
}

struct UnitSquareToQuad {
    a: f64,
    b: f64,
    c: f64,
    d: f64,
    e: f64,
    f: f64,
    g: f64,
    h: f64,
}

impl UnitSquareToQuad {
    fn new(q: &Quad) -> Self {
        let [p0, p1, p2, p3] = q.corners();
        let (dx1, dx2, dx3) = (p1.x - p2.x, p3.x - p2.x, p0.x - p1.x + p2.x - p3.x);
        let (dy1, dy2, dy3) = (p1.y - p2.y, p3.y - p2.y, p0.y - p1.y + p2.y - p3.y);
        let det = dx1 * dy2 - dx2 * dy1;
        let (g, h) = if det.abs() < DEGENERATE {
            (0.0, 0.0)
        } else {
            ((dx3 * dy2 - dx2 * dy3) / det, (dx1 * dy3 - dx3 * dy1) / det)
        };
        Self {
            a: p1.x - p0.x + g * p1.x,
            b: p3.x - p0.x + h * p3.x,
            c: p0.x,
            d: p1.y - p0.y + g * p1.y,
            e: p3.y - p0.y + h * p3.y,
            f: p0.y,
            g,
            h,
        }
    }

    fn apply(&self, u: f64, v: f64) -> Point {
        let w = self.g * u + self.h * v + 1.0;
        Point::new(
            (self.a * u + self.b * v + self.c) / w,
            (self.d * u + self.e * v + self.f) / w,
        )
    }
}
