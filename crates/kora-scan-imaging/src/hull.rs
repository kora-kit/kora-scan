use crate::geometry::{Point, Quad};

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
