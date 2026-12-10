pub mod api;
mod commands;
#[allow(
    unsafe_code,
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::panic,
    clippy::unreachable,
    clippy::wildcard_imports,
    clippy::cognitive_complexity
)]
#[rustfmt::skip]
mod frb_generated;
pub mod contact;
pub mod docx;
pub mod pdf;
pub mod ranges;
mod schema;
pub mod text_blocks;
mod tickets;
pub mod titles;
pub mod words;

pub use commands::{
    ARCHIVE_FORMAT, ARCHIVE_VERSION, ArchiveInfo, ArchiveScope, ArchiveSummary, ExportArchive, ImportArchive,
    ImportReport, InspectArchive, MAX_ARCHIVE_ENTRIES, RefusedItem,
};
pub use commands::{AddCapture, DiscardCaptures, PendingCapture, PendingCaptures, PreviewCapture};
pub use commands::{
    AddMarking, DeleteMarking, HIGHLIGHT_COLOURS, ListMarkings, MAX_MARK_WIDTH, MAX_MARKINGS, MAX_NOTE_CHARS,
    MAX_STROKE_POINTS, Marking, MarkingKind, PEN_COLOURS, UpdateMarking, marking_colours,
};
pub use commands::{
    CheckPhoto, ForgetPhotos, KnownPhotos, MAX_PHOTO_ID_CHARS, MAX_PHOTO_IDS, MIN_PHOTO_PAGE_FRACTION, MarkPhotos,
    PhotoCheck, PhotoMark,
};
pub use commands::{
    CreateDocument, CreateFolder, DeleteDocument, DeleteFolder, Document, DocumentDetail, DocumentKind, Folder,
    FolderDocuments, FolderLevel, GetDocument, ImportImage, ImportedImage, ListDocuments, ListFolders,
    MAX_FOLDER_DEPTH, MAX_FOLDER_NAME_CHARS, MAX_PAGES, MAX_TITLE_CHARS, MoveDocument, MoveFolder, MovedFolder,
    NewPage, Outcome, Page, Refusal, RenameDocument, RenameFolder, ScanContext, SweepFiles, register,
};
pub use commands::{DeleteDocuments, MAX_BATCH_DOCUMENTS, MoveDocuments, MovedDocument, RestoreDocuments};
pub use commands::{
    DeletePage, MAX_PREVIEW_SIDE, RenderPage, ReorderPages, RotatePage, SetCorners, SetLook, SetPageSize,
};
pub use commands::{
    DeleteSignature, Drawing, DrawnInk, ListSignatures, MAX_PLACEMENTS, MIN_SIGNATURE_WIDTH, PlaceSignatures,
    Placement, RenderSignature, SaveSignature, Signature,
};
pub use commands::{
    DeletedDocument, KEEP_DELETED_DAYS, ListDeleted, PurgeDeleted, PurgeExpired, RestoreDeleted, Restored,
};
pub use commands::{ExportLongImage, LONG_IMAGE_MAX_HEIGHT, LONG_IMAGE_MAX_WIDTH, LONG_IMAGE_MIN_WIDTH, LongImageFile};
pub use commands::{Flatten, FlattenReport, FlattenTarget, PreviewFlatten};
pub use commands::{GetErase, MAX_ERASE_COVER, MAX_ERASE_STROKES, MAX_ERASE_WIDTH, PreviewErase, SetErase};
pub use commands::{ImportPdf, MAX_PDF_BYTES, MAX_PDF_PAGES, PDF_PAGE_SIDE};
pub use commands::{ImportSignature, LiftSignature, LiftedSignature, PhotoLift};
pub use commands::{ImportText, MAX_TEXT_FILE_BYTES};
pub use commands::{LookPreview, MAX_LOOK_PREVIEW_SIDE, PreviewLook};
pub use commands::{MergeDocuments, SplitDocument, SplitPart};
pub use commands::{PinDocuments, PinState, RestorePins, SetPageWords};
pub use schema::SCAN_SCHEMA;
