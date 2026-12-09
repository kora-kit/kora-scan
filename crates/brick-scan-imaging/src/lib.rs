#![forbid(unsafe_code)]

mod card;
mod decode;
mod detect;
mod encode;
mod error;
mod frame;
mod geometry;
mod hull;
mod ink;
mod look;
mod page;
mod qr;
mod raster;
mod rectify;
mod rotate;
mod size;
mod stamp;
mod text;

pub use card::{card_sheet_size, compose_card_sheet};
pub use decode::{MAX_IMAGE_BYTES, MAX_IMAGE_PIXELS, decode};
pub use detect::detect_page;
pub use encode::{encode_jpeg, encode_png, fit_within};
pub use error::{CornerProblem, ImagingError};
pub use frame::{MAX_FRAME_SIDE, find_outline};
pub use geometry::{MIN_PAGE_AREA_FRACTION, Point, Quad};
pub use image::{RgbImage, RgbaImage};
pub use ink::{InkPoint, MAX_INK_POINTS, MAX_INK_SIDE, decode_ink, encode_ink, rasterize_ink};
pub use look::{Look, render_look};
pub use page::render_page;
pub use qr::{FoundCode, MAX_CODE_CHARS, MAX_CODES, find_codes};
pub use rectify::rectify;
pub use rotate::rotate_quarter_turns;
pub use size::{PageSize, fit_to_size};
pub use stamp::stamp;
pub use text::{MAX_TEXT_CHARS, STAMP_FONT, TEXT_INK_HEIGHT, render_text};
