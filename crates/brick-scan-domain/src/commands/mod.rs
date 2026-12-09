mod archive;
mod archive_import;
mod capture;
mod card;
mod card_contact;
mod card_layout;
mod carry;
mod combine;
mod compress;
mod context;
mod document;
mod document_info;
mod export;
mod files;
mod finder;
mod finish;
mod flatten;
mod folder;
mod import;
mod library;
mod long_image;
mod look_preview;
mod markup;
mod page;
mod pdf_import;
mod pin;
mod print;
mod redact;
mod refusal;
mod render_cache;
mod retouch;
mod rework;
mod rows;
mod search;
mod signature;
mod signature_photo;
mod text;
mod text_again;
mod text_export;
mod text_import;
mod titles;
mod trash;

use std::time::{SystemTime, UNIX_EPOCH};

use brick_engine::{CommandBus, CommandError};

pub use archive::{ARCHIVE_FORMAT, ARCHIVE_VERSION, ArchiveScope, ArchiveSummary, ExportArchive};
pub use archive_import::{ArchiveInfo, ImportArchive, ImportReport, InspectArchive, MAX_ARCHIVE_ENTRIES, RefusedItem};
pub use capture::{
    AddCapture, AddToDocument, DetectCaptureEdges, DiscardCaptures, FinaliseRemovedCaptures, FindOutline,
    PendingCapture, PendingCaptures, PreviewCapture, PreviewReading, ReadCaptureCodes, RemoveCapture, ReorderCaptures,
    RestoreCapture, SetCaptureCorners,
};
pub use card::{CardSide, CreateCardDocument, DetectBackEdges, RenderBackOriginal, SetBackCorners};
pub use card_contact::{ProposeContact, SuggestTitles, TitleSuggestions, WriteContact};
pub use card_layout::{CardLayout, SetCardLayout};
pub use combine::{MergeDocuments, SplitDocument, SplitPart};
pub use context::ScanContext;
pub use document::{
    CreateDocument, DeleteDocument, Document, DocumentDetail, DocumentKind, GetDocument, ListDocuments, MAX_PAGES,
    MAX_TITLE_CHARS, MoveDocument, NewPage, Page, RenameDocument,
};
pub use document_info::{DocumentInfo, GetDocumentInfo};
pub use export::{ExportImages, ExportPdf, ExportedFile};
pub use files::SweepFiles;
pub use finder::{
    CheckPhoto, ForgetPhotos, KnownPhotos, MAX_PHOTO_ID_CHARS, MAX_PHOTO_IDS, MIN_PHOTO_PAGE_FRACTION, MarkPhotos,
    PhotoCheck, PhotoMark,
};
pub use finish::{AdjustTarget, SetAdjustments, SetTrim};
pub use flatten::{Flatten, FlattenReport, FlattenTarget, PreviewFlatten};
pub use folder::{
    CreateFolder, DeleteFolder, Folder, FolderDocuments, FolderLevel, ListFolders, MAX_FOLDER_DEPTH,
    MAX_FOLDER_NAME_CHARS, MoveFolder, MovedFolder, RenameFolder,
};
pub use import::{ImportImage, ImportedImage};
pub use library::{DeleteDocuments, MAX_BATCH_DOCUMENTS, MoveDocuments, MovedDocument, RestoreDocuments};
pub use long_image::{
    ExportLongImage, LONG_IMAGE_MAX_HEIGHT, LONG_IMAGE_MAX_WIDTH, LONG_IMAGE_MIN_WIDTH, LongImageFile,
};
pub use look_preview::{LookPreview, MAX_LOOK_PREVIEW_SIDE, PreviewLook};
pub use markup::{
    AddMarking, DeleteMarking, HIGHLIGHT_COLOURS, ListMarkings, MAX_MARK_WIDTH, MAX_MARKINGS, MAX_NOTE_CHARS,
    MAX_STROKE_POINTS, Marking, MarkingKind, PEN_COLOURS, UpdateMarking, marking_colours,
};
pub use page::{
    DeletePage, DetectEdges, MAX_PREVIEW_SIDE, ReadCodes, RenderOriginal, RenderPage, ReorderPages, RotatePage,
    RotatePages, SetCorners, SetLook, SetPageSize, SplitFacingPages,
};
pub use pdf_import::{ImportPdf, MAX_PDF_BYTES, MAX_PDF_PAGES, PDF_PAGE_SIDE};
pub use pin::{PinDocuments, PinState, RestorePins};
pub use print::{PreparePrint, PrintFile, TakePrint};
pub use redact::{RedactDocument, RedactionBox};
pub use refusal::{Outcome, Refusal};
pub use retouch::{GetErase, MAX_ERASE_COVER, MAX_ERASE_STROKES, MAX_ERASE_WIDTH, PreviewErase, SetErase};
pub use search::{FindText, FoundLine, MarkedRange, SearchHit, SearchText};
pub use signature::{
    DeleteSignature, Drawing, DrawnInk, ListSignatures, MAX_PLACEMENTS, MIN_SIGNATURE_WIDTH, PlaceSignatures,
    Placement, RenderSignature, SaveSignature, Signature, StampText,
};
pub use signature_photo::{ImportSignature, LiftSignature, LiftedSignature, PhotoLift};
pub use text::{
    CancelText, PageText, PageTextState, PendingText, RecogniseText, RecognisedLine, ResumeText, RetryPageText,
    TextState, TextStatus,
};
pub use text_again::RerecogniseText;
pub use text_export::{ExportPlainText, ExportWord, TextFile};
pub use text_import::{ImportText, MAX_TEXT_FILE_BYTES};
pub use titles::SetPageWords;
pub use trash::{
    DeletedDocument, KEEP_DELETED_DAYS, ListDeleted, PurgeDeleted, PurgeExpired, RestoreDeleted, Restored,
};

