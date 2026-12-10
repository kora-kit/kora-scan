const INK: f32 = 0.3;
const CERTAIN: f32 = 0.6;
const GROW: f32 = 1.5;
const MIN_SIDE: usize = 3;
const MAX_REGIONS: usize = 1000;

#[derive(Debug, Clone, Copy, PartialEq)]
pub(crate) struct Region {
    pub(crate) x: f32,
    pub(crate) y: f32,
    pub(crate) width: f32,
    pub(crate) height: f32,
}

pub(crate) fn regions(map: &[f32], width: usize, height: usize) -> Vec<Region> {
    let mut seen = vec![false; map.len()];
    let mut found = Vec::new();
    let mut stack = Vec::new();
    for start in 0..map.len() {
        if seen[start] || map[start] <= INK {
            continue;
        }
        let (mut left, mut right, mut top, mut bottom) = (width, 0, height, 0);
        let (mut total, mut count) = (0.0_f32, 0_usize);
        seen[start] = true;
        stack.push(start);
        while let Some(at) = stack.pop() {
            let (x, y) = (at % width, at / width);
            (left, right, top, bottom) = (left.min(x), right.max(x), top.min(y), bottom.max(y));
            total += map[at];
            count += 1;
            let around = [
                (x > 0).then(|| at - 1),
                (x + 1 < width).then(|| at + 1),
                (y > 0).then(|| at - width),
                (y + 1 < height).then(|| at + width),
            ];
            for next in around.into_iter().flatten() {
                if !seen[next] && map[next] > INK {
                    seen[next] = true;
                    stack.push(next);
                }
            }
        }
        let (w, h) = (right - left + 1, bottom - top + 1);
        if w < MIN_SIDE || h < MIN_SIDE || total / (count as f32) < CERTAIN {
            continue;
        }
        let (w, h) = (w as f32, h as f32);
        let grow = w * h * GROW / (2.0 * (w + h));
        let x = (left as f32 - grow).max(0.0);
        let y = (top as f32 - grow).max(0.0);
        found.push(Region {
            x: x / width as f32,
            y: y / height as f32,
            width: ((left as f32 + w + grow).min(width as f32) - x) / width as f32,
            height: ((top as f32 + h + grow).min(height as f32) - y) / height as f32,
        });
        if found.len() == MAX_REGIONS {
            break;
        }
    }
    in_reading_order(found)
}

fn in_reading_order(mut found: Vec<Region>) -> Vec<Region> {
    found.sort_by(|a, b| (a.y + a.height / 2.0).total_cmp(&(b.y + b.height / 2.0)));
    let mut ordered: Vec<Region> = Vec::with_capacity(found.len());
    let mut row: Vec<Region> = Vec::new();
    for region in found {
        let same_row = row
            .first()
            .is_some_and(|first| region.y + region.height / 2.0 < first.y + first.height * 0.75);
        if !same_row {
            row.sort_by(|a, b| a.x.total_cmp(&b.x));
            ordered.append(&mut row);
        }
        row.push(region);
    }
    row.sort_by(|a, b| a.x.total_cmp(&b.x));
    ordered.append(&mut row);
    ordered
}
