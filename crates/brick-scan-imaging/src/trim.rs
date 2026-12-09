use image::RgbImage;
use image::imageops::crop_imm;

use crate::geometry::Quad;
use crate::rectify::rectified_size;

pub const MIN_TRIM_FRACTION: f64 = 0.1;
pub const MIN_TRIM_PIXELS: f64 = 32.0;
const EDGE_SLACK: f64 = 1e-6;

#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Trim {
    pub x: f64,
    pub y: f64,
    pub width: f64,
    pub height: f64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum TrimProblem {
    OutsidePage,
    TooSmall,
}

impl Trim {
    pub const WHOLE: Self = Self {
        x: 0.0,
        y: 0.0,
        width: 1.0,
        height: 1.0,
    };

    pub fn is_whole(&self) -> bool {
        self.x <= EDGE_SLACK
            && self.y <= EDGE_SLACK
            && self.width >= 1.0 - EDGE_SLACK
            && self.height >= 1.0 - EDGE_SLACK
    }

    pub fn validate(&self, page_width: u32, page_height: u32) -> Result<(), TrimProblem> {
        let values = [self.x, self.y, self.width, self.height];
        if values.iter().any(|value| !value.is_finite())
            || self.x < 0.0
            || self.y < 0.0
            || self.width <= 0.0
            || self.height <= 0.0
            || self.x + self.width > 1.0 + EDGE_SLACK
            || self.y + self.height > 1.0 + EDGE_SLACK
        {
            return Err(TrimProblem::OutsidePage);
        }
        let readable = |share: f64, side: u32| share >= MIN_TRIM_FRACTION && share * f64::from(side) >= MIN_TRIM_PIXELS;
        if !readable(self.width, page_width) || !readable(self.height, page_height) {
            return Err(TrimProblem::TooSmall);
        }
        Ok(())
    }

    pub fn turned(&self, quarter_turns: u8) -> Self {
        let mut trim = *self;
        for _ in 0..quarter_turns % 4 {
            trim = Self {
                x: 1.0 - trim.y - trim.height,
                y: trim.x,
                width: trim.height,
                height: trim.width,
            };
        }
        trim
    }
}

pub fn straightened_size(width: u32, height: u32, corners: Option<&Quad>) -> (u32, u32) {
    match corners {
        Some(corners) => rectified_size(corners, width, height),
        None => (width.max(1), height.max(1)),
    }
}

pub fn trim_page(page: &RgbImage, trim: &Trim) -> RgbImage {
    let (width, height) = (f64::from(page.width()), f64::from(page.height()));
    let edge = |share: f64, side: f64| (share.clamp(0.0, 1.0) * side).round().clamp(0.0, side) as u32;
    let (left, top) = (edge(trim.x, width), edge(trim.y, height));
    let right = edge(trim.x + trim.width, width).max(left + 1).min(page.width());
    let bottom = edge(trim.y + trim.height, height).max(top + 1).min(page.height());
    let left = left.min(right.saturating_sub(1));
    let top = top.min(bottom.saturating_sub(1));
    crop_imm(page, left, top, right - left, bottom - top).to_image()
}
