use image::{Rgb, RgbImage};

use crate::raster::clamp_u8;

pub const MIN_ADJUSTMENT: i8 = -100;
pub const MAX_ADJUSTMENT: i8 = 100;
const BRIGHTNESS_SPAN: f64 = 128.0;
const MIDDLE: f64 = 127.5;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Default)]
pub struct Adjustments {
    pub brightness: i8,
    pub contrast: i8,
}

impl Adjustments {
    pub const UNCHANGED: Self = Self {
        brightness: 0,
        contrast: 0,
    };

    pub fn new(brightness: i32, contrast: i32) -> Option<Self> {
        let within = |value: i32| {
            i8::try_from(value)
                .ok()
                .filter(|value| (MIN_ADJUSTMENT..=MAX_ADJUSTMENT).contains(value))
        };
        Some(Self {
            brightness: within(brightness)?,
            contrast: within(contrast)?,
        })
    }

    pub fn is_unchanged(self) -> bool {
        self == Self::UNCHANGED
    }

    pub(crate) fn level(self, value: u8) -> f64 {
        let contrast = f64::from(self.contrast) / f64::from(MAX_ADJUSTMENT);
        let gain = if contrast >= 0.0 {
            1.0 + 2.0 * contrast
        } else {
            1.0 + contrast
        };
        let offset = f64::from(self.brightness) / f64::from(MAX_ADJUSTMENT) * BRIGHTNESS_SPAN;
        (f64::from(value) - MIDDLE) * gain + MIDDLE + offset
    }

    fn table(self) -> [u8; 256] {
        let mut table = [0_u8; 256];
        for (value, slot) in (0_u8..=u8::MAX).zip(table.iter_mut()) {
            *slot = clamp_u8(self.level(value));
        }
        table
    }
}

pub fn adjust(page: &RgbImage, adjustments: Adjustments) -> RgbImage {
    if adjustments.is_unchanged() {
        return page.clone();
    }
    let table = adjustments.table();
    let mut out = page.clone();
    for pixel in out.pixels_mut() {
        *pixel = Rgb(pixel
            .0
            .map(|value| table.get(usize::from(value)).copied().unwrap_or(value)));
    }
    out
}
