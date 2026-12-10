use crate::detect::detect_in;
use crate::edges::Luma;
use crate::geometry::{Point, Quad};

pub const MAX_FRAME_SIDE: u32 = 8192;
const FRAME_WORK_SIDE: u32 = 400;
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
    if !frame_fits(luma, width, height, row_stride) {
        return None;
    }
    let step = (f64::from(width.max(height)) / f64::from(FRAME_WORK_SIDE)).max(1.0);
    let reduced = reduce_luma(luma, width, height, row_stride, step);
    let found = detect_in(&reduced)?;
    let (sx, sy) = (1.0 / reduced.width as f64, 1.0 / reduced.height as f64);
    let scale = |p: Point| Point::new((p.x * sx).min(1.0), (p.y * sy).min(1.0));
    Some(Quad::new(
        scale(found.top_left),
        scale(found.top_right),
        scale(found.bottom_right),
        scale(found.bottom_left),
    ))
}

fn reduce_luma(luma: &[u8], width: u32, height: u32, row_stride: u32, step: f64) -> Luma {
    let (width, height, stride) = (width as usize, height as usize, row_stride as usize);
    let out_w = ((width as f64 / step).round() as usize).max(1);
    let out_h = ((height as f64 / step).round() as usize).max(1);
    let bounds = |count: usize, length: usize| -> Vec<usize> { (0..=count).map(|i| i * length / count).collect() };
    let (across, down) = (bounds(out_w, width), bounds(out_h, height));
    let mut values = Vec::with_capacity(out_w * out_h);
    for rows in down.windows(2) {
        for columns in across.windows(2) {
            let (mut sum, mut count) = (0_u32, 0_u32);
            if let (&[top, bottom], &[left, right]) = (rows, columns) {
                for y in top..bottom.max(top + 1).min(height) {
                    let start = y * stride;
                    if let Some(row) = luma.get(start + left..start + right.max(left + 1).min(width)) {
                        sum += row.iter().map(|&v| u32::from(v)).sum::<u32>();
                        count += row.len() as u32;
                    }
                }
            }
            values.push(u8::try_from(sum / count.max(1)).unwrap_or(u8::MAX));
        }
    }
    Luma {
        width: out_w,
        height: out_h,
        values,
    }
}
