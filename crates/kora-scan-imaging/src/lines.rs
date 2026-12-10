use std::f64::consts::PI;

use crate::edges::Edges;
use crate::geometry::Point;

const ANGLE_BINS: usize = 180;
const VOTE_SPREAD: isize = 4;
const WEIGHT_CAP: f32 = 64.0;
const PEAK_ANGLE_REACH: isize = 3;
const PEAK_OFFSET_REACH: isize = 2;
const SECTORS: usize = 30;
const STRONGEST_PER_SECTOR: usize = 8;
const OUTERMOST_PER_SECTOR: usize = 2;
const MAX_STRONGEST: usize = 64;
const MAX_OUTERMOST: usize = 32;
const MIN_LENGTH_FRACTION: f64 = 0.06;
const ALIGNED: f64 = 0.94;
const WIDE_BAND: i32 = 3;
const NARROW_BAND: i32 = 2;
const SAME_LINE_TURN: f64 = 0.9976;
const SAME_LINE_GAP: f64 = 2.0;
const SUPPORT_BAND: i32 = 2;
const BACKED: f64 = 0.9;
const BRIDGED_GAP: i32 = 2;
const SAME_PEAK_TURN: f64 = 0.9997;
const SAME_PEAK_GAP: f64 = 1.5;
const COUNT_UNIT: u16 = 16;
const MIN_RUN: i32 = 8;

#[derive(Debug, Clone)]
pub(crate) struct Line {
    pub nx: f64,
    pub ny: f64,
    pub rho: f64,
    start: f64,
    covered: Vec<u32>,
    leaning: Vec<f64>,
    solid: (f64, f64),
}

struct Votes {
    centre: (f64, f64),
    offsets: usize,
    reach: f64,
    weight: Vec<u32>,
    count: Vec<u16>,
}

struct Peak {
    angle: usize,
    offset: usize,
    weight: u32,
}

impl Line {
    fn bare(nx: f64, ny: f64, rho: f64) -> Self {
        Self {
            nx,
            ny,
            rho,
            start: 0.0,
            covered: Vec::new(),
            leaning: Vec::new(),
            solid: (0.0, 0.0),
        }
    }

    fn along(&self, t: f64, off: f64) -> (f64, f64) {
        let (dx, dy) = (-self.ny, self.nx);
        ((self.rho + off) * self.nx + t * dx, (self.rho + off) * self.ny + t * dy)
    }

    fn place(&self, point: Point) -> f64 {
        -self.ny * point.x + self.nx * point.y
    }

    pub(crate) fn side_of(&self, point: Point) -> f64 {
        self.nx * point.x + self.ny * point.y - self.rho
    }

    pub(crate) fn turn_to(&self, other: &Line) -> f64 {
        self.nx * other.nx + self.ny * other.ny
    }

    pub(crate) fn crossing(&self, other: &Line) -> Option<Point> {
        let det = self.nx * other.ny - self.ny * other.nx;
        if det.abs() < 1e-9 {
            return None;
        }
        Some(Point::new(
            (self.rho * other.ny - other.rho * self.ny) / det,
            (self.nx * other.rho - other.nx * self.rho) / det,
        ))
    }

    fn supported(&self, edges: &Edges, t: f64, band: i32) -> bool {
        let (x, y) = self.along(t, 0.0);
        (-band..=band).any(|off| {
            let off = f64::from(off);
            edges
                .at(x + off * self.nx, y + off * self.ny)
                .is_some_and(|e| (f64::from(e.nx) * self.nx + f64::from(e.ny) * self.ny).abs() >= ALIGNED)
        })
    }

    fn lean(&self, edges: &Edges, t: f64) -> Option<f64> {
        let (x, y) = self.along(t, 0.0);
        (-SUPPORT_BAND..=SUPPORT_BAND).find_map(|off| {
            let off = f64::from(off);
            let edge = edges.at(x + off * self.nx, y + off * self.ny)?;
            let (ex, ey) = (f64::from(edge.nx), f64::from(edge.ny));
            let with = ex * self.nx + ey * self.ny;
            (with.abs() >= BACKED).then(|| (self.nx * ey - self.ny * ex) * with.signum())
        })
    }

