use image::RgbImage;

pub(crate) fn luminance(rgb: [u8; 3]) -> u8 {
    let [r, g, b] = rgb.map(u32::from);
    u8::try_from((r * 299 + g * 587 + b * 114 + 500) / 1000).unwrap_or(u8::MAX)
}

pub(crate) fn otsu_threshold(histogram: &[u64; 256]) -> u8 {
    let total: u64 = histogram.iter().sum();
    if total == 0 {
        return 128;
    }
    let weighted_total: f64 = histogram.iter().enumerate().map(|(v, &n)| v as f64 * n as f64).sum();
    let (mut below, mut weighted_below) = (0.0_f64, 0.0_f64);
    let (mut best, mut best_level) = (f64::MIN, 128_u8);
    for (level, &count) in histogram.iter().enumerate() {
        below += count as f64;
        weighted_below += level as f64 * count as f64;
        let above = total as f64 - below;
        if below == 0.0 || above == 0.0 {
            continue;
        }
        let mean_below = weighted_below / below;
        let mean_above = (weighted_total - weighted_below) / above;
        let spread = below * above * (mean_below - mean_above).powi(2);
        if spread > best {
            best = spread;
            best_level = u8::try_from(level).unwrap_or(u8::MAX);
        }
    }
    best_level
}

pub(crate) fn sample_bilinear(image: &RgbImage, x: f64, y: f64) -> [u8; 3] {
    let max_x = f64::from(image.width().saturating_sub(1));
    let max_y = f64::from(image.height().saturating_sub(1));
    let (x, y) = (x.clamp(0.0, max_x), y.clamp(0.0, max_y));
    let (x0, y0) = (x.floor(), y.floor());
    let (fx, fy) = (x - x0, y - y0);
    let (x0, y0) = (x0 as u32, y0 as u32);
    let x1 = (x0 + 1).min(image.width().saturating_sub(1));
    let y1 = (y0 + 1).min(image.height().saturating_sub(1));
    let pixel = |px: u32, py: u32| image.get_pixel_checked(px, py).map_or([0; 3], |p| p.0);
    let (a, b, c, d) = (pixel(x0, y0), pixel(x1, y0), pixel(x0, y1), pixel(x1, y1));
    let mut out = [0_u8; 3];
    for (channel, value) in out.iter_mut().enumerate() {
        let top = f64::from(a[channel]) * (1.0 - fx) + f64::from(b[channel]) * fx;
        let bottom = f64::from(c[channel]) * (1.0 - fx) + f64::from(d[channel]) * fx;
        *value = clamp_u8(top * (1.0 - fy) + bottom * fy);
    }
    out
}

pub(crate) fn clamp_u8(value: f64) -> u8 {
    value.round().clamp(0.0, 255.0) as u8
}
