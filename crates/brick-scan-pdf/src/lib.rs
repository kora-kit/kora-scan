#![forbid(unsafe_code)]

mod assemble;
mod error;
mod outline;
mod protect;
mod render;
mod shrink;

pub use assemble::{PickedPage, assemble};
pub use error::PdfError;
pub use outline::{PageSize, PdfOutline, inspect};
pub use protect::{MAX_PASSWORD_BYTES, protect};
pub use render::render_page;
pub use shrink::{Shrink, shrink_images};
