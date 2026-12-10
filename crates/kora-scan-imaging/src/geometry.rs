use crate::CornerProblem;

pub const MIN_PAGE_AREA_FRACTION: f64 = 0.01;
const DEFAULT_INSET_FRACTION: f64 = 0.04;

#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Point {
    pub x: f64,
    pub y: f64,
}

impl Point {
    pub const fn new(x: f64, y: f64) -> Self {
        Self { x, y }
    }

    pub fn distance(self, other: Point) -> f64 {
        (self.x - other.x).hypot(self.y - other.y)
    }
}

#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Quad {
    pub top_left: Point,
    pub top_right: Point,
    pub bottom_right: Point,
    pub bottom_left: Point,
}

impl Quad {
    pub const fn new(top_left: Point, top_right: Point, bottom_right: Point, bottom_left: Point) -> Self {
        Self {
            top_left,
            top_right,
            bottom_right,
            bottom_left,
        }
    }

    pub fn full_image(width: u32, height: u32) -> Self {
        Self::inset_by(width, height, 0.0)
    }

    pub fn default_corners(width: u32, height: u32) -> Self {
        Self::inset_by(width, height, DEFAULT_INSET_FRACTION)
    }

    fn inset_by(width: u32, height: u32, fraction: f64) -> Self {
        let (w, h) = (f64::from(width), f64::from(height));
        let (dx, dy) = (w * fraction, h * fraction);
        Self::new(
            Point::new(dx, dy),
            Point::new(w - dx, dy),
            Point::new(w - dx, h - dy),
            Point::new(dx, h - dy),
        )
    }

    pub fn corners(&self) -> [Point; 4] {
        [self.top_left, self.top_right, self.bottom_right, self.bottom_left]
    }

    pub fn area(&self) -> f64 {
        let c = self.corners();
        let twice: f64 = (0..4)
            .map(|i| {
                let (a, b) = (c[i], c[(i + 1) % 4]);
                a.x * b.y - b.x * a.y
            })
            .sum();
        twice.abs() / 2.0
    }

    pub fn validate(&self, width: u32, height: u32) -> Result<(), CornerProblem> {
        let corners = self.corners();
        if corners.iter().any(|p| !p.x.is_finite() || !p.y.is_finite()) {
            return Err(CornerProblem::NotFinite);
        }
        let (w, h) = (f64::from(width), f64::from(height));
        if corners.iter().any(|p| p.x < 0.0 || p.y < 0.0 || p.x > w || p.y > h) {
            return Err(CornerProblem::OutsideImage);
        }
        if !self.is_convex_clockwise() {
            return Err(CornerProblem::NotConvex);
        }
        if self.area() < MIN_PAGE_AREA_FRACTION * w * h {
            return Err(CornerProblem::TooSmall);
        }
        Ok(())
    }

    fn is_convex_clockwise(&self) -> bool {
        let c = self.corners();
        (0..4).all(|i| {
            let (a, b, d) = (c[i], c[(i + 1) % 4], c[(i + 2) % 4]);
            (b.x - a.x) * (d.y - b.y) - (b.y - a.y) * (d.x - b.x) > 0.0
        })
    }
}
