#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum Refusal {
    FolderNotFound,
    DocumentNotFound,
    PageNotFound,
    ImageNotFound,
    InvalidTitle,
    FileTooLarge,
    TooManyPixels,
    UnsupportedImage,
    DamagedImage,
    InvalidCorners,
    NoPages,
    TooManyPages,
    NotAPermutation,
    LastPage,
    Busy,
    UnknownPaper,
    ExportFailed,
    TicketUnknown,
    UnknownImageFormat,
    NeedsUnlock,
    TooFewDocuments,
    InvalidRange,
    EmptyDrawing,
    InvalidDrawing,
    SignatureNotFound,
    SignatureOutOfBounds,
    NoPlacements,
}

impl Refusal {
    pub fn code(self) -> &'static str {
        match self {
            Self::FolderNotFound => "scan.folder.not_found",
            Self::DocumentNotFound => "scan.document.not_found",
            Self::PageNotFound => "scan.page.not_found",
            Self::ImageNotFound => "scan.image.not_found",
            Self::InvalidTitle => "scan.document.invalid_title",
            Self::FileTooLarge => "scan.image.file_too_large",
            Self::TooManyPixels => "scan.image.too_many_pixels",
            Self::UnsupportedImage => "scan.image.unsupported",
            Self::DamagedImage => "scan.image.damaged",
            Self::InvalidCorners => "scan.page.invalid_corners",
            Self::NoPages => "scan.document.no_pages",
            Self::TooManyPages => "scan.document.too_many_pages",
            Self::NotAPermutation => "scan.page.order_not_permutation",
            Self::LastPage => "scan.page.last_page",
            Self::Busy => "scan.job.busy",
            Self::UnknownPaper => "scan.pdf.unknown_paper",
            Self::ExportFailed => "scan.export.write_failed",
            Self::TicketUnknown => "scan.job.unknown_ticket",
            Self::UnknownImageFormat => "scan.export.unknown_image_format",
            Self::NeedsUnlock => "scan.unlock.needed",
            Self::TooFewDocuments => "scan.pdf.too_few_documents",
            Self::InvalidRange => "scan.pdf.invalid_range",
            Self::EmptyDrawing => "scan.signature.empty",
            Self::InvalidDrawing => "scan.signature.invalid_drawing",
            Self::SignatureNotFound => "scan.signature.not_found",
            Self::SignatureOutOfBounds => "scan.signature.out_of_bounds",
            Self::NoPlacements => "scan.signature.no_placements",
        }
    }
}

pub type Outcome<T> = Result<T, Refusal>;
