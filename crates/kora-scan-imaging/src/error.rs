use thiserror::Error;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Error)]
#[non_exhaustive]
pub enum ImagingError {
    #[error("the file is {bytes} bytes, over the limit of {limit} bytes")]
    FileTooLarge { bytes: u64, limit: u64 },
    #[error("the image is {pixels} pixels, over the limit of {limit} pixels")]
    TooManyPixels { pixels: u64, limit: u64 },
    #[error("only JPEG and PNG images are supported")]
    Unsupported,
    #[error("the image could not be read")]
    Damaged,
    #[error("the corners are invalid: {0}")]
    InvalidCorners(CornerProblem),
    #[error("the image could not be encoded")]
    Encoding,
    #[error("the text is empty or too long")]
    BadTextLength,
    #[error("the text has a character the bundled font cannot draw")]
    UnsupportedCharacter,
    #[error("the drawing has no strokes")]
    EmptyDrawing,
    #[error("the drawing has too many points or a value that is not finite")]
    InvalidDrawing,
    #[error("no pen strokes were found in the photo")]
    NoInk,
    #[error("the strength or the region for lifting ink is out of range")]
    InvalidLift,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Error)]
#[non_exhaustive]
pub enum CornerProblem {
    #[error("a corner is not a finite number")]
    NotFinite,
    #[error("a corner lies outside the image")]
    OutsideImage,
    #[error("the corners do not form a convex shape in clockwise order from top left")]
    NotConvex,
    #[error("the corners enclose less than 1% of the image")]
    TooSmall,
}