    fn follows(&self, rough: &Line) -> bool {
        let middle = (self.solid.0 + self.solid.1) / 2.0;
        let (x, y) = self.along(middle, 0.0);
        self.turn_to(rough).abs() > SAME_PEAK_TURN && rough.side_of(Point::new(x, y)).abs() < SAME_PEAK_GAP
    }

    pub(crate) fn refit(&self, edges: &Edges, band: i32, from: f64, to: f64) -> Option<Line> {
        let (mut sum, mut sx, mut sy, mut sxx, mut sxy, mut syy, mut seen) = (0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0_usize);
        let steps = (to - from).max(0.0) as usize;
        for step in 0..=steps {
            for off in -band..=band {
                let (x, y) = self.along(from + step as f64, f64::from(off));
                let Some(edge) = edges.at(x, y) else { continue };
                if (f64::from(edge.nx) * self.nx + f64::from(edge.ny) * self.ny).abs() < ALIGNED {
                    continue;
                }
                let w = f64::from(edge.strength.min(WEIGHT_CAP));
                let (px, py) = (x.floor() + 0.5, y.floor() + 0.5);
                sum += w;
                sx += w * px;
                sy += w * py;
                sxx += w * px * px;
                sxy += w * px * py;
                syy += w * py * py;
                seen += 1;
            }
        }
        if seen < 8 || sum <= 0.0 {
            return None;
        }
        let (mx, my) = (sx / sum, sy / sum);
        let (cxx, cxy, cyy) = (sxx / sum - mx * mx, sxy / sum - mx * my, syy / sum - my * my);
        let angle = 0.5 * (2.0 * cxy).atan2(cxx - cyy);
        let (mut nx, mut ny) = (-angle.sin(), angle.cos());
        if nx * self.nx + ny * self.ny < 0.0 {
            (nx, ny) = (-nx, -ny);
        }
        Some(Line::bare(nx, ny, nx * mx + ny * my))
    }

    fn run(&self, edges: &Edges, band: i32, gap_cost: i32) -> Option<(f64, f64)> {
        let (low, high) = self.within(edges);
        let steps = (high - low).max(0.0) as usize;
        let (mut best, mut best_span) = (0_i32, None);
        let (mut sum, mut start) = (0_i32, 0_usize);
        for step in 0..=steps {
            if sum <= 0 {
                (sum, start) = (0, step);
            }
            sum += if self.supported(edges, low + step as f64, band) {
                gap_cost
            } else {
                -1
            };
            if sum > best {
                (best, best_span) = (sum, Some((low + start as f64, low + step as f64)));
            }
        }
        best_span.filter(|_| best >= MIN_RUN * gap_cost)
    }

    fn settled(&self, edges: &Edges) -> Option<Line> {
        let (from, to) = self.run(edges, WIDE_BAND, 1)?;
        let first = self.refit(edges, WIDE_BAND, from, to)?;
        let (from, to) = first.run(edges, NARROW_BAND, 1)?;
        let mut second = first.refit(edges, NARROW_BAND, from, to)?;
        second.solid = second.run(edges, SUPPORT_BAND, BRIDGED_GAP)?;
        Some(second)
    }

    pub(crate) fn reaches(&self, corner: Point, slack: f64) -> bool {
        let at = self.place(corner);
        let allowed = slack * (self.solid.1 - self.solid.0);
        at >= self.solid.0 - allowed && at <= self.solid.1 + allowed
    }

    pub(crate) fn short_of(&self, corner: Point, far: Point) -> f64 {
        let (at, away) = (self.place(corner), self.place(far));
        let short = if away >= at {
            self.solid.0 - at
        } else {
            at - self.solid.1
        };
        short.max(0.0)
    }

    fn within(&self, edges: &Edges) -> (f64, f64) {
        let (w, h) = (edges.width as f64, edges.height as f64);
        let places = [(0.0, 0.0), (w, 0.0), (w, h), (0.0, h)].map(|(x, y)| self.place(Point::new(x, y)));
        let low = places.iter().copied().fold(f64::MAX, f64::min).floor();
        let high = places.iter().copied().fold(f64::MIN, f64::max).ceil();
        (low, high)
    }

