use image::{Rgb, RgbImage};

use crate::detect::detect_page;
use crate::geometry::{Point, Quad};

pub const MAX_FRAME_SIDE: u32 = 8192;
const FRAME_WORK_SIDE: u32 = 480;
const HINT_SAMPLE_SIDE: u32 = 96;
const DARK_MEAN: u64 = 48;
const GLARE_LEVEL: u8 = 250;
const GLARE_PERCENT: u64 = 4;
const SHARP_DETAIL: u64 = 2;

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
pub struct FrameHints {
    pub dark: bool,
    pub glare: bool,
    pub blurred: bool,
}

pub fn assess_frame(luma: &[u8], width: u32, height: u32, row_stride: u32) -> FrameHints {
    if !frame_fits(luma, width, height, row_stride) || width < 3 {
        return FrameHints::default();
    }
    let step = width.max(height).div_ceil(HINT_SAMPLE_SIDE).max(1) as usize;
    let stride = row_stride as usize;
    let (mut count, mut sum, mut glare, mut detail) = (0_u64, 0_u64, 0_u64, 0_u64);
    for y in (0..height as usize).step_by(step) {
        for x in (0..width as usize - 2).step_by(step) {
            let start = y * stride + x;
            let Some(&[a, b, c]) = luma.get(start..start + 3).and_then(|s| <&[u8; 3]>::try_from(s).ok()) else {
                continue;
            };
            count += 1;
            sum += u64::from(b);
            glare += u64::from(b >= GLARE_LEVEL);
            detail += (2 * i64::from(b) - i64::from(a) - i64::from(c)).unsigned_abs();
        }
    }
    if count == 0 {
        return FrameHints::default();
    }
    let dark = sum < DARK_MEAN * count;
    FrameHints {
        dark,
        glare: glare * 100 >= GLARE_PERCENT * count,
        blurred: !dark && detail < SHARP_DETAIL * count,
    }
}

fn frame_fits(luma: &[u8], width: u32, height: u32, row_stride: u32) -> bool {
    if width == 0 || height == 0 || width > MAX_FRAME_SIDE || height > MAX_FRAME_SIDE || row_stride < width {
        return false;
    }
    let needed = u64::from(row_stride) * u64::from(height - 1) + u64::from(width);
    (luma.len() as u64) >= needed
}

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
    if !frame_fits(luma, width, height, row_stride) {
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
