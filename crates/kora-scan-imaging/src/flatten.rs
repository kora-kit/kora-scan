use image::imageops::FilterType;
use image::{Rgb, RgbImage};

const WORK_SIDE: u32 = 800;
const STRIPS: usize = 32;
const MIN_LINES: usize = 3;
const MIN_SPREAD: f64 = 0.25;
const MAX_SHIFT: f64 = 0.2;
const MAX_FIT_ERROR: f64 = 0.003;
const MIN_REACH: f64 = 1.0;
const TERMS: usize = 6;
const DAMPING: f64 = 0.002;
const SURFACE_LINES: usize = 9;
const INK_MARGIN: f64 = 20.0;
pub const MAX_FLAT_LINES: usize = 64;

#[derive(Debug, Clone, Copy, PartialEq)]
pub struct FlatLine {
    pub level: f64,
    pub slope: f64,
    pub bow: f64,
    pub twist: f64,
}

impl FlatLine {
    fn shift(&self, u: f64) -> f64 {
        self.slope * u + self.bow * (u * u - 1.0) + self.twist * u * u * u
    }

    fn sound(&self) -> bool {
        [self.level, self.slope, self.bow, self.twist]
            .iter()
            .all(|value| value.is_finite())
            && (0.0..=1.0).contains(&self.level)
            && (0..=20).all(|step| self.shift(f64::from(step) / 10.0 - 1.0).abs() <= MAX_SHIFT)
    }
}

#[derive(Debug, Clone, PartialEq, Default)]
pub struct Surface {
    pub lines: Vec<FlatLine>,
}

impl Surface {
    pub fn sound(&self) -> bool {
        (MIN_LINES..=MAX_FLAT_LINES).contains(&self.lines.len())
            && self.lines.iter().all(FlatLine::sound)
            && self.lines.windows(2).all(|pair| pair[0].level < pair[1].level)
    }
}

pub fn flatten(straight: &RgbImage, surface: &Surface) -> RgbImage {
    let (width, height) = straight.dimensions();
    let lines = &surface.lines;
    let Some(last) = lines.len().checked_sub(1) else {
        return straight.clone();
    };
    if width == 0 || height == 0 {
        return straight.clone();
    }
    let rows: Vec<(usize, usize, f64)> = (0..height)
        .map(|y| {
            let level = (f64::from(y) + 0.5) / f64::from(height);
            let above = lines.partition_point(|line| line.level <= level);
            match above {
                0 => (0, 0, 0.0),
                above if above > last => (last, last, 0.0),
                above => {
                    let (from, to) = (lines[above - 1].level, lines[above].level);
                    (above - 1, above, (level - from) / (to - from))
                }
            }
        })
        .collect();
    let mut flat = RgbImage::new(width, height);
    let bottom = f64::from(height - 1);
    for x in 0..width {
        let u = 2.0 * (f64::from(x) + 0.5) / f64::from(width) - 1.0;
        let shifts: Vec<f64> = lines.iter().map(|line| line.shift(u) * f64::from(height)).collect();
        for (y, (from, to, part)) in (0..height).zip(&rows) {
            let shift = shifts[*from] * (1.0 - part) + shifts[*to] * part;
            let source = (f64::from(y) + shift).clamp(0.0, bottom);
            let upper = source.floor();
            let lower = (upper + 1.0).min(bottom);
            let mix = source - upper;
            let a = straight.get_pixel(x, upper as u32);
            let b = straight.get_pixel(x, lower as u32);
            let blend = |channel: usize| {
                (f64::from(a[channel]) * (1.0 - mix) + f64::from(b[channel]) * mix)
                    .round()
                    .clamp(0.0, 255.0) as u8
            };
            flat.put_pixel(x, y, Rgb([blend(0), blend(1), blend(2)]));
        }
    }
    flat
}

fn ink_map(page: &RgbImage) -> Vec<bool> {
    let (width, height) = (page.width() as usize, page.height() as usize);
    let gray: Vec<f64> = page
        .pixels()
        .map(|p| 0.299 * f64::from(p[0]) + 0.587 * f64::from(p[1]) + 0.114 * f64::from(p[2]))
        .collect();
    let mut sums = vec![0.0; (width + 1) * (height + 1)];
    for y in 0..height {
        let mut row = 0.0;
        for x in 0..width {
            row += gray[y * width + x];
            sums[(y + 1) * (width + 1) + x + 1] = sums[y * (width + 1) + x + 1] + row;
        }
    }
    let reach = (width.max(height) / 16).max(4);
    let mut ink = vec![false; width * height];
    for y in 0..height {
        let (top, bottom) = (y.saturating_sub(reach), (y + reach + 1).min(height));
        for x in 0..width {
            let (left, right) = (x.saturating_sub(reach), (x + reach + 1).min(width));
            let total = sums[bottom * (width + 1) + right]
                - sums[top * (width + 1) + right]
                - sums[bottom * (width + 1) + left]
                + sums[top * (width + 1) + left];
            let mean = total / ((bottom - top) * (right - left)) as f64;
            ink[y * width + x] = gray[y * width + x] + INK_MARGIN < mean;
        }
    }
    ink
}

