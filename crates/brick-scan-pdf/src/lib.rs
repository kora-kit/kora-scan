#![forbid(unsafe_code)]

mod assemble;
mod error;
mod layer;
mod markfont;
mod marks;
mod outline;
mod protect;
mod render;
mod shrink;
mod text;
mod watermark;

pub use assemble::{PickedPage, assemble};
pub use error::PdfError;
pub use layer::{LayerLine, MAX_LAYER_LINES, text_layer};
pub use marks::{MarkNote, MarkStroke, PageMarks, mark_up};
pub use outline::{PageSize, PdfOutline, inspect};
pub use protect::{MAX_PASSWORD_BYTES, protect};
pub use render::render_page;
pub use shrink::{Shrink, shrink_images};
pub use text::page_texts;
pub use watermark::{MAX_WATERMARK_CHARS, watermark};