    fn profiled(mut self, edges: &Edges) -> Self {
        let (low, high) = self.within(edges);
        let steps = (high - low).max(0.0) as usize;
        let (mut covered, mut leaning) = (Vec::with_capacity(steps + 1), Vec::with_capacity(steps + 1));
        let (mut total, mut lean) = (0_u32, 0.0_f64);
        covered.push(total);
        leaning.push(lean);
        for step in 0..steps {
            if let Some(found) = self.lean(edges, low + step as f64) {
                total += 1;
                lean += found;
            }
            covered.push(total);
            leaning.push(lean);
        }
        self.start = low;
        self.covered = covered;
        self.leaning = leaning;
        self
    }

    pub(crate) fn bend(&self, a: Point, b: Point, from: f64, to: f64) -> f64 {
        let (ta, tb) = (self.place(a), self.place(b));
        let (start, end) = (ta + (tb - ta) * from, ta + (tb - ta) * to);
        let last = self.covered.len().saturating_sub(1);
        let slot = |t: f64| ((t - self.start).round().max(0.0) as usize).min(last);
        let (i, k) = (slot(start.min(end)), slot(start.max(end)));
        let j = (i + k) / 2;
        let lean = |from: usize, to: usize| {
            let hits = self.covered.get(to).copied().unwrap_or(0) - self.covered.get(from).copied().unwrap_or(0);
            let sum = self.leaning.get(to).copied().unwrap_or(0.0) - self.leaning.get(from).copied().unwrap_or(0.0);
            sum / f64::from(hits.max(1))
        };
        (lean(j, k) - lean(i, j)).abs()
    }

    pub(crate) fn support(&self, a: Point, b: Point, from: f64, to: f64) -> f64 {
        let (ta, tb) = (self.place(a), self.place(b));
        let (start, end) = (ta + (tb - ta) * from, ta + (tb - ta) * to);
        let last = self.covered.len().saturating_sub(1);
        let slot = |t: f64| ((t - self.start).round().max(0.0) as usize).min(last);
        let (i, j) = (slot(start.min(end)), slot(start.max(end)));
        let hits = self.covered.get(j).copied().unwrap_or(0) - self.covered.get(i).copied().unwrap_or(0);
        f64::from(hits) / (start - end).abs().max(1.0)
    }

    pub(crate) fn span(&self, a: Point, b: Point) -> (f64, f64) {
        let (ta, tb) = (self.place(a), self.place(b));
        (ta.min(tb), ta.max(tb))
    }
}

fn normal_of(bin: usize) -> (f64, f64) {
    let angle = PI * bin as f64 / ANGLE_BINS as f64;
    (angle.cos(), angle.sin())
}

fn wrapped(bin: usize, shift: isize) -> (usize, bool) {
    let moved = bin as isize + shift;
    let turned = moved.rem_euclid(ANGLE_BINS as isize);
    (turned as usize, turned != moved)
}

impl Votes {
    fn cast(edges: &Edges) -> Self {
        let reach = (edges.width as f64).hypot(edges.height as f64).ceil() + 1.0;
        let offsets = (2.0 * reach) as usize + 1;
        let mut votes = Self {
            centre: (edges.width as f64 / 2.0, edges.height as f64 / 2.0),
            offsets,
            reach,
            weight: vec![0; ANGLE_BINS * offsets],
            count: vec![0; ANGLE_BINS * offsets],
        };
        let normals: Vec<(f64, f64)> = (0..ANGLE_BINS).map(normal_of).collect();
        for (x, y, edge) in edges.each() {
            let angle = f64::from(edge.ny).atan2(f64::from(edge.nx)).rem_euclid(PI);
            let bin = (angle / PI * ANGLE_BINS as f64).round() as usize % ANGLE_BINS;
            let (px, py) = (x as f64 + 0.5, y as f64 + 0.5);
            for shift in -VOTE_SPREAD..=VOTE_SPREAD {
                let (at, _) = wrapped(bin, shift);
                let Some(&(nx, ny)) = normals.get(at) else { continue };
                let place = (px * nx + py * ny + reach).max(0.0);
                let near = ((place.fract()) * f64::from(COUNT_UNIT)).round() as u16;
                for (offset, share) in [(place as usize, COUNT_UNIT - near), (place as usize + 1, near)] {
                    let cell = at * offsets + offset.min(offsets - 1);
                    if let (Some(w), Some(c)) = (votes.weight.get_mut(cell), votes.count.get_mut(cell)) {
                        *w += u32::from(share);
                        *c = c.saturating_add(share);
                    }
                }
            }
        }
        votes
    }

