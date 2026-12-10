use std::collections::VecDeque;

use image::{RgbImage, Rgba, RgbaImage};

use crate::encode::fit_within;
use crate::error::ImagingError;
use crate::ink::InkColour;

pub const MAX_LIFT_SIDE: u32 = 1600;
const MIN_REGION_SIDE: usize = 16;
const FAINTEST_CORE: f32 = 0.5;
const CORE_RANGE: f32 = 0.4;
const EDGE_SHARE: f32 = 0.5;
const NOISE_HEADROOM: f32 = 3.0;
const DARK_PAPER: f32 = 64.0;
const WINDOWS_PER_SIDE: usize = 28;
const PIXELS_PER_SPECK_PIXEL: usize = 50_000;
const SMALLEST_SPECK: usize = 6;
const PIXELS_PER_INK_PIXEL: usize = 20_000;
const LEAST_INK: usize = 24;
const MOST_INK_SHARE: f32 = 0.6;
const MARGIN_SHARE: f32 = 0.04;
const LEAST_MARGIN: usize = 2;

#[derive(Debug, Clone, Copy, PartialEq)]
pub struct LiftRegion {
    pub left: f32,
    pub top: f32,
    pub right: f32,
    pub bottom: f32,
}

impl LiftRegion {
    pub const WHOLE: Self = Self {
        left: 0.0,
        top: 0.0,
        right: 1.0,
        bottom: 1.0,
    };

    fn is_valid(self) -> bool {
        [self.left, self.top, self.right, self.bottom]
            .iter()
            .all(|v| v.is_finite() && (0.0..=1.0).contains(v))
            && self.left < self.right
            && self.top < self.bottom
    }
}

#[derive(Debug, Clone, PartialEq)]
pub struct LiftedInk {
    pub ink: RgbaImage,
    pub region: LiftRegion,
}

#[derive(Clone, Copy)]
struct Frame {
    left: usize,
    top: usize,
    width: usize,
    height: usize,
}

impl Frame {
    fn of(photo: &RgbImage, region: LiftRegion) -> Option<Self> {
        let (width, height) = (photo.width() as usize, photo.height() as usize);
        let edge = |share: f32, side: usize| ((share * side as f32).round() as usize).min(side);
        let (left, right) = (edge(region.left, width), edge(region.right, width));
        let (top, bottom) = (edge(region.top, height), edge(region.bottom, height));
        let frame = Self {
            left,
            top,
            width: right.checked_sub(left)?,
            height: bottom.checked_sub(top)?,
        };
        (frame.width >= MIN_REGION_SIDE && frame.height >= MIN_REGION_SIDE).then_some(frame)
    }

    fn pixels(self) -> usize {
        self.width * self.height
    }

    fn darkest_channel(self, photo: &RgbImage) -> Vec<u8> {
        let mut plane = Vec::with_capacity(self.pixels());
        for y in 0..self.height {
            for x in 0..self.width {
                let [red, green, blue] = photo.get_pixel((self.left + x) as u32, (self.top + y) as u32).0;
                plane.push(red.min(green).min(blue));
            }
        }
        plane
    }
}

struct Bounds {
    left: usize,
    top: usize,
    right: usize,
    bottom: usize,
}

