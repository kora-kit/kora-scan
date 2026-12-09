use std::f64::consts::TAU;

use brick_scan_imaging::RgbImage;
use image::Rgb;

type Colour = [f64; 3];

const YELLOW: Colour = [232.0, 200.0, 62.0];
const TEAL: Colour = [42.0, 150.0, 150.0];
const BROWN: Colour = [122.0, 82.0, 50.0];
const CONTOUR: Colour = [30.0, 26.0, 28.0];
const PINK: Colour = [236.0, 150.0, 176.0];
const DEEP_PINK: Colour = [214.0, 120.0, 152.0];
const PORTRAIT: Colour = [150.0, 120.0, 110.0];
const FACE: Colour = [206.0, 172.0, 150.0];
const PRINT: Colour = [60.0, 40.0, 60.0];
const SHEET: Colour = [236.0, 234.0, 228.0];
const FILM: Colour = [250.0, 250.0, 250.0];
const FILM_HAZE: f64 = 0.12;
const FILM_EDGE: f64 = 0.3;
const FILM_MARGIN: f64 = 0.05;
const FILM_LINE: f64 = 0.006;
const CARD_CORNER: f64 = 0.074;
const BLUR_OF_WIDTH: f64 = 0.0012;
const NOISE: f64 = 8.0;
const FIT: f64 = 0.96;

pub const CARD_SHAPE: f64 = 85.6 / 54.0;
pub const SHEET_SHAPE: f64 = 297.0 / 210.0;

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Subject {
    Card,
    Sheet,
    Nothing,
}

#[derive(Clone, Copy, Debug)]
pub struct Clutter {
    pub width: u32,
    pub height: u32,
    pub subject: Subject,
    pub fill: f64,
    pub degrees: f64,
    pub seed: u32,
    pub sleeve: bool,
    pub glare: bool,
    pub plain: bool,
}

struct Placed {
    centre: (f64, f64),
    half: (f64, f64),
    sin: f64,
    cos: f64,
    corner: f64,
}

fn mix(a: Colour, b: Colour, t: f64) -> Colour {
    std::array::from_fn(|i| a[i] + (b[i] - a[i]) * t)
}

fn scatter(x: u32, y: u32, seed: u32) -> f64 {
    let mut state = x
        .wrapping_mul(0x9E37_79B1)
        .wrapping_add(y.wrapping_mul(0x85EB_CA77))
        .wrapping_add(seed.wrapping_mul(0xC2B2_AE3D));
    for _ in 0..3 {
        state = state.wrapping_mul(1_664_525).wrapping_add(1_013_904_223);
        state ^= state >> 15;
    }
    f64::from(state >> 8) / f64::from(1_u32 << 24)
}

fn fabric(x: f64, y: f64, seed: u32) -> Colour {
    let phase = |k: u32| TAU * scatter(k, 7, seed);
    let swell = (TAU * (3.1 * x + 1.3 * y) + phase(1)).sin()
        + (TAU * (-1.7 * x + 4.3 * y) + phase(2)).sin()
        + (TAU * (5.3 * x + 2.9 * y) + phase(3)).sin()
        + (TAU * (2.2 * x - 6.1 * y) + phase(4)).sin();
    let pitch = 0.17;
    let (cell_x, cell_y) = ((x / pitch).floor(), (y / pitch).floor());
    let (ix, iy) = (cell_x as i64 as u32, cell_y as i64 as u32);
    let motif_x = (cell_x + 0.3 + 0.4 * scatter(ix, iy, seed)) * pitch;
    let motif_y = (cell_y + 0.3 + 0.4 * scatter(iy, ix, seed + 1)) * pitch;
    let from_motif = (x - motif_x).hypot(y - motif_y);
    if (from_motif - 0.036).abs() < 0.003 {
        return CONTOUR;
    }
    if from_motif < 0.036 {
        return if (ix + iy) % 2 == 0 { BROWN } else { TEAL };
    }
    if (swell + 0.8).abs() < 0.13 || (swell - 0.7).abs() < 0.13 {
        return CONTOUR;
    }
    if swell < -0.8 {
        TEAL
    } else if swell < 0.7 {
        YELLOW
    } else {
        BROWN
    }
}