    fn weight_at(&self, angle: usize, offset: isize) -> u32 {
        if offset < 0 || offset as usize >= self.offsets {
            return 0;
        }
        self.weight
            .get(angle * self.offsets + offset as usize)
            .copied()
            .unwrap_or(0)
    }

    fn is_peak(&self, angle: usize, offset: usize, weight: u32) -> bool {
        for da in -PEAK_ANGLE_REACH..=PEAK_ANGLE_REACH {
            for dr in -PEAK_OFFSET_REACH..=PEAK_OFFSET_REACH {
                let (turned, flipped) = wrapped(angle, da);
                let place = if flipped {
                    self.offsets as isize - 1 - offset as isize
                } else {
                    offset as isize
                };
                let other = self.weight_at(turned, place + dr);
                let earlier = da < 0 || (da == 0 && dr < 0);
                if other > weight || (other == weight && earlier && (da, dr) != (0, 0)) {
                    return false;
                }
            }
        }
        true
    }

    fn peaks(&self, min_count: u16) -> Vec<Peak> {
        let mut sectors: Vec<Vec<Peak>> = (0..SECTORS).map(|_| Vec::new()).collect();
        for angle in 0..ANGLE_BINS {
            for offset in 0..self.offsets {
                let cell = angle * self.offsets + offset;
                let weight = self.weight.get(cell).copied().unwrap_or(0);
                let count = self.count.get(cell).copied().unwrap_or(0);
                if count < min_count || !self.is_peak(angle, offset, weight) {
                    continue;
                }
                if let Some(sector) = sectors.get_mut(angle * SECTORS / ANGLE_BINS) {
                    sector.push(Peak { angle, offset, weight });
                }
            }
        }
        let (mut strongest, mut outermost) = (Vec::new(), Vec::new());
        for sector in sectors {
            self.shortlist(sector, &mut strongest, &mut outermost);
        }
        strongest.sort_by_key(|peak| std::cmp::Reverse(peak.weight));
        strongest.truncate(MAX_STRONGEST);
        outermost.sort_by_key(|peak| std::cmp::Reverse(peak.weight));
        outermost.truncate(MAX_OUTERMOST);
        strongest.extend(outermost);
        strongest
    }

    fn shortlist(&self, mut sector: Vec<Peak>, strongest: &mut Vec<Peak>, outermost: &mut Vec<Peak>) {
        sector.sort_by_key(|peak| std::cmp::Reverse(peak.weight));
        let mut rest = sector.split_off(STRONGEST_PER_SECTOR.min(sector.len()));
        strongest.extend(sector);
        let depth = |peak: &Peak| {
            let (nx, ny) = normal_of(peak.angle);
            peak.offset as f64 - self.reach - nx * self.centre.0 - ny * self.centre.1
        };
        rest.sort_by(|a, b| depth(a).total_cmp(&depth(b)));
        let tail = rest.split_off(rest.len().saturating_sub(OUTERMOST_PER_SECTOR));
        rest.truncate(OUTERMOST_PER_SECTOR);
        outermost.extend(rest);
        outermost.extend(tail);
    }
}

pub(crate) fn find_lines(edges: &Edges) -> Vec<Line> {
    let shorter = edges.width.min(edges.height) as f64;
    let min_count = (MIN_LENGTH_FRACTION * shorter).max(8.0) as u16 * COUNT_UNIT;
    let votes = Votes::cast(edges);
    let centre = Point::new(edges.width as f64 / 2.0, edges.height as f64 / 2.0);
    let reach = votes.reach;
    let mut lines: Vec<Line> = Vec::new();
    for peak in votes.peaks(min_count) {
        let (nx, ny) = normal_of(peak.angle);
        let rough = Line::bare(nx, ny, peak.offset as f64 - reach);
        if lines.iter().any(|kept| kept.follows(&rough)) {
            continue;
        }
        let Some(fitted) = rough.settled(edges) else {
            continue;
        };
        let repeated = lines.iter().any(|kept| {
            let turn = kept.turn_to(&fitted);
            turn.abs() > SAME_LINE_TURN
                && (kept.side_of(centre) - turn.signum() * fitted.side_of(centre)).abs() < SAME_LINE_GAP
        });
        if !repeated {
            lines.push(fitted.profiled(edges));
        }
    }
    lines
}
