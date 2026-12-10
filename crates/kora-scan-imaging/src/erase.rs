use image::RgbImage;

use crate::raster::luminance;

const REACH: i64 = 3;
const MAX_GRAIN: f64 = 10.0;
const COVER_SIDE: u32 = 256;

#[derive(Debug, Clone, PartialEq)]
pub struct EraseStroke {
    pub points: Vec<(f64, f64)>,
    pub width: f64,
}

struct Mask {
    width: usize,
    height: usize,
    cells: Vec<bool>,
}

impl Mask {
    fn of(width: u32, height: u32, strokes: &[EraseStroke]) -> Self {
        let (columns, rows) = (width as usize, height as usize);
        let mut mask = Self {
            width: columns,
            height: rows,
            cells: vec![false; columns * rows],
        };
        let (page_width, page_height) = (f64::from(width), f64::from(height));
        for stroke in strokes {
            let sound = stroke.width.is_finite()
                && stroke.width > 0.0
                && stroke.points.iter().all(|(x, y)| x.is_finite() && y.is_finite());
            if !sound {
                continue;
            }
            let radius = (stroke.width * page_width / 2.0).max(0.5);
            let dots: Vec<(f64, f64)> = stroke
                .points
                .iter()
                .map(|(x, y)| (x * page_width, y * page_height))
                .collect();
            match dots.as_slice() {
                [single] => mask.cover(*single, *single, radius),
                many => many.windows(2).for_each(|pair| {
                    if let [from, to] = pair {
                        mask.cover(*from, *to, radius);
                    }
                }),
            }
        }
        mask
    }

    fn cover(&mut self, from: (f64, f64), to: (f64, f64), radius: f64) {
        let edge = |value: f64, limit: usize| value.clamp(0.0, limit as f64) as usize;
        let left = edge((from.0.min(to.0) - radius).floor(), self.width);
        let right = edge((from.0.max(to.0) + radius).ceil(), self.width);
        let top = edge((from.1.min(to.1) - radius).floor(), self.height);
        let bottom = edge((from.1.max(to.1) + radius).ceil(), self.height);
        let (dx, dy) = (to.0 - from.0, to.1 - from.1);
        let length = dx * dx + dy * dy;
        for y in top..bottom {
            for x in left..right {
                let (px, py) = (x as f64 + 0.5, y as f64 + 0.5);
                let along = if length > 0.0 {
                    (((px - from.0) * dx + (py - from.1) * dy) / length).clamp(0.0, 1.0)
                } else {
                    0.0
                };
                if (px - (from.0 + along * dx)).hypot(py - (from.1 + along * dy)) <= radius {
                    self.cells[y * self.width + x] = true;
                }
            }
        }
    }

    fn at(&self, x: i64, y: i64) -> Option<bool> {
        let inside = x >= 0 && y >= 0 && (x as usize) < self.width && (y as usize) < self.height;
        inside.then(|| self.cells[y as usize * self.width + x as usize])
    }

    fn beside(&self, index: usize) -> [Option<usize>; 4] {
        let (x, y) = ((index % self.width) as i64, (index / self.width) as i64);
        [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)]
            .map(|(nx, ny)| self.at(nx, ny).map(|_| ny as usize * self.width + nx as usize))
    }
}

pub fn erase_coverage(strokes: &[EraseStroke], width: u32, height: u32) -> f64 {
    let longest = width.max(height).max(1);
    let scaled = |side: u32| (u64::from(side) * u64::from(COVER_SIDE) / u64::from(longest)).max(1) as u32;
    let mask = Mask::of(scaled(width), scaled(height), strokes);
    let covered = mask.cells.iter().filter(|cell| **cell).count();
    covered as f64 / mask.cells.len().max(1) as f64
}