fn card_face(a: f64, b: f64) -> Colour {
    if b < -0.62 {
        return DEEP_PINK;
    }
    if (-0.85..-0.35).contains(&a) && (-0.4..0.75).contains(&b) {
        let oval = ((a + 0.6) / 0.16).hypot((b - 0.1) / 0.32);
        return if oval < 1.0 { FACE } else { PORTRAIT };
    }
    let row = (b + 0.36).rem_euclid(0.25);
    let lettered = (-0.2..0.85).contains(&a) && (-0.36..0.8).contains(&b) && row < 0.08;
    if lettered && (a + 0.2).rem_euclid(0.21) < 0.16 {
        PRINT
    } else {
        PINK
    }
}

fn sheet_face(a: f64, b: f64) -> Colour {
    if (0.3..0.8).contains(&a) && (-0.85..-0.5).contains(&b) {
        return PORTRAIT;
    }
    let row = (b + 0.82).rem_euclid(0.075);
    let lettered = (-0.82..0.82).contains(&a) && (-0.4..0.84).contains(&b) && row < 0.028;
    if lettered && (a + 0.82).rem_euclid(0.19) < 0.15 {
        PRINT
    } else {
        SHEET
    }
}

impl Placed {
    fn local(&self, x: f64, y: f64) -> (f64, f64) {
        let (dx, dy) = (x - self.centre.0, y - self.centre.1);
        (dx * self.cos + dy * self.sin, -dx * self.sin + dy * self.cos)
    }

    fn outside_by(&self, local: (f64, f64), grown: f64) -> f64 {
        let radius = self.corner + grown;
        let qx = local.0.abs() - (self.half.0 + grown) + radius;
        let qy = local.1.abs() - (self.half.1 + grown) + radius;
        qx.max(0.0).hypot(qy.max(0.0)) + qx.max(qy).min(0.0) - radius
    }
}

impl Clutter {
    pub fn live(width: u32, subject: Subject, fill: f64, degrees: f64) -> Self {
        Self {
            width,
            height: (f64::from(width) * 9.0 / 16.0).round() as u32,
            subject,
            fill,
            degrees,
            seed: width + (fill * 100.0) as u32 + degrees as u32,
            sleeve: true,
            glare: true,
            plain: false,
        }
    }

    fn tall(&self) -> f64 {
        f64::from(self.height) / f64::from(self.width)
    }

    fn placed(&self) -> Option<Placed> {
        let shape = match self.subject {
            Subject::Card => CARD_SHAPE,
            Subject::Sheet => SHEET_SHAPE,
            Subject::Nothing => return None,
        };
        let (sin, cos) = self.degrees.to_radians().sin_cos();
        let (sin_abs, cos_abs) = (sin.abs(), cos.abs());
        let across_limit = FIT / (cos_abs + sin_abs / shape);
        let down_limit = FIT * self.tall() / (sin_abs + cos_abs / shape);
        let across = self.fill.min(across_limit).min(down_limit);
        let corner = if self.subject == Subject::Card {
            CARD_CORNER * across / 2.0
        } else {
            0.0
        };
        Some(Placed {
            centre: (0.5, self.tall() / 2.0),
            half: (across / 2.0, across / shape / 2.0),
            sin,
            cos,
            corner,
        })
    }

    pub fn corners(&self) -> Option<[(f64, f64); 4]> {
        let placed = self.placed()?;
        let width = f64::from(self.width);
        Some([(-1.0, -1.0), (1.0, -1.0), (1.0, 1.0), (-1.0, 1.0)].map(|(sx, sy)| {
            let (lx, ly) = (sx * placed.half.0, sy * placed.half.1);
            (
                (placed.centre.0 + lx * placed.cos - ly * placed.sin) * width,
                (placed.centre.1 + lx * placed.sin + ly * placed.cos) * width,
            )
        }))
    }

