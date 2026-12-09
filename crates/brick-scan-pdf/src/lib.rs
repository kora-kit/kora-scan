#![forbid(unsafe_code)]

mod error;
mod outline;
mod render;

pub use error::PdfError;
pub use outline::{PageSize, PdfOutline, inspect};
pub use render::render_page;
