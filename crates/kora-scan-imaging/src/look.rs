use image::{Rgb, RgbImage};

use crate::adjust::{Adjustments, adjust};
use crate::raster::{clamp_u8, luminance, otsu_threshold};

const BLOCKS_ACROSS_SHORT_SIDE: u32 = 32;
const MIN_BLOCK_SIDE: u32 = 8;
const BACKGROUND_PERCENTILE: f64 = 0.9;
const PAPER_PERCENTILE: f64 = 0.9;
const MIN_PAPER_SHARE: f64 = 0.35;
const WHITE_POINT: f64 = 0.92;
const MIN_INK_THRESHOLD: u8 = 64;
const MAX_INK_THRESHOLD: u8 = 200;
const BOARD_WHITE_KNEE: f64 = 0.86;
const MARKER_SATURATION: f64 = 1.7;
const MARKER_DEPTH: f64 = 1.25;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Look {
    Original,
    ShadowFree,
    CleanColour,
    Greyscale,
    BlackWhite,
    Whiteboard,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct LookBase {
    pub tones: RgbImage,
    pub ink_threshold: Option<u8>,
}

pub fn render_look(page: &RgbImage, look: Look) -> RgbImage {
    finish_look(&look_base(page, look), Adjustments::UNCHANGED)
}

pub fn render_adjusted_look(page: &RgbImage, look: Look, adjustments: Adjustments) -> RgbImage {
    finish_look(&look_base(page, look), adjustments)
}

pub fn look_base(page: &RgbImage, look: Look) -> LookBase {
    let tones = match look {
        Look::Original => page.clone(),
        Look::ShadowFree => shadow_free(page),
        Look::CleanColour => clean_colour(page),
        Look::Whiteboard => whiteboard(page),
        Look::Greyscale | Look::BlackWhite => greyscale(&clean_colour(page)),
    };
    let ink_threshold = (look == Look::BlackWhite).then(|| ink_threshold(&tones));
    LookBase { tones, ink_threshold }
}

pub fn finish_look(base: &LookBase, adjustments: Adjustments) -> RgbImage {
    match base.ink_threshold {
        Some(threshold) => two_tone(&base.tones, threshold, adjustments),
        None => adjust(&base.tones, adjustments),
    }
}

fn clean_colour(page: &RgbImage) -> RgbImage {
    let background = Background::estimate(page);
    let white = 255.0 / WHITE_POINT;
    RgbImage::from_fn(page.width(), page.height(), |x, y| {
        let paper = background.at(x, y);
        let ink = page.get_pixel_checked(x, y).map_or([0; 3], |p| p.0);
        let mut out = [0_u8; 3];
        for ((value, &channel), &level) in out.iter_mut().zip(&ink).zip(&paper) {
            *value = clamp_u8(f64::from(channel) / level.max(1.0) * white);
        }
        Rgb(out)
    })
}

fn whiteboard(page: &RgbImage) -> RgbImage {
    let mut board = clean_colour(page);
    for pixel in board.pixels_mut() {
        let lifted = pixel
            .0
            .map(|v| (f64::from(v) / 255.0 / BOARD_WHITE_KNEE).min(1.0).powf(MARKER_DEPTH));
        let grey = lifted[0] * 0.299 + lifted[1] * 0.587 + lifted[2] * 0.114;
        pixel.0 = lifted.map(|v| clamp_u8((grey + (v - grey) * MARKER_SATURATION) * 255.0));
    }
    board
}

fn shadow_free(page: &RgbImage) -> RgbImage {
    let background = Background::estimate(page);
    let paper = background.paper();
    RgbImage::from_fn(page.width(), page.height(), |x, y| {
        let local = background.at(x, y);
        let ink = page.get_pixel_checked(x, y).map_or([0; 3], |p| p.0);
        let mut out = [0_u8; 3];
        for (((value, &channel), &level), &target) in out.iter_mut().zip(&ink).zip(&local).zip(&paper) {
            *value = clamp_u8(f64::from(channel) / level.max(1.0) * target);
        }
        Rgb(out)
    })
}

fn greyscale(page: &RgbImage) -> RgbImage {
    RgbImage::from_fn(page.width(), page.height(), |x, y| {
        let v = page.get_pixel_checked(x, y).map_or(0, |p| luminance(p.0));
        Rgb([v; 3])
    })
}

fn ink_threshold(grey: &RgbImage) -> u8 {
    let mut histogram = [0_u64; 256];
    for pixel in grey.pixels() {
        if let Some(bin) = histogram.get_mut(usize::from(pixel.0[0])) {
            *bin += 1;
        }
    }
    otsu_threshold(&histogram).clamp(MIN_INK_THRESHOLD, MAX_INK_THRESHOLD)
}

fn two_tone(grey: &RgbImage, threshold: u8, adjustments: Adjustments) -> RgbImage {
    RgbImage::from_fn(grey.width(), grey.height(), |x, y| {
        let v = grey.get_pixel_checked(x, y).map_or(0, |p| p.0[0]);
        Rgb([if adjustments.level(v) <= f64::from(threshold) {
            0
        } else {
            255
        }; 3])
    })
}

struct Background {
    side: f64,
    columns: usize,
    rows: usize,
    levels: Vec<[f64; 3]>,
}

impl Background {
    fn estimate(page: &RgbImage) -> Self {
        let side = (page.width().min(page.height()) / BLOCKS_ACROSS_SHORT_SIDE).max(MIN_BLOCK_SIDE);
        let columns = page.width().div_ceil(side).max(1) as usize;
        let rows = page.height().div_ceil(side).max(1) as usize;
        let mut levels: Vec<Option<[f64; 3]>> = (0..rows)
            .flat_map(|row| (0..columns).map(move |column| (row, column)))
            .map(|(row, column)| block_level(page, side, column as u32, row as u32))
            .collect();
        levels = dilate(&levels, columns, rows);
        forget_dark_blocks(&mut levels);
        let filled = fill_unknown(levels, columns, rows);
        Self {
            side: f64::from(side),
            columns,
            rows,
            levels: smooth(&filled, columns, rows),
        }
    }

    fn paper(&self) -> [f64; 3] {
        let mut levels = self.levels.clone();
        levels.sort_by(|a, b| brightness(*a).total_cmp(&brightness(*b)));
        let rank = ((levels.len() as f64) * PAPER_PERCENTILE) as usize;
        levels
            .get(rank.min(levels.len().saturating_sub(1)))
            .copied()
            .unwrap_or([255.0; 3])
    }

    fn level(&self, column: usize, row: usize) -> [f64; 3] {
        let column = column.min(self.columns - 1);
        let row = row.min(self.rows - 1);
        self.levels
            .get(row * self.columns + column)
            .copied()
            .unwrap_or([255.0; 3])
    }

    fn at(&self, x: u32, y: u32) -> [f64; 3] {
        let gx = ((f64::from(x) + 0.5) / self.side - 0.5).max(0.0);
        let gy = ((f64::from(y) + 0.5) / self.side - 0.5).max(0.0);
        let (c0, r0) = (gx.floor() as usize, gy.floor() as usize);
        let (fx, fy) = (gx - gx.floor(), gy - gy.floor());
        let (a, b, c, d) = (
            self.level(c0, r0),
            self.level(c0 + 1, r0),
            self.level(c0, r0 + 1),
            self.level(c0 + 1, r0 + 1),
        );
        let mut out = [0.0; 3];
        for (channel, value) in out.iter_mut().enumerate() {
            let top = a[channel] * (1.0 - fx) + b[channel] * fx;
            let bottom = c[channel] * (1.0 - fx) + d[channel] * fx;
            *value = top * (1.0 - fy) + bottom * fy;
        }
        out
    }
}

fn block_level(page: &RgbImage, side: u32, column: u32, row: u32) -> Option<[f64; 3]> {
    let mut histograms = [[0_u32; 256]; 3];
    let mut count = 0_u32;
    for y in row * side..((row + 1) * side).min(page.height()) {
        for x in column * side..((column + 1) * side).min(page.width()) {
            let pixel = page.get_pixel_checked(x, y)?.0;
            for (histogram, &value) in histograms.iter_mut().zip(&pixel) {
                if let Some(bin) = histogram.get_mut(usize::from(value)) {
                    *bin += 1;
                }
            }
            count += 1;
        }
    }
    if count == 0 {
        return None;
    }
    let rank = (f64::from(count) * BACKGROUND_PERCENTILE).ceil() as u32;
    Some(histograms.map(|histogram| f64::from(percentile_level(&histogram, rank))))
}

fn percentile_level(histogram: &[u32; 256], rank: u32) -> u8 {
    let mut seen = 0;
    for (level, &count) in histogram.iter().enumerate() {
        seen += count;
        if seen >= rank {
            return u8::try_from(level).unwrap_or(u8::MAX);
        }
    }
    u8::MAX
}

fn brightness(level: [f64; 3]) -> f64 {
    level[0] * 0.299 + level[1] * 0.587 + level[2] * 0.114
}

fn neighbours(column: usize, row: usize, columns: usize, rows: usize) -> impl Iterator<Item = usize> {
    let rows_around = row.saturating_sub(1)..(row + 2).min(rows);
    rows_around.flat_map(move |r| (column.saturating_sub(1)..(column + 2).min(columns)).map(move |c| r * columns + c))
}

fn dilate(levels: &[Option<[f64; 3]>], columns: usize, rows: usize) -> Vec<Option<[f64; 3]>> {
    (0..rows * columns)
        .map(|index| {
            neighbours(index % columns, index / columns, columns, rows)
                .filter_map(|n| levels.get(n).copied().flatten())
                .max_by(|a, b| brightness(*a).total_cmp(&brightness(*b)))
        })
        .collect()
}

fn forget_dark_blocks(levels: &mut [Option<[f64; 3]>]) {
    let mut known: Vec<f64> = levels.iter().flatten().map(|l| brightness(*l)).collect();
    known.sort_by(f64::total_cmp);
    let rank = ((known.len() as f64) * PAPER_PERCENTILE) as usize;
    let paper = known
        .get(rank.min(known.len().saturating_sub(1)))
        .copied()
        .unwrap_or(255.0);
    for level in levels.iter_mut() {
        if level.is_some_and(|l| brightness(l) < MIN_PAPER_SHARE * paper) {
            *level = None;
        }
    }
}

fn fill_unknown(mut levels: Vec<Option<[f64; 3]>>, columns: usize, rows: usize) -> Vec<[f64; 3]> {
    for _ in 0..columns + rows {
        if levels.iter().all(Option::is_some) {
            break;
        }
        let previous = levels.clone();
        for (index, level) in levels.iter_mut().enumerate() {
            if level.is_none() {
                *level = mean(
                    neighbours(index % columns, index / columns, columns, rows)
                        .filter_map(|n| previous.get(n).copied().flatten()),
                );
            }
        }
    }
    levels.into_iter().map(|l| l.unwrap_or([255.0; 3])).collect()
}

fn smooth(levels: &[[f64; 3]], columns: usize, rows: usize) -> Vec<[f64; 3]> {
    (0..rows * columns)
        .map(|index| {
            mean(neighbours(index % columns, index / columns, columns, rows).filter_map(|n| levels.get(n).copied()))
                .unwrap_or([255.0; 3])
        })
        .collect()
}

fn mean(levels: impl Iterator<Item = [f64; 3]>) -> Option<[f64; 3]> {
    let (sum, count) = levels.fold(([0.0; 3], 0_u32), |(mut sum, count), level| {
        for (s, l) in sum.iter_mut().zip(level) {
            *s += l;
        }
        (sum, count + 1)
    });
    (count > 0).then(|| sum.map(|s| s / f64::from(count)))
}
