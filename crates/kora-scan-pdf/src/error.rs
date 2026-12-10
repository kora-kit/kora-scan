#[derive(Debug, Clone, Copy, PartialEq, Eq, thiserror::Error)]
#[non_exhaustive]
pub enum PdfError {
    #[error("the file is not a PDF")]
    NotPdf,
    #[error("the PDF could not be read")]
    Damaged,
    #[error("the PDF is protected by a password or encrypted")]
    Protected,
    #[error("the PDF has {pages} pages, more than {limit}")]
    TooManyPages { pages: usize, limit: usize },
    #[error("the PDF has no pages")]
    NoPages,
    #[error("the text is empty, too long or has characters the font cannot show")]
    UnsupportedText,
    #[error("the password is empty or too long")]
    BadPassword,
    #[error("page {index} does not exist")]
    PageMissing { index: usize },
    #[error("a table has too many columns or a row that does not fit on one page")]
    TableTooLarge,
}
