use image::RgbImage;
use image::imageops::{FilterType, resize};

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum PageSize {
    A4,
    Letter,
    IdCard,
    Passport,
}

impl PageSize {
    pub fn millimetres(self) -> (f64, f64) {
        match self {
            Self::A4 => (210.0, 297.0),
            Self::Letter => (215.9, 279.4),
            Self::IdCard => (85.6, 53.98),
            Self::Passport => (125.0, 88.0),
        }
    }

    pub fn oriented_like(self, width: u32, height: u32) -> (f64, f64) {
        let (a, b) = self.millimetres();
        if (width >= height) == (a >= b) { (a, b) } else { (b, a) }
    }
}

pub fn fit_to_size(page: &RgbImage, size: PageSize) -> RgbImage {
    let (width, height) = (page.width().max(1), page.height().max(1));
    let (w_mm, h_mm) = size.oriented_like(width, height);
    let (new_width, new_height) = if width >= height {
        (width, pixels(f64::from(width) * h_mm / w_mm))
    } else {
        (pixels(f64::from(height) * w_mm / h_mm), height)
    };
    if (new_width, new_height) == (page.width(), page.height()) {
        return page.clone();
    }
    resize(page, new_width, new_height, FilterType::Triangle)
}

fn pixels(value: f64) -> u32 {
    if value.is_finite() && value >= 1.0 {
        value.round().min(f64::from(u32::MAX)) as u32
    } else {
        1
    }
}