pub fn lift_ink(
    photo: &RgbImage,
    strength: f32,
    region: LiftRegion,
    colour: InkColour,
) -> Result<LiftedInk, ImagingError> {
    if !(strength.is_finite() && (0.0..=1.0).contains(&strength) && region.is_valid()) {
        return Err(ImagingError::InvalidLift);
    }
    let photo = fit_within(photo, MAX_LIFT_SIDE);
    let frame = Frame::of(&photo, region).ok_or(ImagingError::InvalidLift)?;
    let value = smoothed(&frame.darkest_channel(&photo), frame.width, frame.height);
    let paper = paper_under(&value, frame);
    let depth: Vec<f32> = value
        .iter()
        .zip(&paper)
        .map(|(&value, &paper)| (f32::from(paper) - f32::from(value)).max(0.0) / f32::from(paper).max(DARK_PAPER))
        .collect();
    let (edge, core) = thresholds(strength, &depth);
    let kept = strokes(&depth, frame, edge, core);
    let bounds = ink_bounds(&kept, frame).ok_or(ImagingError::NoInk)?;
    let [red, green, blue] = colour.rgb();
    let (width, height) = (bounds.right - bounds.left, bounds.bottom - bounds.top);
    let ink = RgbaImage::from_fn(width as u32, height as u32, |x, y| {
        let at = (bounds.top + y as usize) * frame.width + bounds.left + x as usize;
        let cover = if kept[at] {
            ramp((depth[at] - edge) / (core - edge))
        } else {
            0.0
        };
        Rgba([red, green, blue, (cover * 255.0).round() as u8])
    });
    let (photo_width, photo_height) = (photo.width() as f32, photo.height() as f32);
    Ok(LiftedInk {
        ink,
        region: LiftRegion {
            left: (frame.left + bounds.left) as f32 / photo_width,
            top: (frame.top + bounds.top) as f32 / photo_height,
            right: (frame.left + bounds.right) as f32 / photo_width,
            bottom: (frame.top + bounds.bottom) as f32 / photo_height,
        },
    })
}

fn ramp(t: f32) -> f32 {
    let t = t.clamp(0.0, 1.0);
    t * t * (3.0 - 2.0 * t)
}

fn smoothed(plane: &[u8], width: usize, height: usize) -> Vec<u8> {
    let mut out = vec![0_u8; plane.len()];
    for y in 0..height {
        let rows = y.saturating_sub(1)..=(y + 1).min(height - 1);
        for x in 0..width {
            let columns = x.saturating_sub(1)..=(x + 1).min(width - 1);
            let mut sum = 0_u32;
            let mut count = 0_u32;
            for row in rows.clone() {
                for column in columns.clone() {
                    sum += u32::from(plane[row * width + column]);
                    count += 1;
                }
            }
            out[y * width + x] = u8::try_from((sum + count / 2) / count).unwrap_or(u8::MAX);
        }
    }
    out
}

fn paper_under(value: &[u8], frame: Frame) -> Vec<u8> {
    let radius = (frame.width.max(frame.height) / WINDOWS_PER_SIDE).max(2);
    let (width, height) = (frame.width + 2 * radius, frame.height + 2 * radius);
    let mut padded = Vec::with_capacity(width * height);
    for y in 0..height {
        let row = y.saturating_sub(radius).min(frame.height - 1) * frame.width;
        padded.extend((0..width).map(|x| value[row + x.saturating_sub(radius).min(frame.width - 1)]));
    }
    let brightest = |a: u8, b: u8| a >= b;
    let darkest = |a: u8, b: u8| a <= b;
    let spread = slide_rows(&padded, width, radius, brightest);
    let spread = slide_rows(&transposed(&spread, width, height), height, radius, brightest);
    let settled = slide_rows(&spread, height, radius, darkest);
    let settled = slide_rows(&transposed(&settled, height, width), width, radius, darkest);
    let mut paper = Vec::with_capacity(value.len());
    for row in settled.chunks_exact(width).skip(radius).take(frame.height) {
        paper.extend(row.iter().skip(radius).take(frame.width));
    }
    paper
}

fn transposed(plane: &[u8], width: usize, height: usize) -> Vec<u8> {
    let mut out = vec![0_u8; plane.len()];
    for y in 0..height {
        for x in 0..width {
            out[x * height + y] = plane[y * width + x];
        }
    }
    out
}

