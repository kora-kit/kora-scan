use image::RgbImage;
use image::imageops::thumbnail;

use crate::geometry::{Point, Quad};
use crate::hull::{convex_hull, largest_inscribed_quad, ordered, polygon_area};
use crate::raster::{luminance, otsu_threshold};

const WORK_SIDE: u32 = 400;
const MIN_SIDE: u32 = 16;
const MIN_PAGE_FRACTION: f64 = 0.05;
const MIN_QUAD_FILL_OF_HULL: f64 = 0.9;
const MIN_SOLIDITY: f64 = 0.6;

pub fn detect_page(image: &RgbImage) -> Option<Quad> {
    let (width, height) = image.dimensions();
    if width < MIN_SIDE || height < MIN_SIDE {
        return None;
    }
    let factor = (f64::from(width.max(height)) / f64::from(WORK_SIDE)).max(1.0);
    let work_w = ((f64::from(width) / factor).round() as u32).max(MIN_SIDE);
    let work_h = ((f64::from(height) / factor).round() as u32).max(MIN_SIDE);
    let small = thumbnail(image, work_w, work_h);
    let grey = Grey::from_image(&small).blurred().blurred();
    let page = grey.largest_inner_region()?;
    let quad = page_quad(&page, &grey)?;
    let (sx, sy) = (
        f64::from(width) / f64::from(work_w),
        f64::from(height) / f64::from(work_h),
    );
    let scaled = Quad::new(
        Point::new(quad.top_left.x * sx, quad.top_left.y * sy),
        Point::new(quad.top_right.x * sx, quad.top_right.y * sy),
        Point::new(quad.bottom_right.x * sx, quad.bottom_right.y * sy),
        Point::new(quad.bottom_left.x * sx, quad.bottom_left.y * sy),
    );
    scaled.validate(width, height).ok().map(|()| scaled)
}

struct Grey {
    width: usize,
    height: usize,
    values: Vec<u8>,
}

struct Region {
    pixels: Vec<(usize, usize)>,
    mask: Vec<bool>,
}

impl Grey {
    fn from_image(image: &RgbImage) -> Self {
        Self {
            width: image.width() as usize,
            height: image.height() as usize,
            values: image.pixels().map(|p| luminance(p.0)).collect(),
        }
    }

    fn value(&self, x: usize, y: usize) -> u32 {
        self.values.get(y * self.width + x).copied().map_or(0, u32::from)
    }

    fn blurred(&self) -> Self {
        let (w, h) = (self.width, self.height);
        let mut values = Vec::with_capacity(w * h);
        for y in 0..h {
            for x in 0..w {
                let mut sum = 0;
                let mut count = 0;
                for ny in y.saturating_sub(1)..(y + 2).min(h) {
                    for nx in x.saturating_sub(1)..(x + 2).min(w) {
                        sum += self.value(nx, ny);
                        count += 1;
                    }
                }
                values.push(u8::try_from(sum / count.max(1)).unwrap_or(u8::MAX));
            }
        }
        Self {
            width: w,
            height: h,
            values,
        }
    }

    fn largest_inner_region(&self) -> Option<Region> {
        let mut histogram = [0_u64; 256];
        for &v in &self.values {
            if let Some(bin) = histogram.get_mut(usize::from(v)) {
                *bin += 1;
            }
        }
        let threshold = otsu_threshold(&histogram);
        let bright: Vec<bool> = self.values.iter().map(|&v| v > threshold).collect();
        let dark: Vec<bool> = bright.iter().map(|&b| !b).collect();
        let candidates = [self.largest_component(&bright), self.largest_component(&dark)];
        let best = candidates.into_iter().flatten().max_by_key(|r| r.pixels.len())?;
        let minimum = MIN_PAGE_FRACTION * (self.width * self.height) as f64;
        ((best.pixels.len() as f64) >= minimum).then_some(best)
    }

    fn largest_component(&self, mask: &[bool]) -> Option<Region> {
        let (w, h) = (self.width, self.height);
        let mut seen = vec![false; w * h];
        let mut best: Option<Vec<(usize, usize)>> = None;
        for start in 0..w * h {
            if seen.get(start).copied().unwrap_or(true) || !mask.get(start).copied().unwrap_or(false) {
                continue;
            }
            let (pixels, touches_border) = flood(mask, &mut seen, w, h, start);
            if !touches_border && best.as_ref().is_none_or(|b| pixels.len() > b.len()) {
                best = Some(pixels);
            }
        }
        best.map(|pixels| {
            let mut region_mask = vec![false; w * h];
            for &(x, y) in &pixels {
                if let Some(cell) = region_mask.get_mut(y * w + x) {
                    *cell = true;
                }
            }
            Region {
                pixels,
                mask: region_mask,
            }
        })
    }
}

fn flood(mask: &[bool], seen: &mut [bool], w: usize, h: usize, start: usize) -> (Vec<(usize, usize)>, bool) {
    let mut pixels = Vec::new();
    let mut stack = vec![start];
    let mut touches_border = false;
    if let Some(cell) = seen.get_mut(start) {
        *cell = true;
    }
    while let Some(index) = stack.pop() {
        let (x, y) = (index % w, index / w);
        pixels.push((x, y));
        touches_border |= x == 0 || y == 0 || x + 1 == w || y + 1 == h;
        let neighbours = [
            (x > 0).then(|| index - 1),
            (x + 1 < w).then_some(index + 1),
            (y > 0).then(|| index - w),
            (y + 1 < h).then_some(index + w),
        ];
        for next in neighbours.into_iter().flatten() {
            let open = mask.get(next).copied().unwrap_or(false);
            if let Some(cell) = seen.get_mut(next)
                && open
                && !*cell
            {
                *cell = true;
                stack.push(next);
            }
        }
    }
    (pixels, touches_border)
}

fn page_quad(region: &Region, grey: &Grey) -> Option<Quad> {
    let (w, h) = (grey.width, grey.height);
    let inside = |x: usize, y: usize| region.mask.get(y * w + x).copied().unwrap_or(false);
    let mut outline = Vec::new();
    for &(x, y) in &region.pixels {
        let edge = x == 0
            || y == 0
            || x + 1 == w
            || y + 1 == h
            || !inside(x - 1, y)
            || !inside(x + 1, y)
            || !inside(x, y - 1)
            || !inside(x, y + 1);
        if edge {
            let (fx, fy) = (x as f64, y as f64);
            outline.extend([
                Point::new(fx, fy),
                Point::new(fx + 1.0, fy),
                Point::new(fx, fy + 1.0),
                Point::new(fx + 1.0, fy + 1.0),
            ]);
        }
    }
    let hull = convex_hull(outline);
    let hull_area = polygon_area(&hull);
    if hull.len() < 4 || hull_area <= 0.0 {
        return None;
    }
    let corners = largest_inscribed_quad(&hull)?;
    let quad_area = polygon_area(&corners);
    if quad_area < MIN_QUAD_FILL_OF_HULL * hull_area || (region.pixels.len() as f64) < MIN_SOLIDITY * hull_area {
        return None;
    }
    Some(ordered(corners))
}
