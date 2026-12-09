use image::{Rgb, RgbImage};

use crate::detect::detect_page;
use crate::geometry::{Point, Quad};

pub const MAX_FRAME_SIDE: u32 = 8192;
const FRAME_WORK_SIDE: u32 = 480;

pub fn find_outline(luma: &[u8], width: u32, height: u32, row_stride: u32) -> Option<Quad> {
    let reduced = reduce_luma(luma, width, height, row_stride)?;
    let found = detect_page(&reduced)?;
    let (w, h) = (f64::from(reduced.width()), f64::from(reduced.height()));
    let scale = |p: Point| Point::new(p.x / w, p.y / h);
    Some(Quad::new(
        scale(found.top_left),
        scale(found.top_right),
        scale(found.bottom_right),
        scale(found.bottom_left),
    ))
}

fn reduce_luma(luma: &[u8], width: u32, height: u32, row_stride: u32) -> Option<RgbImage> {
    if width == 0 || height == 0 || width > MAX_FRAME_SIDE || height > MAX_FRAME_SIDE || row_stride < width {
        return None;
    }
    let needed = u64::from(row_stride) * u64::from(height - 1) + u64::from(width);
    if (luma.len() as u64) < needed {
        return None;
    }
    let step = width.max(height).div_ceil(FRAME_WORK_SIDE).max(1);
    let (out_w, out_h) = (width.div_ceil(step), height.div_ceil(step));
    let stride = row_stride as usize;
    Some(RgbImage::from_fn(out_w, out_h, |x, y| {
        let index = (y * step) as usize * stride + (x * step) as usize;
        let value = luma.get(index).copied().unwrap_or(0);
        Rgb([value, value, value])
    }))
}
