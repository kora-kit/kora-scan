use crate::geometry::{Point, Quad};

const REFINE_PASSES: usize = 3;

pub(crate) fn convex_hull(mut points: Vec<Point>) -> Vec<Point> {
    points.sort_by(|a, b| a.x.total_cmp(&b.x).then(a.y.total_cmp(&b.y)));
    points.dedup();
    if points.len() < 3 {
        return points;
    }
    let turn = |o: Point, a: Point, b: Point| (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x);
    let mut lower: Vec<Point> = Vec::new();
    for &p in &points {
        while let [.., o, a] = lower[..] {
            if turn(o, a, p) <= 0.0 {
                lower.pop();
            } else {
                break;
            }
        }
        lower.push(p);
    }
    let mut upper: Vec<Point> = Vec::new();
    for &p in points.iter().rev() {
        while let [.., o, a] = upper[..] {
            if turn(o, a, p) <= 0.0 {
                upper.pop();
            } else {
                break;
            }
        }
        upper.push(p);
    }
    lower.pop();
    upper.pop();
    lower.extend(upper);
    lower
}

pub(crate) fn polygon_area(points: &[Point]) -> f64 {
    let n = points.len();
    let twice: f64 = points
        .iter()
        .zip(points.iter().cycle().skip(1))
        .take(n)
        .map(|(a, b)| a.x * b.y - b.x * a.y)
        .sum();
    twice.abs() / 2.0
}

pub(crate) fn largest_inscribed_quad(hull: &[Point]) -> Option<[Point; 4]> {
    let mut far = (0.0, 0, 0);
    for (i, a) in hull.iter().enumerate() {
        for (j, b) in hull.iter().enumerate().skip(i + 1) {
            let d = a.distance(*b);
            if d > far.0 {
                far = (d, i, j);
            }
        }
    }
    let (a, c) = (*hull.get(far.1)?, *hull.get(far.2)?);
    let side = |p: Point| (c.x - a.x) * (p.y - a.y) - (c.y - a.y) * (p.x - a.x);
    let b = *hull.iter().max_by(|p, q| side(**p).total_cmp(&side(**q)))?;
    let d = *hull.iter().min_by(|p, q| side(**p).total_cmp(&side(**q)))?;
    let mut quad = [a, b, c, d];
    for _ in 0..REFINE_PASSES {
        for slot in 0..4 {
            let mut best = (polygon_area(&quad), quad.get(slot).copied()?);
            for &candidate in hull {
                let mut trial = quad;
                if let Some(cell) = trial.get_mut(slot) {
                    *cell = candidate;
                }
                let area = polygon_area(&trial);
                if area > best.0 {
                    best = (area, candidate);
                }
            }
            if let Some(cell) = quad.get_mut(slot) {
                *cell = best.1;
            }
        }
    }
    Some(quad)
}

pub(crate) fn ordered(corners: [Point; 4]) -> Quad {
    let cx = corners.iter().map(|p| p.x).sum::<f64>() / 4.0;
    let cy = corners.iter().map(|p| p.y).sum::<f64>() / 4.0;
    let mut sorted = corners;
    sorted.sort_by(|p, q| (p.y - cy).atan2(p.x - cx).total_cmp(&(q.y - cy).atan2(q.x - cx)));
    let start = sorted
        .iter()
        .enumerate()
        .min_by(|(_, p), (_, q)| (p.x + p.y).total_cmp(&(q.x + q.y)))
        .map_or(0, |(i, _)| i);
    sorted.rotate_left(start);
    let [top_left, top_right, bottom_right, bottom_left] = sorted;
    Quad::new(top_left, top_right, bottom_right, bottom_left)
}
