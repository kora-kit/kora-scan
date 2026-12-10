use thiserror::Error;

#[derive(Debug, Error, Clone, PartialEq, Eq)]
#[non_exhaustive]
pub enum OcrError {
    #[error("the recognition models could not be loaded")]
    Models,
    #[error("the page is too small or too large to read")]
    PageSize,
    #[error("the recogniser failed on this page")]
    Failed,
}
