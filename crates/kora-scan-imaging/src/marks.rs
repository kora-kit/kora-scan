use image::RgbImage;

const HIGHLIGHT_STRENGTH: f32 = 0.45;

#[derive(Debug, Clone, PartialEq)]
pub struct PageStroke {
    pub points: Vec<(f64, f64)>,
    pub width: f64,
    pub rgb: [u8; 3],
    pub highlight: bool,
}

pub fn draw_strokes(page: &mut RgbImage, strokes: &[PageStroke]) {
    let (page_width, page_height) = (f64::from(page.width()), f64::from(page.height()));
    for stroke in strokes {
        let sound = stroke.width.is_finite()
            && stroke.width > 0.0
            && !stroke.points.is_empty()
            && stroke.points.iter().all(|(x, y)| x.is_finite() && y.is_finite());
        if !sound {
            continue;
        }
        let radius = (stroke.width * page_width / 2.0).max(0.5) as f32;
        let dots: Vec<(f32, f32)> = stroke
            .points
            .iter()
            .map(|(x, y)| ((x * page_width) as f32, (y * page_height) as f32))
            .collect();
        draw(page, &dots, radius, stroke.rgb, stroke.highlight);
    }
}

fn draw(page: &mut RgbImage, dots: &[(f32, f32)], radius: f32, rgb: [u8; 3], highlight: bool) {
    let reach = radius + 1.0;
    let min = |pick: fn(&(f32, f32)) -> f32| dots.iter().map(pick).fold(f32::INFINITY, f32::min);
    let max = |pick: fn(&(f32, f32)) -> f32| dots.iter().map(pick).fold(f32::NEG_INFINITY, f32::max);
    let left = (min(|d| d.0) - reach).floor().max(0.0) as u32;
    let top = (min(|d| d.1) - reach).floor().max(0.0) as u32;
    let right = ((max(|d| d.0) + reach).ceil().max(0.0) as u32).min(page.width());
    let bottom = ((max(|d| d.1) + reach).ceil().max(0.0) as u32).min(page.height());
    if left >= right || top >= bottom {
        return;
    }
    let (width, height) = ((right - left) as usize, (bottom - top) as usize);
    let mut coverage = vec![0.0_f32; width * height];
    let mut segment = |a: (f32, f32), b: (f32, f32)| {
        let x0 = ((a.0.min(b.0) - reach).floor().max(left as f32) as u32).min(right);
        let y0 = ((a.1.min(b.1) - reach).floor().max(top as f32) as u32).min(bottom);
        let x1 = ((a.0.max(b.0) + reach).ceil().max(0.0) as u32).min(right);
        let y1 = ((a.1.max(b.1) + reach).ceil().max(0.0) as u32).min(bottom);
        let (dx, dy) = (b.0 - a.0, b.1 - a.1);
        let length = dx * dx + dy * dy;
        for y in y0..y1 {
            for x in x0..x1 {
                let (px, py) = (x as f32 + 0.5, y as f32 + 0.5);
                let t = if length > 0.0 {
                    (((px - a.0) * dx + (py - a.1) * dy) / length).clamp(0.0, 1.0)
                } else {
                    0.0
                };
                let distance = (px - (a.0 + t * dx)).hypot(py - (a.1 + t * dy));
                let cover = (radius + 0.5 - distance).clamp(0.0, 1.0);
                let cell = &mut coverage[(y - top) as usize * width + (x - left) as usize];
                *cell = cell.max(cover);
            }
        }
    };
    match dots {
        [single] => segment(*single, *single),
        many => {
            for pair in many.windows(2) {
                if let [a, b] = pair {
                    segment(*a, *b);
                }
            }
        }
    }
    for (index, cover) in coverage.iter().enumerate() {
        if *cover <= 0.0 {
            continue;
        }
        let (x, y) = (left + (index % width) as u32, top + (index / width) as u32);
        let paper = page.get_pixel_mut(x, y);
        for channel in 0..3 {
            let under = f32::from(paper[channel]);
            let ink = f32::from(rgb[channel]);
            let mixed = if highlight {
                under * (1.0 - cover * HIGHLIGHT_STRENGTH) + under * ink / 255.0 * cover * HIGHLIGHT_STRENGTH
            } else {
                under * (1.0 - cover) + ink * cover
            };
            paper[channel] = mixed.round().clamp(0.0, 255.0) as u8;
        }
    }
}