fn slide_rows(plane: &[u8], width: usize, radius: usize, wins: fn(u8, u8) -> bool) -> Vec<u8> {
    let mut out = vec![0_u8; plane.len()];
    let mut queue: VecDeque<usize> = VecDeque::new();
    for (row, into) in plane.chunks_exact(width).zip(out.chunks_exact_mut(width)) {
        queue.clear();
        for lead in 0..width + radius {
            if lead < width {
                while queue.back().is_some_and(|&last| wins(row[lead], row[last])) {
                    queue.pop_back();
                }
                queue.push_back(lead);
            }
            let Some(centre) = lead.checked_sub(radius) else {
                continue;
            };
            while queue.front().is_some_and(|&first| first + radius < centre) {
                queue.pop_front();
            }
            if let Some(&first) = queue.front() {
                into[centre] = row[first];
            }
        }
    }
    out
}

fn thresholds(strength: f32, depth: &[f32]) -> (f32, f32) {
    let mut histogram = [0_usize; 256];
    for &value in depth {
        histogram[((value * 255.0) as usize).min(255)] += 1;
    }
    let mut seen = 0;
    let mut median = 0;
    for (level, &count) in histogram.iter().enumerate() {
        seen += count;
        if seen * 2 >= depth.len() {
            median = level;
            break;
        }
    }
    let noise = median as f32 / 255.0;
    let core = FAINTEST_CORE - CORE_RANGE * strength;
    let edge = (core * EDGE_SHARE).max(noise * NOISE_HEADROOM);
    (edge, core.max(edge * 1.5))
}

fn strokes(depth: &[f32], frame: Frame, edge: f32, core: f32) -> Vec<bool> {
    let smallest = (frame.pixels() / PIXELS_PER_SPECK_PIXEL).max(SMALLEST_SPECK);
    let mut kept = vec![false; depth.len()];
    let mut seen = vec![false; depth.len()];
    let mut blob = Vec::new();
    for start in 0..depth.len() {
        if seen[start] || depth[start] <= edge {
            continue;
        }
        blob.clear();
        blob.push(start);
        seen[start] = true;
        let mut next = 0;
        let mut has_core = false;
        while let Some(&at) = blob.get(next) {
            next += 1;
            has_core |= depth[at] >= core;
            for neighbour in neighbours(at, frame) {
                if !seen[neighbour] && depth[neighbour] > edge {
                    seen[neighbour] = true;
                    blob.push(neighbour);
                }
            }
        }
        if has_core && blob.len() >= smallest {
            for &at in &blob {
                kept[at] = true;
            }
        }
    }
    kept
}

fn neighbours(at: usize, frame: Frame) -> impl Iterator<Item = usize> {
    let (x, y) = (at % frame.width, at / frame.width);
    let rows = y.saturating_sub(1)..=(y + 1).min(frame.height - 1);
    rows.flat_map(move |row| {
        let columns = x.saturating_sub(1)..=(x + 1).min(frame.width - 1);
        columns.map(move |column| row * frame.width + column)
    })
    .filter(move |&other| other != at)
}

fn ink_bounds(kept: &[bool], frame: Frame) -> Option<Bounds> {
    let mut count = 0;
    let (mut left, mut top, mut right, mut bottom) = (usize::MAX, usize::MAX, 0, 0);
    for (at, _) in kept.iter().enumerate().filter(|&(_, &kept)| kept) {
        let (x, y) = (at % frame.width, at / frame.width);
        count += 1;
        left = left.min(x);
        top = top.min(y);
        right = right.max(x + 1);
        bottom = bottom.max(y + 1);
    }
    let least = (frame.pixels() / PIXELS_PER_INK_PIXEL).max(LEAST_INK);
    if count < least || count as f32 > frame.pixels() as f32 * MOST_INK_SHARE {
        return None;
    }
    let longest = (right - left).max(bottom - top);
    let margin = ((longest as f32 * MARGIN_SHARE).round() as usize).max(LEAST_MARGIN);
    Some(Bounds {
        left: left.saturating_sub(margin),
        top: top.saturating_sub(margin),
        right: (right + margin).min(frame.width),
        bottom: (bottom + margin).min(frame.height),
    })
}