pub fn register(bus: &mut CommandBus, context: &ScanContext) -> Result<(), CommandError> {
    let c = context.clone();
    bus.register(move |command: CreateFolder| folder::create_folder(&c.store, command))?;
    let c = context.clone();
    bus.register(move |command: ListFolders| folder::list_folders(&c.store, &command))?;
    let c = context.clone();
    bus.register(move |command: MoveFolder| folder::move_folder(&c.store, command))?;
    let c = context.clone();
    bus.register(move |command: RenameFolder| folder::rename_folder(&c.store, command))?;
    let c = context.clone();
    bus.register(move |command: DeleteFolder| folder::delete_folder(&c, command))?;
    let c = context.clone();
    bus.register(move |command: ImportImage| import::import_image(&c, command))?;
    let c = context.clone();
    bus.register(move |command: ImportPdf| pdf_import::import_pdf(&c, command))?;
    let c = context.clone();
    bus.register(move |command: ImportText| text_import::import_text(&c, command))?;
    let c = context.clone();
    bus.register(move |command: CreateDocument| document::create_document(&c, command))?;
    let c = context.clone();
    bus.register(move |command: ListDocuments| document::list_documents(&c, command))?;
    let c = context.clone();
    bus.register(move |command: GetDocument| document::get_document(&c, command))?;
    let c = context.clone();
    bus.register(move |command: RenameDocument| document::rename_document(&c, command))?;
    let c = context.clone();
    bus.register(move |command: MoveDocument| document::move_document(&c, command))?;
    let c = context.clone();
    bus.register(move |command: DeleteDocument| document::delete_document(&c, command))?;
    let c = context.clone();
    bus.register(move |command: SetCorners| page::set_corners(&c, command))?;
    let c = context.clone();
    bus.register(move |command: SetLook| page::set_look(&c, command))?;
    let c = context.clone();
    bus.register(move |command: SetAdjustments| finish::set_adjustments(&c, command))?;
    let c = context.clone();
    bus.register(move |command: SetTrim| finish::set_trim(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: ReadCodes| page::read_codes(&c, &command))?;
    bus.register(|command: FindOutline| capture::find_frame_outline(&command))?;
    let c = context.clone();
    bus.register(move |command: CreateCardDocument| card::create_card_document(&c, command))?;
    let c = context.clone();
    bus.register(move |command: SetBackCorners| card::set_back_corners(&c, command))?;
    let c = context.clone();
    bus.register(move |command: RenderBackOriginal| card::render_back_original(&c, command))?;
    let c = context.clone();
    bus.register(move |command: DetectBackEdges| card::detect_back_edges(&c, command))?;
    let c = context.clone();
    bus.register(move |command: SetCardLayout| card_layout::set_card_layout(&c, command))?;
    let c = context.clone();
    bus.register(move |command: SetPageSize| page::set_page_size(&c, command))?;
    let c = context.clone();
    bus.register(move |command: SplitFacingPages| page::split_facing_pages(&c, command))?;
    let c = context.clone();
    bus.register(move |command: RotatePage| page::rotate_page(&c, command))?;
    let c = context.clone();
    bus.register(move |command: ReorderPages| page::reorder_pages(&c, command))?;
    let c = context.clone();
    bus.register(move |command: RotatePages| page::rotate_pages(&c, command))?;
    let c = context.clone();
    bus.register(move |command: DeletePage| page::delete_page(&c, command))?;
    let c = context.clone();
    bus.register(move |command: RenderPage| page::render(&c, command))?;
    let c = context.clone();
    bus.register(move |command: RenderOriginal| page::render_original(&c, command))?;
    let c = context.clone();
    bus.register(move |command: PreviewLook| look_preview::preview_look(&c, command))?;
    let c = context.clone();
    bus.register(move |command: DetectEdges| page::detect_edges(&c, command))?;
    let c = context.clone();
    bus.register(move |command: MergeDocuments| combine::merge_documents(&c, command))?;
    let c = context.clone();
    bus.register(move |command: SplitDocument| combine::split_document(&c, command))?;
    let c = context.clone();
    bus.register(move |command: SaveSignature| signature::save_signature(&c, command))?;
    let c = context.clone();
    bus.register(move |_: ListSignatures| signature::list_signatures(&c))?;
    let c = context.clone();
    bus.register(move |command: DeleteSignature| signature::delete_signature(&c, command))?;
    let c = context.clone();
    bus.register(move |command: RenderSignature| signature::render_signature(&c, command))?;
    let c = context.clone();
    bus.register(move |command: PlaceSignatures| signature::place_signatures(&c, command))?;
    bus.register(|command: StampText| signature::preview_stamp(&command))?;
    bus.register(|command: LiftSignature| signature_photo::lift_signature(&command))?;
    let c = context.clone();
    bus.register(move |command: ImportSignature| signature_photo::import_signature(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: RedactDocument| redact::redact_document(&c, command))?;
    let c = context.clone();
    bus.register(move |command: RecogniseText| text::recognise_text(&c, command))?;
    let c = context.clone();
    bus.register(move |command: ResumeText| text::resume_text(&c, command))?;
    let c = context.clone();
    bus.register(move |command: CancelText| text::cancel_text(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: RetryPageText| text::retry_page_text(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: TextStatus| text::text_status(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: PageText| text::page_text(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: RerecogniseText| text_again::rerecognise_text(&c, command))?;
    let c = context.clone();
    bus.register(move |command: GetDocumentInfo| document_info::document_info(&c, &command))?;
    let c = context.clone();
    bus.register(move |_: PendingText| text::pending_text(&c))?;
    let c = context.clone();
    bus.register(move |command: SearchText| search::search_text(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: FindText| search::find_text(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: ExportPlainText| text_export::export_plain_text(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: ExportWord| text_export::export_word(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: ProposeContact| card_contact::propose_contact(&c, &command))?;
    bus.register(|command: WriteContact| Ok(card_contact::write_contact(&command)))?;
    let c = context.clone();
    bus.register(move |command: SuggestTitles| card_contact::suggest_titles(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: ExportLongImage| long_image::export_long_image(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: PreparePrint| print::prepare_print(&c, command))?;
    let c = context.clone();
    bus.register(move |command: TakePrint| print::take_print(&c, command))?;
    let c = context.clone();
    bus.register(move |command: ListDeleted| trash::list_deleted(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: RestoreDeleted| trash::restore_deleted(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: PurgeDeleted| trash::purge_deleted(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: PurgeExpired| trash::purge_expired(&c, &command))?;
    bus.register(move |command: Drawing| signature::preview_drawing(&command))?;
    bus.register(move |command: InspectArchive| Ok(archive_import::inspect_archive(&command)))?;
    let c = context.clone();
    bus.register(move |command: ImportArchive| archive_import::import_archive(&c, command))?;
    let c = context.clone();
    bus.register(move |command: ExportArchive| archive::export_archive(&c, command))?;
    let c = context.clone();
    bus.register(move |command: ExportPdf| export::export_pdf(&c, command))?;
    let c = context.clone();
    bus.register(move |command: ExportImages| export::export_images(&c, command))?;
    let c = context.clone();
    bus.register(move |command: AddCapture| capture::add_capture(&c, command))?;
    let c = context.clone();
    bus.register(move |_: PendingCaptures| capture::pending_captures(&c))?;
    let c = context.clone();
    bus.register(move |command: PreviewCapture| capture::preview_capture(&c, command))?;
    let c = context.clone();
    bus.register(move |command: DiscardCaptures| capture::discard_captures(&c, command))?;
    let c = context.clone();
    bus.register(move |command: ReorderCaptures| capture::reorder_captures(&c, command))?;
    let c = context.clone();
    bus.register(move |command: RemoveCapture| capture::remove_capture(&c, command))?;
    let c = context.clone();
    bus.register(move |command: RestoreCapture| capture::restore_capture(&c, command))?;
    let c = context.clone();
    bus.register(move |_: FinaliseRemovedCaptures| capture::finalise_removed(&c))?;
    let c = context.clone();
    bus.register(move |command: ReadCaptureCodes| capture::read_capture_codes(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: SetCaptureCorners| capture::set_capture_corners(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: DetectCaptureEdges| capture::detect_capture_edges(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: AddToDocument| capture::add_to_document(&c, command))?;
    let c = context.clone();
    bus.register(move |command: AddMarking| markup::add(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: UpdateMarking| markup::update(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: DeleteMarking| markup::delete(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: ListMarkings| markup::list(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: SetErase| retouch::set_erase(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: GetErase| retouch::get_erase(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: PreviewErase| retouch::preview_erase(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: Flatten| flatten::flatten(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: PreviewFlatten| flatten::preview_flatten(&c, &command))?;
    bus.register(|command: CheckPhoto| Ok(finder::check(&command)))?;
    let c = context.clone();
    bus.register(move |command: MarkPhotos| finder::mark(&c, &command))?;
    let c = context.clone();
    bus.register(move |command: KnownPhotos| finder::known(&c, &command))?;
    let c = context.clone();
    bus.register(move |_: ForgetPhotos| finder::forget(&c))?;
    let c = context.clone();
    bus.register(move |_: SweepFiles| files::sweep(&c))?;
    let c = context.clone();
    bus.register(move |command: MoveDocuments| library::move_documents(&c, command))?;
    let c = context.clone();
    bus.register(move |command: DeleteDocuments| library::delete_documents(&c, command))?;
    let c = context.clone();
    bus.register(move |command: RestoreDocuments| library::restore_documents(&c, command))?;
    let c = context.clone();
    bus.register(move |command: PinDocuments| pin::pin_documents(&c, command))?;
    let c = context.clone();
    bus.register(move |command: RestorePins| pin::restore_pins(&c, command))?;
    let c = context.clone();
    bus.register(move |command: SetPageWords| titles::set_page_words(&c, command))?;
    Ok(())
}

pub(crate) fn now() -> i64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map_or(0, |d| i64::try_from(d.as_secs()).unwrap_or(i64::MAX))
}
