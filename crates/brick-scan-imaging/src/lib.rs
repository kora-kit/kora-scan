#![forbid(unsafe_code)]

mod decode;
mod detect;
mod encode;
mod error;
mod geometry;
mod hull;
mod look;
mod page;
mod raster;
mod rectify;
mod rotate;

pub use decode::{MAX_IMAGE_BYTES, MAX_IMAGE_PIXELS, decode};
pub use detect::detect_page;
pub use encode::{encode_jpeg, encode_png, fit_within};
pub use error::{CornerProblem, ImagingError};
pub use geometry::{MIN_PAGE_AREA_FRACTION, Point, Quad};
pub use image::RgbImage;
pub use look::{Look, render_look};
pub use page::render_page;
pub use rectify::rectify;
pub use rotate::rotate_quarter_turns;
