#![forbid(unsafe_code)]

mod assemble;
mod error;
mod outline;
mod render;

pub use assemble::{PickedPage, assemble};
pub use error::PdfError;
pub use outline::{PageSize, PdfOutline, inspect};
pub use render::render_page;
