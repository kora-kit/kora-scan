#![forbid(unsafe_code)]

mod assemble;
mod error;
mod outline;
mod render;
mod shrink;

pub use assemble::{PickedPage, assemble};
pub use error::PdfError;
pub use outline::{PageSize, PdfOutline, inspect};
pub use render::render_page;
pub use shrink::{Shrink, shrink_images};
