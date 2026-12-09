use std::f64::consts::TAU;

use crate::edges::Edges;
use crate::geometry::Point;

const ANGLE_BINS: usize = 180;
const VOTE_SPREAD: isize = 2;
const WEIGHT_CAP: f32 = 64.0;
const PEAK_ANGLE_REACH: isize = 3;
const PEAK_OFFSET_REACH: isize = 4;
const SECTORS: usize = 30;
const STRONGEST_PER_SECTOR: usize = 8;
const OUTERMOST_PER_SECTOR: usize = 2;
const MAX_STRONGEST: usize = 64;
const MAX_OUTERMOST: usize = 32;
const MIN_LENGTH_FRACTION: f64 = 0.12;
const ALIGNED: f64 = 0.94;
const WIDE_BAND: i32 = 3;
const NARROW_BAND: i32 = 2;
const SAME_LINE_TURN: f64 = 0.9976;
const SAME_LINE_GAP: f64 = 3.0;

#[derive(Debug, Clone)]
pub(crate) struct Line {
    pub nx: f64,
    pub ny: f64,
    pub rho: f64,
    start: f64,
    covered: Vec<u32>,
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
        (-band..=band).any(|off| {
            let (x, y) = self.along(t, f64::from(off));
            edges
                .at(x, y)
                .is_some_and(|e| f64::from(e.nx) * self.nx + f64::from(e.ny) * self.ny >= ALIGNED)
        })
    }

    pub(crate) fn refit(&self, edges: &Edges, band: i32, from: f64, to: f64) -> Option<Line> {
        let (mut sum, mut sx, mut sy, mut sxx, mut sxy, mut syy, mut seen) = (0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0_usize);
        let steps = (to - from).max(0.0) as usize;
        for step in 0..=steps {
            for off in -band..=band {
                let (x, y) = self.along(from + step as f64, f64::from(off));
                let Some(edge) = edges.at(x, y) else { continue };
                if f64::from(edge.nx) * self.nx + f64::from(edge.ny) * self.ny < ALIGNED {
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

    fn profiled(mut self, edges: &Edges) -> Self {
        let reach = (edges.width as f64).hypot(edges.height as f64).ceil();
        let steps = (2.0 * reach) as usize;
        let mut covered = Vec::with_capacity(steps + 1);
        let mut total = 0_u32;
        covered.push(total);
        for step in 0..steps {
            total += u32::from(self.supported(edges, step as f64 - reach, 1));
            covered.push(total);
        }
        self.start = -reach;
        self.covered = covered;
        self
    }

    pub(crate) fn support(&self, a: Point, b: Point) -> f64 {
        let (ta, tb) = (self.place(a), self.place(b));
        let last = self.covered.len().saturating_sub(1);
        let slot = |t: f64| ((t - self.start).round().max(0.0) as usize).min(last);
        let (i, j) = (slot(ta.min(tb)), slot(ta.max(tb)));
        let hits = self.covered.get(j).copied().unwrap_or(0) - self.covered.get(i).copied().unwrap_or(0);
        f64::from(hits) / (ta - tb).abs().max(1.0)
    }

    pub(crate) fn span(&self, a: Point, b: Point) -> (f64, f64) {
        let (ta, tb) = (self.place(a), self.place(b));
        (ta.min(tb), ta.max(tb))
    }
}

fn normal_of(bin: usize) -> (f64, f64) {
    let angle = TAU * bin as f64 / ANGLE_BINS as f64;
    (angle.cos(), angle.sin())
}

fn wrapped(bin: usize, shift: isize) -> usize {
    (bin as isize + shift).rem_euclid(ANGLE_BINS as isize) as usize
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
            let angle = f64::from(edge.ny).atan2(f64::from(edge.nx)).rem_euclid(TAU);
            let bin = (angle / TAU * ANGLE_BINS as f64).round() as usize % ANGLE_BINS;
            let (px, py) = (x as f64 + 0.5, y as f64 + 0.5);
            for shift in -VOTE_SPREAD..=VOTE_SPREAD {
                let at = wrapped(bin, shift);
                let Some(&(nx, ny)) = normals.get(at) else { continue };
                let offset = (px * nx + py * ny + reach).round().max(0.0) as usize;
                let cell = at * offsets + offset.min(offsets - 1);
                if let (Some(w), Some(c)) = (votes.weight.get_mut(cell), votes.count.get_mut(cell)) {
                    *w += edge.strength.min(WEIGHT_CAP) as u32;
                    *c = c.saturating_add(1);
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
                let other = self.weight_at(wrapped(angle, da), offset as isize + dr);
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
    let min_count = (MIN_LENGTH_FRACTION * shorter).max(8.0) as u16;
    let votes = Votes::cast(edges);
    let centre = Point::new(edges.width as f64 / 2.0, edges.height as f64 / 2.0);
    let reach = votes.reach;
    let mut lines: Vec<Line> = Vec::new();
    for peak in votes.peaks(min_count) {
        let (nx, ny) = normal_of(peak.angle);
        let rough = Line::bare(nx, ny, peak.offset as f64 - reach);
        let Some(fitted) = rough
            .refit(edges, WIDE_BAND, -reach, reach)
            .and_then(|line| line.refit(edges, NARROW_BAND, -reach, reach))
        else {
            continue;
        };
        let repeated = lines.iter().any(|kept| {
            kept.turn_to(&fitted) > SAME_LINE_TURN
                && (kept.side_of(centre) - fitted.side_of(centre)).abs() < SAME_LINE_GAP
        });
        if !repeated {
            lines.push(fitted.profiled(edges));
        }
    }
    lines
}
