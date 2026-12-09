use image::imageops::{FilterType, overlay, resize};
use image::{Rgb, RgbImage};

use crate::size::PageSize;

const DOTS_PER_MM: f64 = 300.0 / 25.4;
const TOP_MARGIN_MM: f64 = 25.0;
const GAP_MM: f64 = 15.0;
const SHEET_WHITE: Rgb<u8> = Rgb([255, 255, 255]);

pub fn card_sheet_size(paper: PageSize) -> (u32, u32) {
    let (w, h) = paper.millimetres();
    (dots(w), dots(h))
}

pub fn compose_card_sheet(front: &RgbImage, back: Option<&RgbImage>, paper: PageSize) -> RgbImage {
    let (width, height) = card_sheet_size(paper);
    let mut sheet = RgbImage::from_pixel(width, height, SHEET_WHITE);
    let mut top = dots(TOP_MARGIN_MM);
    for side in std::iter::once(front).chain(back) {
        let card = true_size(side);
        let left = (width.saturating_sub(card.width())) / 2;
        overlay(&mut sheet, &card, i64::from(left), i64::from(top));
        top = top.saturating_add(card.height()).saturating_add(dots(GAP_MM));
    }
    sheet
}

fn true_size(side: &RgbImage) -> RgbImage {
    let (w_mm, h_mm) = PageSize::IdCard.oriented_like(side.width(), side.height());
    resize(side, dots(w_mm), dots(h_mm), FilterType::Triangle)
}

fn dots(millimetres: f64) -> u32 {
    let value = (millimetres * DOTS_PER_MM).round();
    if value.is_finite() && value >= 1.0 {
        value.min(f64::from(u32::MAX)) as u32
    } else {
        1
    }
}