fn strip_centres(ink: &[bool], width: usize, height: usize, strip: usize, strip_width: usize) -> Vec<f64> {
    let counts: Vec<f64> = (0..height)
        .map(|y| {
            let from = y * width + strip * strip_width;
            ink[from..from + strip_width].iter().filter(|dark| **dark).count() as f64
        })
        .collect();
    let smooth: Vec<f64> = (0..height)
        .map(|y| {
            let (from, to) = (y.saturating_sub(1), (y + 2).min(height));
            counts[from..to].iter().sum::<f64>() / (to - from) as f64
        })
        .collect();
    let floor = (strip_width as f64 * 0.12).max(1.0);
    let tallest = (height / 10).max(3);
    let mut centres = Vec::new();
    let mut y = 0;
    while y < height {
        if smooth[y] < floor {
            y += 1;
            continue;
        }
        let start = y;
        while y < height && smooth[y] >= floor {
            y += 1;
        }
        if (2..=tallest).contains(&(y - start)) {
            let peak = smooth[start..y].iter().copied().fold(0.0, f64::max);
            let foot = (start..y).rev().find(|row| smooth[*row] * 2.0 >= peak).unwrap_or(start);
            centres.push(foot as f64 + 1.0);
        }
    }
    centres
}

fn median(mut values: Vec<f64>) -> Option<f64> {
    values.sort_by(f64::total_cmp);
    values.get(values.len() / 2).copied()
}

fn chains(centres: &[Vec<f64>], reach: f64) -> Vec<Vec<(usize, f64)>> {
    let mut chains: Vec<Vec<(usize, f64)>> = Vec::new();
    for (strip, found) in centres.iter().enumerate() {
        let mut taken = vec![false; chains.len()];
        for centre in found {
            let mut best: Option<(usize, f64)> = None;
            for (index, chain) in chains.iter().enumerate() {
                let Some(&(at, y)) = chain.last() else { continue };
                if taken.get(index).copied().unwrap_or(true) || at >= strip || strip - at > 3 {
                    continue;
                }
                let lean = match chain.len().checked_sub(4).and_then(|back| chain.get(back)) {
                    Some(&(before, earlier)) => (y - earlier) / (at - before) as f64,
                    None => 0.0,
                };
                let miss = (y + lean * (strip - at) as f64 - centre).abs();
                if miss <= reach && best.is_none_or(|(_, least)| miss < least) {
                    best = Some((index, miss));
                }
            }
            match best {
                Some((index, _)) => {
                    chains[index].push((strip, *centre));
                    taken[index] = true;
                }
                None => chains.push(vec![(strip, *centre)]),
            }
        }
    }
    chains
}

fn solve(mut rows: Vec<Vec<f64>>) -> Option<Vec<f64>> {
    let size = rows.len();
    for column in 0..size {
        let pivot = (column..size).max_by(|a, b| rows[*a][column].abs().total_cmp(&rows[*b][column].abs()))?;
        if rows[pivot][column].abs() < 1e-12 {
            return None;
        }
        rows.swap(column, pivot);
        for row in 0..size {
            if row == column {
                continue;
            }
            let factor = rows[row][column] / rows[column][column];
            for k in column..=size {
                rows[row][k] -= factor * rows[column][k];
            }
        }
    }
    Some((0..size).map(|row| rows[row][size] / rows[row][row]).collect())
}

type Chain = Vec<(f64, f64)>;

fn terms(u: f64, v: f64) -> [f64; TERMS] {
    let (bow, twist) = (u * u - 1.0, u * u * u);
    [u, bow, twist, v * u, v * bow, v * twist]
}

fn middle(chain: &Chain) -> f64 {
    chain.iter().map(|(_, y)| y).sum::<f64>() / chain.len() as f64
}

fn mean_terms(chain: &Chain, level: f64) -> [f64; TERMS] {
    let mut mean = [0.0; TERMS];
    for (u, _) in chain {
        for (sum, term) in mean.iter_mut().zip(terms(*u, level)) {
            *sum += term / chain.len() as f64;
        }
    }
    mean
}

fn shared(chains: &[Chain], levels: &[f64]) -> Option<Vec<f64>> {
    let mut rows = vec![vec![0.0; TERMS + 1]; TERMS];
    for (chain, level) in chains.iter().zip(levels) {
        let (height, mean) = (middle(chain), mean_terms(chain, *level));
        for (u, y) in chain {
            let mut away = terms(*u, *level);
            for (term, mean) in away.iter_mut().zip(mean) {
                *term -= mean;
            }
            for (row, a) in rows.iter_mut().zip(away) {
                for (cell, b) in row.iter_mut().zip(away) {
                    *cell += a * b;
                }
                row[TERMS] += a * (y - height);
            }
        }
    }
    let points: usize = chains.iter().map(Vec::len).sum();
    for (index, row) in rows.iter_mut().enumerate() {
        row[index] += DAMPING * points as f64;
    }
    solve(rows)
}

