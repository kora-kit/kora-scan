mod bundled;
mod decode;
mod error;
mod regions;

pub use bundled::BundledRecogniser;
pub use error::OcrError;
pub use image::RgbImage;

#[derive(Debug, Clone, PartialEq)]
pub struct TextLine {
    pub text: String,
    pub confidence: f32,
    pub x: f32,
    pub y: f32,
    pub width: f32,
    pub height: f32,
}

pub trait Recogniser: Send + Sync {
    fn version(&self) -> &str;
    fn languages(&self) -> &[&'static str];
    fn recognise(&self, page: &RgbImage) -> Result<Vec<TextLine>, OcrError>;
}
