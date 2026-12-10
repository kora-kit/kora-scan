use crate::edges::Edges;
use crate::geometry::Point;
use crate::lines::Line;

const OPPOSITE_TURN: f64 = 0.64;
const ADJACENT_TURN: f64 = 0.82;
const MIN_PAGE_FRACTION: f64 = 0.05;
const MIN_SIDE_FRACTION: f64 = 0.08;
const MIN_SIDE_SUPPORT: f64 = 0.5;
const MIN_MEAN_SUPPORT: f64 = 0.65;
const MAX_BEND: f64 = 0.12;
const USUAL_BEND: f64 = 0.06;
const OUTSIDE_SLACK: f64 = 2.0;
const END_TRIM: f64 = 0.08;
const FIT_BAND: i32 = 2;
const MIN_FIT_TURN: f64 = 0.99;
const MAX_PAIRS: usize = 600;
const ROUNDING: f64 = 0.07;
const OPEN_COST: f64 = 3.0;
const CORNER_SLACK: f64 = 0.4;

struct Found<'a> {
    sides: [&'a Line; 4],
    corners: [Point; 4],
    score: f64,
}

fn area(corners: &[Point; 4]) -> f64 {
    let twice: f64 = (0..4)
        .map(|i| {
            let (a, b) = (corners[i], corners[(i + 1) % 4]);
            a.x * b.y - b.x * a.y
        })
        .sum();
    twice.abs() / 2.0
}

fn convex(corners: &[Point; 4]) -> bool {
    let turns = (0..4).map(|i| {
        let (a, b, c) = (corners[i], corners[(i + 1) % 4], corners[(i + 2) % 4]);
        (b.x - a.x) * (c.y - b.y) - (b.y - a.y) * (c.x - b.x)
    });
    let signs: Vec<bool> = turns.map(|t| t > 0.0).collect();
    signs.iter().all(|&s| s) || signs.iter().all(|&s| !s)
}

fn weigh<'a>(sides: [&'a Line; 4], edges: &Edges) -> Option<Found<'a>> {
    let [a, c, b, d] = sides;
    let corners = [a.crossing(c)?, c.crossing(b)?, b.crossing(d)?, d.crossing(a)?];
    let (w, h) = (edges.width as f64, edges.height as f64);
    let inside = |p: &Point| {
        p.x >= -OUTSIDE_SLACK && p.y >= -OUTSIDE_SLACK && p.x <= w + OUTSIDE_SLACK && p.y <= h + OUTSIDE_SLACK
    };
    if !corners.iter().all(inside) || !convex(&corners) {
        return None;
    }
    let meeting = [(a, c), (c, b), (b, d), (d, a)];
    let met = |(corner, (one, other)): (&Point, &(&Line, &Line))| {
        one.reaches(*corner, CORNER_SLACK) && other.reaches(*corner, CORNER_SLACK)
    };
    if !corners.iter().zip(&meeting).all(met) {
        return None;
    }
    let size = area(&corners);
    if size < MIN_PAGE_FRACTION * w * h {
        return None;
    }
    let ends = [
        (corners[3], corners[0]),
        (corners[0], corners[1]),
        (corners[1], corners[2]),
        (corners[2], corners[3]),
    ];
    let min_side = MIN_SIDE_FRACTION * w.min(h);
    let (mut total, mut closed, mut bends) = (0.0, [1.0_f64; 4], [0.0_f64; 4]);
    for (index, (line, (from, to))) in sides.iter().zip(ends).enumerate() {
        let support = line.support(from, to, ROUNDING, 1.0 - ROUNDING);
        let bend = line.bend(from, to, ROUNDING, 1.0 - ROUNDING);
        bends[index] = bend;
        if from.distance(to) < min_side || support < MIN_SIDE_SUPPORT || bend > MAX_BEND {
            return None;
        }
        total += support;
        let length = from.distance(to).max(1.0);
        let opened = |corner: Point, far: Point| {
            ((line.short_of(corner, far) / length - ROUNDING).max(0.0) * OPEN_COST + 1.0).recip()
        };
        closed[(index + 3) % 4] = closed[(index + 3) % 4].min(opened(from, to));
        closed[index] = closed[index].min(opened(to, from));
    }
    let mean = total / 4.0;
    bends.sort_by(f64::total_cmp);
    if bends[2] > USUAL_BEND {
        return None;
    }
    let closed: f64 = closed.iter().product();
    (mean >= MIN_MEAN_SUPPORT).then_some(Found {
        sides,
        corners,
        score: size * mean * closed,
    })
}

fn sharpened(found: &Found<'_>, edges: &Edges) -> Option<[Point; 4]> {
    let [a, c, b, d] = found.sides;
    let k = found.corners;
    let ends = [(k[3], k[0]), (k[0], k[1]), (k[1], k[2]), (k[2], k[3])];
    let mut fitted = Vec::with_capacity(4);
    for (line, (from, to)) in [a, c, b, d].into_iter().zip(ends) {
        let (start, end) = line.span(from, to);
        let trim = END_TRIM * (end - start);
        let better = line
            .refit(edges, FIT_BAND, start + trim, end - trim)
            .filter(|fit| fit.turn_to(line) >= MIN_FIT_TURN);
        fitted.push(better.unwrap_or_else(|| line.clone()));
    }
    let [a, c, b, d] = <[Line; 4]>::try_from(fitted).ok()?;
    Some([a.crossing(&c)?, c.crossing(&b)?, b.crossing(&d)?, d.crossing(&a)?])
}

fn best_found<'a>(lines: &'a [Line], edges: &Edges) -> Option<Found<'a>> {
    let mut pairs = Vec::new();
    for (i, a) in lines.iter().enumerate() {
        for b in lines.iter().skip(i + 1) {
            if a.turn_to(b).abs() >= OPPOSITE_TURN {
                pairs.push((a, b));
            }
        }
    }
    let centre = Point::new(edges.width as f64 / 2.0, edges.height as f64 / 2.0);
    let apart = |pair: &(&Line, &Line)| {
        (pair.0.side_of(centre) - pair.0.turn_to(pair.1).signum() * pair.1.side_of(centre)).abs()
    };
    pairs.sort_by(|p, q| apart(q).total_cmp(&apart(p)));
    pairs.truncate(MAX_PAIRS);
    let mut best: Option<Found<'_>> = None;
    for (i, &(a, b)) in pairs.iter().enumerate() {
        for &(c, d) in pairs.iter().skip(i + 1) {
            let crosses = [a.turn_to(c), a.turn_to(d), b.turn_to(c), b.turn_to(d)];
            if crosses.iter().any(|turn| turn.abs() > ADJACENT_TURN) {
                continue;
            }
            if let Some(found) = weigh([a, c, b, d], edges)
                && best.as_ref().is_none_or(|kept| found.score > kept.score)
            {
                best = Some(found);
            }
        }
    }
    best
}

pub(crate) fn best_quad(lines: &[Line], edges: &Edges) -> Option<[Point; 4]> {
    let found = best_found(lines, edges)?;
    let (w, h) = (edges.width as f64, edges.height as f64);
    let corners = sharpened(&found, edges).unwrap_or(found.corners);
    Some(corners.map(|p| Point::new(p.x.clamp(0.0, w), p.y.clamp(0.0, h))))
}
