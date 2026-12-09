use std::io::Cursor;

use image::codecs::png::{PngDecoder, PngEncoder};
use image::{DynamicImage, ExtendedColorType, ImageDecoder, ImageEncoder, Rgba, RgbaImage};

use crate::error::ImagingError;

pub const MAX_INK_POINTS: usize = 20_000;
pub const MAX_INK_SIDE: u32 = 2000;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Default)]
#[non_exhaustive]
pub enum InkColour {
    #[default]
    Black,
    Blue,
}

impl InkColour {
    pub fn rgb(self) -> [u8; 3] {
        match self {
            Self::Black => [18, 18, 24],
            Self::Blue => [22, 54, 166],
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq)]
pub struct InkPoint {
    pub x: f32,
    pub y: f32,
    pub pressure: f32,
}

struct Dot {
    x: f32,
    y: f32,
    radius: f32,
}

pub fn rasterize_ink(
    strokes: &[Vec<InkPoint>],
    stroke_width: f32,
    scale: f32,
    colour: InkColour,
) -> Result<RgbaImage, ImagingError> {
    let count: usize = strokes.iter().map(Vec::len).sum();
    if count == 0 {
        return Err(ImagingError::EmptyDrawing);
    }
    let valid = |v: f32| v.is_finite();
    if count > MAX_INK_POINTS
        || !(valid(stroke_width) && stroke_width > 0.0 && valid(scale) && scale > 0.0)
        || strokes
            .iter()
            .flatten()
            .any(|p| !(valid(p.x) && valid(p.y) && valid(p.pressure)))
    {
        return Err(ImagingError::InvalidDrawing);
    }
    let base = stroke_width / 2.0;
    let pad = base * 1.5 + 1.0;
    let points = || strokes.iter().flatten();
    let min_x = points().map(|p| p.x).fold(f32::INFINITY, f32::min) - pad;
    let min_y = points().map(|p| p.y).fold(f32::INFINITY, f32::min) - pad;
    let max_x = points().map(|p| p.x).fold(f32::NEG_INFINITY, f32::max) + pad;
    let max_y = points().map(|p| p.y).fold(f32::NEG_INFINITY, f32::max) + pad;
    let longest = (max_x - min_x).max(max_y - min_y);
    let scale = scale.min(MAX_INK_SIDE as f32 / longest);
    let width = pixels((max_x - min_x) * scale);
    let height = pixels((max_y - min_y) * scale);
    let mut coverage = vec![0.0_f32; width as usize * height as usize];
    for stroke in strokes {
        let dots: Vec<Dot> = stroke
            .iter()
            .map(|p| Dot {
                x: (p.x - min_x) * scale,
                y: (p.y - min_y) * scale,
                radius: base * (0.5 + p.pressure.clamp(0.0, 1.0)) * scale,
            })
            .collect();
        match dots.as_slice() {
            [single] => capsule(&mut coverage, width, height, single, single),
            many => {
                for pair in many.windows(2) {
                    if let [a, b] = pair {
                        capsule(&mut coverage, width, height, a, b);
                    }
                }
            }
        }
    }
    let [red, green, blue] = colour.rgb();
    Ok(RgbaImage::from_fn(width, height, |x, y| {
        let alpha = coverage[y as usize * width as usize + x as usize];
        Rgba([red, green, blue, (alpha * 255.0).round() as u8])
    }))
}

fn pixels(length: f32) -> u32 {
    (length.ceil() as u32).clamp(1, MAX_INK_SIDE)
}

fn capsule(coverage: &mut [f32], width: u32, height: u32, a: &Dot, b: &Dot) {
    let radius = (a.radius + b.radius) / 2.0;
    let reach = radius + 1.0;
    let left = (a.x.min(b.x) - reach).floor().max(0.0) as u32;
    let top = (a.y.min(b.y) - reach).floor().max(0.0) as u32;
    let right = ((a.x.max(b.x) + reach).ceil() as u32).min(width);
    let bottom = ((a.y.max(b.y) + reach).ceil() as u32).min(height);
    let (dx, dy) = (b.x - a.x, b.y - a.y);
    let length = dx * dx + dy * dy;
    for y in top..bottom {
        for x in left..right {
            let (px, py) = (x as f32 + 0.5, y as f32 + 0.5);
            let t = if length > 0.0 {
                (((px - a.x) * dx + (py - a.y) * dy) / length).clamp(0.0, 1.0)
            } else {
                0.0
            };
            let distance = (px - (a.x + t * dx)).hypot(py - (a.y + t * dy));
            let cover = (radius + 0.5 - distance).clamp(0.0, 1.0);
            let cell = &mut coverage[y as usize * width as usize + x as usize];
            *cell = cell.max(cover);
        }
    }
}

pub fn encode_ink(ink: &RgbaImage) -> Result<Vec<u8>, ImagingError> {
    let mut bytes = Vec::new();
    PngEncoder::new(&mut bytes)
        .write_image(ink.as_raw(), ink.width(), ink.height(), ExtendedColorType::Rgba8)
        .map_err(|_| ImagingError::Encoding)?;
    Ok(bytes)
}

pub fn decode_ink(bytes: &[u8]) -> Result<RgbaImage, ImagingError> {
    let decoder = PngDecoder::new(Cursor::new(bytes)).map_err(|_| ImagingError::Damaged)?;
    let (width, height) = decoder.dimensions();
    if width > MAX_INK_SIDE || height > MAX_INK_SIDE {
        return Err(ImagingError::Damaged);
    }
    let image = DynamicImage::from_decoder(decoder).map_err(|_| ImagingError::Damaged)?;
    Ok(image.to_rgba8())
}