fn shift_at(found: &[f64], u: f64, level: f64) -> f64 {
    found
        .iter()
        .zip(terms(u, level))
        .map(|(weight, term)| weight * term)
        .sum()
}

fn level_of(chain: &Chain, found: &[f64], level: f64) -> f64 {
    let mean = mean_terms(chain, level);
    middle(chain) - found.iter().zip(mean).map(|(weight, term)| weight * term).sum::<f64>()
}

fn misfit(chain: &Chain, found: &[f64], level: f64) -> f64 {
    let squares: f64 = chain
        .iter()
        .map(|(u, y)| (y - level - shift_at(found, *u, level)).powi(2))
        .sum();
    (squares / chain.len() as f64).sqrt()
}

fn fitted(chains: &[Chain]) -> Option<(Vec<f64>, Vec<f64>)> {
    let mut levels: Vec<f64> = chains.iter().map(middle).collect();
    let mut found = shared(chains, &levels)?;
    for _ in 0..2 {
        levels = chains
            .iter()
            .zip(&levels)
            .map(|(chain, level)| level_of(chain, &found, *level).clamp(0.0, 1.0))
            .collect();
        found = shared(chains, &levels)?;
    }
    Some((found, levels))
}

fn confident(chains: &[Chain], levels: &[f64]) -> bool {
    let reach = |values: &mut dyn Iterator<Item = f64>| {
        let (least, most) = values.fold((f64::MAX, f64::MIN), |(least, most), value| {
            (least.min(value), most.max(value))
        });
        most - least
    };
    chains.len() >= MIN_LINES
        && reach(&mut levels.iter().copied()) >= MIN_SPREAD
        && reach(&mut chains.iter().flatten().map(|(u, _)| *u)) >= MIN_REACH
}

fn written_lines(straight: &RgbImage) -> Option<Vec<Chain>> {
    let longest = straight.width().max(straight.height());
    let small = if longest > WORK_SIDE {
        let scale = f64::from(WORK_SIDE) / f64::from(longest);
        let side = |length: u32| ((f64::from(length) * scale).round() as u32).max(1);
        image::imageops::resize(
            straight,
            side(straight.width()),
            side(straight.height()),
            FilterType::Triangle,
        )
    } else {
        straight.clone()
    };
    let (width, height) = (small.width() as usize, small.height() as usize);
    let strip_width = width / STRIPS;
    if strip_width < 4 || height < 32 {
        return None;
    }
    let ink = ink_map(&small);
    let centres: Vec<Vec<f64>> = (0..STRIPS)
        .map(|strip| strip_centres(&ink, width, height, strip, strip_width))
        .collect();
    let gaps: Vec<f64> = centres
        .iter()
        .flat_map(|found| found.windows(2).map(|pair| pair[1] - pair[0]))
        .collect();
    let reach = (median(gaps)? * 0.35).max(2.0);
    let lines = chains(&centres, reach)
        .into_iter()
        .filter(|chain| chain.len() * 4 >= STRIPS)
        .map(|chain| {
            chain
                .iter()
                .map(|(strip, y)| {
                    let x = (*strip as f64 + 0.5) * strip_width as f64;
                    (2.0 * x / width as f64 - 1.0, y / height as f64)
                })
                .collect()
        })
        .collect();
    Some(lines)
}

pub fn looks_written(straight: &RgbImage) -> bool {
    written_lines(straight).is_some_and(|lines| lines.len() >= MIN_LINES)
}

pub fn estimate_surface(straight: &RgbImage) -> Option<Surface> {
    let mut chains = written_lines(straight)?;
    let (found, levels) = fitted(&chains)?;
    let misfits: Vec<f64> = chains
        .iter()
        .zip(&levels)
        .map(|(chain, level)| misfit(chain, &found, *level))
        .collect();
    let allowed = median(misfits.clone())? * 2.5 + MAX_FIT_ERROR / 4.0;
    let mut kept = misfits.iter().map(|misfit| *misfit <= allowed);
    chains.retain(|_| kept.next().unwrap_or(false));
    let (found, levels) = fitted(&chains)?;
    let worst = chains
        .iter()
        .zip(&levels)
        .map(|(chain, level)| misfit(chain, &found, *level))
        .fold(0.0, f64::max);
    if !confident(&chains, &levels) || worst > MAX_FIT_ERROR {
        return None;
    }
    let term = |index: usize| found.get(index).copied().unwrap_or(0.0);
    let lines = (0..SURFACE_LINES)
        .map(|step| {
            let level = step as f64 / (SURFACE_LINES - 1) as f64;
            FlatLine {
                level,
                slope: term(0) + level * term(3),
                bow: term(1) + level * term(4),
                twist: term(2) + level * term(5),
            }
        })
        .collect();
    let surface = Surface { lines };
    surface.sound().then_some(surface)
}