pub fn fill_erased(page: &mut RgbImage, strokes: &[EraseStroke]) {
    if strokes.is_empty() || page.width() == 0 || page.height() == 0 {
        return;
    }
    let mask = Mask::of(page.width(), page.height(), strokes);
    let mut open = mask.cells.clone();
    let mut frontier: Vec<usize> = (0..open.len())
        .filter(|&index| open[index] && mask.beside(index).iter().flatten().any(|&near| !open[near]))
        .collect();
    if frontier.is_empty() {
        return;
    }
    let grain = grain_of(page, &mask, &frontier);
    let mut queued = vec![false; open.len()];
    frontier.iter().for_each(|&index| queued[index] = true);
    while !frontier.is_empty() {
        let filled: Vec<[u8; 3]> = frontier.iter().map(|&index| blend(page, &mask, &open, index)).collect();
        for (&index, rgb) in frontier.iter().zip(&filled) {
            let (x, y) = ((index % mask.width) as u32, (index / mask.width) as u32);
            page.get_pixel_mut(x, y).0 = *rgb;
        }
        frontier.iter().for_each(|&index| open[index] = false);
        let mut next = Vec::new();
        for &index in &frontier {
            for near in mask.beside(index).into_iter().flatten() {
                if open[near] && !queued[near] {
                    queued[near] = true;
                    next.push(near);
                }
            }
        }
        frontier = next;
    }
    if grain > 0.0 {
        roughen(page, &mask, grain);
    }
}

fn blend(page: &RgbImage, mask: &Mask, open: &[bool], index: usize) -> [u8; 3] {
    let (x, y) = ((index % mask.width) as i64, (index / mask.width) as i64);
    let mut sums = [0.0_f64; 3];
    let mut total = 0.0_f64;
    for dy in -REACH..=REACH {
        for dx in -REACH..=REACH {
            let (nx, ny) = (x + dx, y + dy);
            if mask.at(nx, ny).is_none() || open[ny as usize * mask.width + nx as usize] {
                continue;
            }
            let weight = 1.0 / (dx * dx + dy * dy) as f64;
            let pixel = page.get_pixel(nx as u32, ny as u32).0;
            for (sum, value) in sums.iter_mut().zip(pixel) {
                *sum += f64::from(value) * weight;
            }
            total += weight;
        }
    }
    if total == 0.0 {
        return page.get_pixel(x as u32, y as u32).0;
    }
    sums.map(|sum| (sum / total).round().clamp(0.0, 255.0) as u8)
}

fn grain_of(page: &RgbImage, mask: &Mask, frontier: &[usize]) -> f64 {
    let light = |x: i64, y: i64| f64::from(luminance(page.get_pixel(x as u32, y as u32).0));
    let mut spreads = Vec::new();
    for &index in frontier {
        for near in mask.beside(index).into_iter().flatten() {
            if mask.cells[near] {
                continue;
            }
            let (x, y) = ((near % mask.width) as i64, (near / mask.width) as i64);
            let around: Vec<f64> = [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)]
                .into_iter()
                .filter(|(nx, ny)| mask.at(*nx, *ny) == Some(false))
                .map(|(nx, ny)| light(nx, ny))
                .collect();
            if !around.is_empty() {
                spreads.push((light(x, y) - around.iter().sum::<f64>() / around.len() as f64).abs());
            }
        }
    }
    if spreads.is_empty() {
        return 0.0;
    }
    spreads.sort_by(f64::total_cmp);
    spreads[spreads.len() / 2].min(MAX_GRAIN)
}

fn roughen(page: &mut RgbImage, mask: &Mask, grain: f64) {
    for (index, _) in mask.cells.iter().enumerate().filter(|(_, masked)| **masked) {
        let (x, y) = ((index % mask.width) as u32, (index / mask.width) as u32);
        let mut seed = (u64::from(x) << 32 | u64::from(y)).wrapping_mul(0x9E37_79B9_7F4A_7C15);
        seed ^= seed >> 29;
        seed = seed.wrapping_mul(0xBF58_476D_1CE4_E5B9);
        seed ^= seed >> 32;
        let shift = ((seed % 2001) as f64 / 1000.0 - 1.0) * grain;
        let pixel = page.get_pixel_mut(x, y);
        pixel.0 = pixel
            .0
            .map(|value| (f64::from(value) + shift).round().clamp(0.0, 255.0) as u8);
    }
}