    fn colour(&self, placed: Option<&Placed>, x: f64, y: f64) -> Colour {
        let ground = if self.plain { BROWN } else { fabric(x, y, self.seed) };
        let Some(placed) = placed else { return ground };
        let local = placed.local(x, y);
        let beyond = placed.outside_by(local, 0.0);
        let margin = FILM_MARGIN * placed.half.0;
        let beyond_film = placed.outside_by(local, margin);
        let (a, b) = (local.0 / placed.half.0, local.1 / placed.half.1);
        let shine = if self.glare {
            90.0 * (-((a - 0.45) / 0.5).powi(2) - ((b + 0.5) / 0.6).powi(2)).exp()
        } else {
            0.0
        };
        let base = if beyond <= 0.0 {
            match self.subject {
                Subject::Card => card_face(a, b),
                _ => sheet_face(a, b),
            }
        } else if !self.sleeve || beyond_film > FILM_LINE * placed.half.0 {
            return ground;
        } else if beyond_film.abs() <= FILM_LINE * placed.half.0 {
            mix(ground, FILM, FILM_EDGE)
        } else {
            mix(ground, FILM, FILM_HAZE)
        };
        base.map(|v| v + shine)
    }

    pub fn photo(&self) -> RgbImage {
        let placed = self.placed();
        let (w, h) = (self.width as usize, self.height as usize);
        let scale = 1.0 / f64::from(self.width);
        let mut sharp = vec![[0.0_f64; 3]; w * h];
        for (index, pixel) in sharp.iter_mut().enumerate() {
            let (px, py) = ((index % w) as f64, (index / w) as f64);
            for (dx, dy) in [(0.25, 0.25), (0.75, 0.25), (0.25, 0.75), (0.75, 0.75)] {
                let c = self.colour(placed.as_ref(), (px + dx) * scale, (py + dy) * scale);
                for (sum, v) in pixel.iter_mut().zip(c) {
                    *sum += v / 4.0;
                }
            }
        }
        let soft = blurred(&blurred(&sharp, w, h, 1, self.width), w, h, w, self.width);
        RgbImage::from_fn(self.width, self.height, |x, y| {
            let grain = NOISE * (scatter(x, y, self.seed + 17) - 0.5);
            Rgb(soft[y as usize * w + x as usize].map(|v| (v + grain).round().clamp(0.0, 255.0) as u8))
        })
    }

    pub fn luma(&self) -> Vec<u8> {
        self.photo()
            .pixels()
            .map(|p| {
                let [r, g, b] = p.0.map(f64::from);
                (0.299 * r + 0.587 * g + 0.114 * b).round() as u8
            })
            .collect()
    }
}

fn blurred(source: &[Colour], w: usize, h: usize, stride: usize, frame_width: u32) -> Vec<Colour> {
    let sigma = BLUR_OF_WIDTH * f64::from(frame_width);
    let reach = (3.0 * sigma).ceil() as isize;
    let weights: Vec<f64> = (-reach..=reach)
        .map(|k| (-(k as f64).powi(2) / (2.0 * sigma * sigma)).exp())
        .collect();
    let total: f64 = weights.iter().sum();
    let along = if stride == 1 { w } else { h } as isize;
    (0..w * h)
        .map(|index| {
            let place = if stride == 1 { index % w } else { index / w } as isize;
            let mut sum = [0.0; 3];
            for (k, weight) in (-reach..=reach).zip(&weights) {
                let at = (place + k).clamp(0, along - 1);
                let from = source[(index as isize + (at - place) * stride as isize) as usize];
                for (s, v) in sum.iter_mut().zip(from) {
                    *s += v * weight / total;
                }
            }
            sum
        })
        .collect()
}
