use image::RgbImage;
use image::imageops::{FilterType, resize};

const PAPER: u8 = 255;
const CHANNELS: usize = 3;

pub struct PageStack {
    width: u32,
    gap: u32,
    max_height: u32,
    height: u32,
    pixels: Vec<u8>,
}

impl PageStack {
    pub fn new(width: u32, gap: u32, max_height: u32) -> Self {
        Self {
            width: width.max(1),
            gap,
            max_height,
            height: 0,
            pixels: Vec::new(),
        }
    }

    pub fn height(&self) -> u32 {
        self.height
    }

    pub fn push(&mut self, page: &RgbImage) -> bool {
        let (page_width, page_height) = (page.width().max(1), page.height().max(1));
        let scaled = u64::from(page_height) * u64::from(self.width) / u64::from(page_width);
        let gap = if self.height == 0 { 0 } else { self.gap };
        let total = u64::from(self.height) + u64::from(gap) + scaled.max(1);
        let Ok(total) = u32::try_from(total) else {
            return false;
        };
        let Ok(scaled) = u32::try_from(scaled.max(1)) else {
            return false;
        };
        if total > self.max_height {
            return false;
        }
        let row = self.width as usize * CHANNELS;
        self.pixels.resize(self.pixels.len() + gap as usize * row, PAPER);
        if (page.width(), page.height()) == (self.width, scaled) {
            self.pixels.extend_from_slice(page.as_raw());
        } else {
            self.pixels
                .extend_from_slice(resize(page, self.width, scaled, FilterType::Triangle).as_raw());
        }
        self.height = total;
        true
    }

    pub fn finish(self) -> Option<RgbImage> {
        RgbImage::from_raw(self.width, self.height, self.pixels)
    }
}
