use image::RgbImage;
use image::imageops::thumbnail;

use crate::edges::{Edges, Luma};
use crate::geometry::{Point, Quad};
use crate::hull::ordered;
use crate::lines::find_lines;
use crate::quads::best_quad;
use crate::raster::luminance;

const WORK_SIDE: u32 = 640;
const MIN_SIDE: u32 = 16;

pub fn detect_page(image: &RgbImage) -> Option<Quad> {
    let (width, height) = image.dimensions();
    if width < MIN_SIDE || height < MIN_SIDE {
        return None;
    }
    let factor = (f64::from(width.max(height)) / f64::from(WORK_SIDE)).max(1.0);
    let work_w = ((f64::from(width) / factor).round() as u32).max(MIN_SIDE);
    let work_h = ((f64::from(height) / factor).round() as u32).max(MIN_SIDE);
    let small = thumbnail(image, work_w, work_h);
    let luma = Luma {
        width: work_w as usize,
        height: work_h as usize,
        values: small.pixels().map(|p| luminance(p.0)).collect(),
    };
    let quad = detect_in(&luma)?;
    let (sx, sy) = (
        f64::from(width) / f64::from(work_w),
        f64::from(height) / f64::from(work_h),
    );
    let scale = |p: Point| Point::new(p.x * sx, p.y * sy);
    let scaled = Quad::new(
        scale(quad.top_left),
        scale(quad.top_right),
        scale(quad.bottom_right),
        scale(quad.bottom_left),
    );
    scaled.validate(width, height).ok().map(|()| scaled)
}

pub(crate) fn detect_in(luma: &Luma) -> Option<Quad> {
    if luma.width < MIN_SIDE as usize || luma.height < MIN_SIDE as usize {
        return None;
    }
    let edges = Edges::find(luma);
    let lines = find_lines(&edges);
    let quad = ordered(best_quad(&lines, &edges)?);
    let (w, h) = (u32::try_from(luma.width).ok()?, u32::try_from(luma.height).ok()?);
    quad.validate(w, h).ok().map(|()| quad)
}
