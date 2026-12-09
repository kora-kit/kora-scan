use std::path::Path;

use brick_engine::files::FileStore;

use brick_engine::{Command, Engine, EngineError, JobContext, StorageKey};
use flutter_rust_bridge::frb;

use crate::api::document_info::ScanDocumentInfo;
use crate::api::finish::{ScanLookPreview, ScanTrim, adjustments_from, trim_problem_code};
use crate::api::signing::{ScanDrawing, ScanInkRegion, ScanLiftedInk, ink_from_code, photo_lift, strokes_from};
use crate::api::types::ScanFoundLine;
use crate::api::types::ScanMovedDocument;
use crate::api::types::ScanMovedFolder;
use crate::api::types::ScanPinState;
use crate::api::types::ScanPreviewReading;
use crate::api::types::{
    ScanArchiveInfo, ScanArchiveSummary, ScanDeletedDocument, ScanDrawnInk, ScanImportReport, ScanPdfOptions,
    ScanPrintFile, ScanRedactionBox, ScanRestored,
};
use crate::api::types::{
    ScanCardSide, ScanCode, ScanCorners, ScanDocument, ScanDocumentDetail, ScanExportedFile, ScanFailure, ScanFolder,
    ScanImportedImage, ScanInkPoint, ScanJobProgress, ScanNewPage, ScanPage, ScanPageRange, ScanPendingCapture,
    ScanPlacement, ScanSignature, ScanSplitPart, look_from_code, size_from_code,
};
use crate::api::types::{ScanContact, ScanTextFile, ScanTitleSuggestions};
use crate::api::types::{ScanEraseStroke, ScanPageTextState, ScanSearchHit, ScanTextLine};
use crate::api::types::{ScanFlattenReport, ScanPhotoCheck};
use crate::api::types::{ScanLongImage, ScanLongImageOptions};
use crate::api::types::{ScanMarkColour, ScanMarking, marking_kind_from_code, points_from_flat};
use crate::commands::FindText;
use crate::commands::ImportText;
use crate::commands::{
    AddCapture, CreateDocument, CreateFolder, DeleteDocument, DeleteFolder, DeletePage, DetectEdges, DiscardCaptures,
    ExportImages, ExportPdf, FolderDocuments, GetDocument, ImportImage, ListDocuments, ListFolders, MergeDocuments,
    MoveDocument, NewPage, Outcome, PendingCaptures, PreviewCapture, ReadCodes, Refusal, RenameDocument, RenameFolder,
    RenderOriginal, RenderPage, ReorderPages, RotatePage, RotatePages, ScanContext, SetBackCorners, SetCorners,
    SetLook, SetPageSize, SplitDocument, SplitFacingPages, SweepFiles, register,
};
use crate::commands::{AddMarking, DeleteMarking, ListMarkings, MarkingKind, UpdateMarking, marking_colours};
use crate::commands::{
    AddToDocument, DetectCaptureEdges, FinaliseRemovedCaptures, ReadCaptureCodes, RemoveCapture, ReorderCaptures,
    RestoreCapture, SetCaptureCorners,
};
use crate::commands::{AdjustTarget, PreviewLook, SetAdjustments, SetTrim};
use crate::commands::{ArchiveScope, ExportArchive, ImportArchive, ImportPdf, InspectArchive};
use crate::commands::{CancelText, PageText, PendingText, RecogniseText, ResumeText, RetryPageText, TextStatus};
use crate::commands::{CardLayout, SetCardLayout};
use crate::commands::{CardSide, CreateCardDocument, DetectBackEdges, FindOutline, RenderBackOriginal};
use crate::commands::{CheckPhoto, ForgetPhotos, KnownPhotos, MarkPhotos, PhotoMark};
use crate::commands::{DeleteSignature, Drawing, ListSignatures, PlaceSignatures, RenderSignature, SaveSignature};
use crate::commands::{ExportLongImage, PreparePrint, RedactDocument, StampText, TakePrint};
use crate::commands::{ExportPlainText, ExportWord, SearchText};
use crate::commands::{Flatten, FlattenTarget, GetErase, PreviewErase, PreviewFlatten, SetErase};
use crate::commands::{FolderLevel, MoveFolder};
use crate::commands::{GetDocumentInfo, RerecogniseText};
use crate::commands::{ImportSignature, LiftSignature};
use crate::commands::{ListDeleted, PurgeDeleted, PurgeExpired, RestoreDeleted, now};
use crate::commands::{ProposeContact, SuggestTitles, WriteContact};
use crate::ranges::parse_ranges;
use crate::schema::SCAN_SCHEMA;
use crate::tickets::Tickets;
use crate::{DeleteDocuments, MoveDocuments, RestoreDocuments};
use crate::{PinDocuments, PinState, RestorePins, SetPageWords};

const FILES_FOLDER: &str = "scan-files";
const CACHE_FOLDER: &str = "scan-cache";

#[frb(opaque)]
pub struct ScanEngine {
    engine: Engine,
    tickets: Tickets,
}

impl ScanEngine {
    pub fn open(database_path: String, key: Vec<u8>) -> Result<ScanEngine, ScanFailure> {
        let key = StorageKey::from_bytes(&key).map_err(EngineError::from)?;
        let database = Path::new(&database_path);
        let files_root = database.parent().unwrap_or(Path::new(".")).join(FILES_FOLDER);
        let files = FileStore::open(files_root).map_err(EngineError::from)?;
        let cache_root = database.parent().unwrap_or(Path::new(".")).join(CACHE_FOLDER);
        let cache = FileStore::open(cache_root).map_err(EngineError::from)?;
        let engine = Engine::builder()
            .schema(SCAN_SCHEMA)
            .commands(move |bus, store| register(bus, &ScanContext::new(store.clone(), files, cache)))
            .open(database, &key)?;
        engine.dispatch(FinaliseRemovedCaptures)?;
        engine.dispatch(SweepFiles)?;
        engine.dispatch(PurgeExpired { now: now() })?;
        Ok(Self {
            engine,
            tickets: Tickets::default(),
        })
    }

    fn outcome<C: Command<Output = Outcome<T>>, T>(&self, command: C) -> Result<T, ScanFailure> {
        Ok(self.engine.dispatch(command)??)
    }

    pub fn create_folder(&self, name: String) -> Result<ScanFolder, ScanFailure> {
        self.create_folder_in(name, None)
    }

    pub fn create_folder_in(&self, name: String, parent_id: Option<String>) -> Result<ScanFolder, ScanFailure> {
        Ok(self.outcome(CreateFolder { name, parent_id })?.into())
    }

    pub fn list_folders(&self) -> Result<Vec<ScanFolder>, ScanFailure> {
        self.folders_at(FolderLevel::Every)
    }

    pub fn list_subfolders(&self, parent_id: Option<String>) -> Result<Vec<ScanFolder>, ScanFailure> {
        self.folders_at(parent_id.map_or(FolderLevel::Top, FolderLevel::Inside))
    }

    fn folders_at(&self, level: FolderLevel) -> Result<Vec<ScanFolder>, ScanFailure> {
        Ok(self
            .outcome(ListFolders { level })?
            .into_iter()
            .map(ScanFolder::from)
            .collect())
    }

    pub fn move_folder(&self, id: String, parent_id: Option<String>) -> Result<ScanMovedFolder, ScanFailure> {
        Ok(self.outcome(MoveFolder { id, parent_id })?.into())
    }

    pub fn rename_folder(&self, id: String, name: String) -> Result<ScanFolder, ScanFailure> {
        Ok(self.outcome(RenameFolder { id, name })?.into())
    }

    pub fn delete_folder(&self, id: String, delete_documents: bool) -> Result<(), ScanFailure> {
        let documents = if delete_documents {
            FolderDocuments::Delete
        } else {
            FolderDocuments::MoveOut
        };
        self.outcome(DeleteFolder { id, documents })
    }

    pub fn import_image(&self, path: String) -> Result<ScanImportedImage, ScanFailure> {
        Ok(self.outcome(ImportImage { path })?.into())
    }

    pub fn import_pdf(
        &self,
        path: String,
        folder_id: Option<String>,
        title: String,
    ) -> Result<ScanDocument, ScanFailure> {
        Ok(self.outcome(ImportPdf { path, folder_id, title })?.into())
    }

    pub fn import_text(
        &self,
        path: String,
        folder_id: Option<String>,
        title: String,
        paper: String,
        markdown: bool,
    ) -> Result<ScanDocument, ScanFailure> {
        Ok(self
            .outcome(ImportText {
                path,
                folder_id,
                title,
                paper,
                markdown,
            })?
            .into())
    }

    pub fn create_document(
        &self,
        folder_id: Option<String>,
        title: String,
        pages: Vec<ScanNewPage>,
    ) -> Result<ScanDocument, ScanFailure> {
        self.new_document(folder_id, title, false, pages)
    }

    pub fn create_document_with_default_title(
        &self,
        folder_id: Option<String>,
        title: String,
        pages: Vec<ScanNewPage>,
    ) -> Result<ScanDocument, ScanFailure> {
        self.new_document(folder_id, title, true, pages)
    }

    fn new_document(
        &self,
        folder_id: Option<String>,
        title: String,
        title_is_default: bool,
        pages: Vec<ScanNewPage>,
    ) -> Result<ScanDocument, ScanFailure> {
        let pages = pages
            .into_iter()
            .map(NewPage::try_from)
            .collect::<Result<Vec<_>, _>>()?;
        Ok(self
            .outcome(CreateDocument {
                folder_id,
                title,
                title_is_default,
                pages,
            })?
            .into())
    }

    pub fn list_documents(&self, folder_id: Option<String>) -> Result<Vec<ScanDocument>, ScanFailure> {
        Ok(self
            .outcome(ListDocuments { folder_id })?
            .into_iter()
            .map(ScanDocument::from)
            .collect())
    }

    pub fn get_document(&self, id: String) -> Result<ScanDocumentDetail, ScanFailure> {
        Ok(self.outcome(GetDocument { id })?.into())
    }

    pub fn rename_document(&self, id: String, title: String) -> Result<ScanDocument, ScanFailure> {
        Ok(self.outcome(RenameDocument { id, title })?.into())
    }

    pub fn move_document(&self, id: String, folder_id: Option<String>) -> Result<ScanDocument, ScanFailure> {
        Ok(self.outcome(MoveDocument { id, folder_id })?.into())
    }

    pub fn delete_document(&self, id: String) -> Result<(), ScanFailure> {
        self.outcome(DeleteDocument { id })
    }

    pub fn set_corners(&self, page_id: String, corners: Option<ScanCorners>) -> Result<ScanPage, ScanFailure> {
        let corners = corners.map(brick_scan_imaging::Quad::from);
        Ok(self.outcome(SetCorners { page_id, corners })?.into())
    }

    pub fn create_card_document(
        &self,
        folder_id: Option<String>,
        title: String,
        paper: String,
        front: ScanCardSide,
        back: Option<ScanCardSide>,
    ) -> Result<ScanDocument, ScanFailure> {
        let paper = size_from_code(&paper)?;
        Ok(self
            .outcome(CreateCardDocument {
                folder_id,
                title,
                title_is_default: false,
                paper,
                front: front.into(),
                back: back.map(CardSide::from),
            })?
            .into())
    }

    pub fn create_card_document_with_default_title(
        &self,
        folder_id: Option<String>,
        title: String,
        paper: String,
        front: ScanCardSide,
        back: Option<ScanCardSide>,
    ) -> Result<ScanDocument, ScanFailure> {
        let paper = size_from_code(&paper)?;
        Ok(self
            .outcome(CreateCardDocument {
                folder_id,
                title,
                title_is_default: true,
                paper,
                front: front.into(),
                back: back.map(CardSide::from),
            })?
            .into())
    }

    pub fn set_card_layout(
        &self,
        document_id: String,
        side_per_page: bool,
        paper: String,
    ) -> Result<Vec<ScanPage>, ScanFailure> {
        let paper = size_from_code(&paper)?;
        let layout = if side_per_page {
            CardLayout::SidePerPage
        } else {
            CardLayout::OneSheet
        };
        let pages = self.outcome(SetCardLayout {
            document_id,
            layout,
            paper,
        })?;
        Ok(pages.into_iter().map(ScanPage::from).collect())
    }

    pub fn set_back_corners(&self, page_id: String, corners: Option<ScanCorners>) -> Result<ScanPage, ScanFailure> {
        let corners = corners.map(brick_scan_imaging::Quad::from);
        Ok(self.outcome(SetBackCorners { page_id, corners })?.into())
    }

    pub fn render_back_original(&self, page_id: String, max_side: u32) -> Result<Vec<u8>, ScanFailure> {
        self.outcome(RenderBackOriginal { page_id, max_side })
    }

    pub fn detect_back_edges(&self, page_id: String) -> Result<Option<ScanCorners>, ScanFailure> {
        Ok(self.outcome(DetectBackEdges { page_id })?.map(ScanCorners::from))
    }

    pub fn set_look(&self, page_id: String, look: String) -> Result<ScanPage, ScanFailure> {
        let look = look_from_code(&look)?;
        Ok(self.outcome(SetLook { page_id, look })?.into())
    }

    pub fn set_page_size(&self, page_id: String, size: Option<String>) -> Result<ScanPage, ScanFailure> {
        let size = size.as_deref().map(size_from_code).transpose()?;
        Ok(self.outcome(SetPageSize { page_id, size })?.into())
    }

    pub fn split_facing_pages(
        &self,
        page_id: String,
        split_at: f64,
        right_first: bool,
    ) -> Result<Vec<ScanPage>, ScanFailure> {
        let pages = self.outcome(SplitFacingPages {
            page_id,
            split_at,
            right_first,
        })?;
        Ok(pages.into_iter().map(ScanPage::from).collect())
    }

    pub fn read_codes(&self, page_id: String) -> Result<Vec<ScanCode>, ScanFailure> {
        Ok(self
            .outcome(ReadCodes { page_id })?
            .into_iter()
            .map(ScanCode::from)
            .collect())
    }

    pub fn rotate_page(&self, page_id: String, quarter_turns: u8) -> Result<ScanPage, ScanFailure> {
        Ok(self.outcome(RotatePage { page_id, quarter_turns })?.into())
    }

    pub fn rotate_pages(
        &self,
        document_id: String,
        page_ids: Vec<String>,
        quarter_turns: u8,
    ) -> Result<Vec<ScanPage>, ScanFailure> {
        let pages = self.outcome(RotatePages {
            document_id,
            page_ids,
            quarter_turns,
        })?;
        Ok(pages.into_iter().map(ScanPage::from).collect())
    }

    pub fn reorder_pages(&self, document_id: String, page_ids: Vec<String>) -> Result<Vec<ScanPage>, ScanFailure> {
        let pages = self.outcome(ReorderPages { document_id, page_ids })?;
        Ok(pages.into_iter().map(ScanPage::from).collect())
    }

    pub fn delete_page(&self, document_id: String, page_id: String) -> Result<Vec<ScanPage>, ScanFailure> {
        let pages = self.outcome(DeletePage { document_id, page_id })?;
        Ok(pages.into_iter().map(ScanPage::from).collect())
    }

    pub fn render_page(&self, page_id: String, max_side: u32) -> Result<Vec<u8>, ScanFailure> {
        self.outcome(RenderPage {
            page_id,
            max_side,
            markings: true,
            trimmed: true,
        })
    }

    pub fn render_page_unmarked(&self, page_id: String, max_side: u32) -> Result<Vec<u8>, ScanFailure> {
        self.outcome(RenderPage {
            page_id,
            max_side,
            markings: false,
            trimmed: true,
        })
    }

    pub fn render_page_untrimmed(&self, page_id: String, max_side: u32) -> Result<Vec<u8>, ScanFailure> {
        self.outcome(RenderPage {
            page_id,
            max_side,
            markings: false,
            trimmed: false,
        })
    }

    pub fn preview_page_look(
        &self,
        page_id: String,
        look: String,
        brightness: i32,
        contrast: i32,
        max_side: u32,
    ) -> Result<ScanLookPreview, ScanFailure> {
        let preview = self.outcome(PreviewLook {
            page_id,
            look: look_from_code(&look)?,
            adjustments: Some(adjustments_from(brightness, contrast)?),
            max_side,
        })?;
        Ok(preview.into())
    }

    pub fn preview_page_look_base(
        &self,
        page_id: String,
        look: String,
        max_side: u32,
    ) -> Result<ScanLookPreview, ScanFailure> {
        let preview = self.outcome(PreviewLook {
            page_id,
            look: look_from_code(&look)?,
            adjustments: None,
            max_side,
        })?;
        Ok(preview.into())
    }

    pub fn set_page_adjustments(
        &self,
        page_id: String,
        brightness: i32,
        contrast: i32,
    ) -> Result<ScanPage, ScanFailure> {
        let adjustments = adjustments_from(brightness, contrast)?;
        let pages = self.outcome(SetAdjustments {
            target: AdjustTarget::Page(page_id),
            adjustments,
        })?;
        pages
            .into_iter()
            .next()
            .map(ScanPage::from)
            .ok_or_else(|| Refusal::PageNotFound.into())
    }

    pub fn set_document_adjustments(
        &self,
        document_id: String,
        brightness: i32,
        contrast: i32,
    ) -> Result<Vec<ScanPage>, ScanFailure> {
        let adjustments = adjustments_from(brightness, contrast)?;
        let pages = self.outcome(SetAdjustments {
            target: AdjustTarget::Document(document_id),
            adjustments,
        })?;
        Ok(pages.into_iter().map(ScanPage::from).collect())
    }

    pub fn set_trim(&self, page_id: String, trim: Option<ScanTrim>) -> Result<ScanPage, ScanFailure> {
        let trim = trim.map(brick_scan_imaging::Trim::from);
        Ok(self.outcome(SetTrim { page_id, trim })?.into())
    }

    pub fn render_original(&self, page_id: String, max_side: u32) -> Result<Vec<u8>, ScanFailure> {
        self.outcome(RenderOriginal { page_id, max_side })
    }

    pub fn detect_edges(&self, page_id: String) -> Result<Option<ScanCorners>, ScanFailure> {
        Ok(self.outcome(DetectEdges { page_id })?.map(ScanCorners::from))
    }

    pub fn find_outline(
        &self,
        luma: Vec<u8>,
        width: u32,
        height: u32,
        row_stride: u32,
    ) -> Result<ScanPreviewReading, ScanFailure> {
        Ok(self
            .engine
            .dispatch(FindOutline {
                luma,
                width,
                height,
                row_stride,
            })?
            .into())
    }

    pub fn add_capture(
        &self,
        path: String,
        folder_id: Option<String>,
        replacing: Option<String>,
    ) -> Result<ScanPendingCapture, ScanFailure> {
        Ok(self
            .outcome(AddCapture {
                path,
                folder_id,
                replacing,
            })?
            .into())
    }

    pub fn pending_captures(&self) -> Result<Vec<ScanPendingCapture>, ScanFailure> {
        Ok(self
            .engine
            .dispatch(PendingCaptures)?
            .into_iter()
            .map(ScanPendingCapture::from)
            .collect())
    }

    pub fn preview_capture(&self, file_id: String, max_side: u32) -> Result<Vec<u8>, ScanFailure> {
        self.outcome(PreviewCapture { file_id, max_side })
    }

    pub fn discard_captures(&self, file_ids: Vec<String>) -> Result<(), ScanFailure> {
        self.outcome(DiscardCaptures { file_ids })
    }

    pub fn remove_capture(&self, file_id: String) -> Result<(), ScanFailure> {
        self.outcome(RemoveCapture { file_id })
    }

    pub fn restore_capture(&self, file_id: String) -> Result<(), ScanFailure> {
        self.outcome(RestoreCapture { file_id })
    }

    pub fn read_capture_codes(&self, file_id: String) -> Result<Vec<ScanCode>, ScanFailure> {
        Ok(self
            .outcome(ReadCaptureCodes { file_id })?
            .into_iter()
            .map(ScanCode::from)
            .collect())
    }

    pub fn set_capture_corners(
        &self,
        file_id: String,
        corners: Option<ScanCorners>,
    ) -> Result<ScanPendingCapture, ScanFailure> {
        let corners = corners.map(brick_scan_imaging::Quad::from);
        Ok(self.outcome(SetCaptureCorners { file_id, corners })?.into())
    }

    pub fn detect_capture_edges(&self, file_id: String) -> Result<Option<ScanCorners>, ScanFailure> {
        Ok(self.outcome(DetectCaptureEdges { file_id })?.map(ScanCorners::from))
    }

    pub fn finalise_removed_captures(&self) -> Result<(), ScanFailure> {
        Ok(self.engine.dispatch(FinaliseRemovedCaptures)?)
    }

    pub fn add_captures_to_document(
        &self,
        document_id: String,
        pages: Vec<ScanNewPage>,
    ) -> Result<ScanDocument, ScanFailure> {
        let pages = pages
            .into_iter()
            .map(NewPage::try_from)
            .collect::<Result<Vec<_>, _>>()?;
        Ok(self.outcome(AddToDocument { document_id, pages })?.into())
    }

    pub fn reorder_captures(&self, file_ids: Vec<String>) -> Result<Vec<ScanPendingCapture>, ScanFailure> {
        Ok(self
            .outcome(ReorderCaptures { file_ids })?
            .into_iter()
            .map(ScanPendingCapture::from)
            .collect())
    }

    #[frb(sync)]
    pub fn new_ticket(&self) -> u64 {
        self.tickets.issue()
    }

    #[frb(sync)]
    pub fn ticket_progress(&self, ticket: u64) -> Option<ScanJobProgress> {
        self.tickets.progress(ticket).map(|p| ScanJobProgress {
            done: p.done,
            total: p.total,
        })
    }

    #[frb(sync)]
    pub fn cancel_ticket(&self, ticket: u64) -> bool {
        self.tickets.cancel(ticket)
    }

    pub fn export_pdf(
        &self,
        ticket: u64,
        document_id: String,
        destination: String,
        options: ScanPdfOptions,
    ) -> Result<ScanExportedFile, ScanFailure> {
        let guard = self.engine.begin_job(self.tickets.sink(ticket));
        let result = if self.tickets.attach(ticket, &guard) {
            self.outcome(ExportPdf {
                document_id,
                paper: options.paper,
                destination,
                target_bytes: options.target_bytes,
                password: options.password,
                watermark: options.watermark,
                text_layer: options.text_layer,
                markings: options.markings,
                job: guard.context(),
            })
            .map(ScanExportedFile::from)
        } else {
            Err(Refusal::TicketUnknown.into())
        };
        self.tickets.close(ticket);
        result
    }

    pub fn export_images(
        &self,
        ticket: u64,
        document_id: String,
        page_ids: Option<Vec<String>>,
        format: String,
        folder: String,
        base_name: String,
    ) -> Result<Vec<String>, ScanFailure> {
        let guard = self.engine.begin_job(self.tickets.sink(ticket));
        let result = if self.tickets.attach(ticket, &guard) {
            self.outcome(ExportImages {
                document_id,
                page_ids,
                format,
                folder,
                base_name,
                job: guard.context(),
            })
        } else {
            Err(Refusal::TicketUnknown.into())
        };
        self.tickets.close(ticket);
        result
    }

    #[frb(sync)]
    pub fn parse_page_ranges(&self, text: String, page_count: u32) -> Result<Vec<ScanPageRange>, ScanFailure> {
        parse_ranges(&text, page_count)
            .map(|ranges| ranges.into_iter().map(ScanPageRange::from).collect())
            .map_err(|_| Refusal::InvalidRange.into())
    }

    pub fn merge_documents(
        &self,
        ticket: u64,
        document_ids: Vec<String>,
        folder_id: Option<String>,
        title: String,
    ) -> Result<ScanDocument, ScanFailure> {
        self.with_ticket(ticket, |job| {
            self.outcome(MergeDocuments {
                document_ids,
                folder_id,
                title,
                job,
            })
            .map(ScanDocument::from)
        })
    }

    pub fn split_document(
        &self,
        ticket: u64,
        document_id: String,
        parts: Vec<ScanSplitPart>,
    ) -> Result<Vec<ScanDocument>, ScanFailure> {
        self.with_ticket(ticket, |job| {
            self.outcome(SplitDocument {
                document_id,
                parts: parts.into_iter().map(Into::into).collect(),
                job,
            })
            .map(|documents| documents.into_iter().map(ScanDocument::from).collect())
        })
    }

    pub fn save_signature(
        &self,
        strokes: Vec<Vec<ScanInkPoint>>,
        stroke_width: f32,
    ) -> Result<ScanSignature, ScanFailure> {
        self.save_signature_in(strokes, stroke_width, "black".to_owned())
    }

    pub fn save_signature_in(
        &self,
        strokes: Vec<Vec<ScanInkPoint>>,
        stroke_width: f32,
        ink: String,
    ) -> Result<ScanSignature, ScanFailure> {
        let command = SaveSignature {
            strokes: strokes_from(strokes),
            stroke_width,
            ink: ink_from_code(&ink)?,
        };
        Ok(self.outcome(command)?.into())
    }

    pub fn preview_drawing(
        &self,
        strokes: Vec<Vec<ScanInkPoint>>,
        stroke_width: f32,
    ) -> Result<ScanDrawnInk, ScanFailure> {
        self.preview_drawing_in(strokes, stroke_width, "black".to_owned())
    }

    pub fn preview_drawing_in(
        &self,
        strokes: Vec<Vec<ScanInkPoint>>,
        stroke_width: f32,
        ink: String,
    ) -> Result<ScanDrawnInk, ScanFailure> {
        let command = Drawing {
            strokes: strokes_from(strokes),
            stroke_width,
            ink: ink_from_code(&ink)?,
        };
        self.outcome(command).map(ScanDrawnInk::from)
    }

    pub fn lift_signature(
        &self,
        path: String,
        strength: f32,
        ink: String,
        region: Option<ScanInkRegion>,
    ) -> Result<ScanLiftedInk, ScanFailure> {
        let lift = photo_lift(path, strength, &ink, region)?;
        self.outcome(LiftSignature { lift }).map(ScanLiftedInk::from)
    }

    pub fn import_signature(
        &self,
        path: String,
        strength: f32,
        ink: String,
        region: Option<ScanInkRegion>,
    ) -> Result<ScanSignature, ScanFailure> {
        let lift = photo_lift(path, strength, &ink, region)?;
        Ok(self.outcome(ImportSignature { lift })?.into())
    }

    pub fn preview_stamp(&self, text: String) -> Result<ScanDrawnInk, ScanFailure> {
        self.outcome(StampText { text }).map(ScanDrawnInk::from)
    }

    pub fn list_signatures(&self) -> Result<Vec<ScanSignature>, ScanFailure> {
        Ok(self
            .outcome(ListSignatures)?
            .into_iter()
            .map(ScanSignature::from)
            .collect())
    }

    pub fn delete_signature(&self, id: String) -> Result<(), ScanFailure> {
        self.outcome(DeleteSignature { id })
    }

    pub fn render_signature(&self, id: String) -> Result<Vec<u8>, ScanFailure> {
        self.outcome(RenderSignature { id })
    }

    pub fn place_signatures(
        &self,
        ticket: u64,
        document_id: String,
        placements: Vec<ScanPlacement>,
        drawing: Option<Vec<Vec<ScanInkPoint>>>,
        stroke_width: f32,
        title: String,
    ) -> Result<ScanDocument, ScanFailure> {
        let drawing = drawing.map(|strokes| ScanDrawing {
            strokes,
            stroke_width,
            ink: "black".to_owned(),
        });
        self.place_signatures_in(ticket, document_id, placements, drawing, title)
    }

    pub fn place_signatures_in(
        &self,
        ticket: u64,
        document_id: String,
        placements: Vec<ScanPlacement>,
        drawing: Option<ScanDrawing>,
        title: String,
    ) -> Result<ScanDocument, ScanFailure> {
        let drawing = match drawing {
            Some(drawing) => Some(Drawing {
                strokes: strokes_from(drawing.strokes),
                stroke_width: drawing.stroke_width,
                ink: ink_from_code(&drawing.ink)?,
            }),
            None => None,
        };
        self.with_ticket(ticket, |job| {
            self.outcome(PlaceSignatures {
                document_id,
                placements: placements.into_iter().map(Into::into).collect(),
                drawing,
                title,
                job,
            })
            .map(ScanDocument::from)
        })
    }

    pub fn redact_document(
        &self,
        ticket: u64,
        document_id: String,
        boxes: Vec<ScanRedactionBox>,
        title: String,
    ) -> Result<ScanDocument, ScanFailure> {
        self.with_ticket(ticket, |job| {
            self.outcome(RedactDocument {
                document_id,
                boxes: boxes.into_iter().map(Into::into).collect(),
                title,
                job,
            })
            .map(ScanDocument::from)
        })
    }

    pub fn export_long_image(
        &self,
        ticket: u64,
        document_id: String,
        options: ScanLongImageOptions,
        folder: String,
        base_name: String,
    ) -> Result<ScanLongImage, ScanFailure> {
        self.with_ticket(ticket, |job| {
            self.outcome(ExportLongImage {
                document_id,
                page_ids: options.page_ids,
                gap: options.gap,
                width: options.width,
                folder,
                base_name,
                job,
            })
            .map(ScanLongImage::from)
        })
    }

    pub fn prepare_print(&self, ticket: u64, document_id: String, paper: String) -> Result<ScanPrintFile, ScanFailure> {
        self.with_ticket(ticket, |job| {
            self.outcome(PreparePrint {
                document_id,
                paper,
                job,
            })
            .map(ScanPrintFile::from)
        })
    }

    pub fn recognise_text(
        &self,
        ticket: u64,
        document_id: String,
        languages: Vec<String>,
    ) -> Result<Vec<ScanPageTextState>, ScanFailure> {
        self.with_ticket(ticket, |job| {
            Ok(self
                .outcome(RecogniseText {
                    document_id,
                    languages,
                    job,
                })?
                .into_iter()
                .map(Into::into)
                .collect())
        })
    }

    pub fn resume_text(
        &self,
        ticket: u64,
        document_id: String,
        languages: Vec<String>,
    ) -> Result<Vec<ScanPageTextState>, ScanFailure> {
        self.with_ticket(ticket, |job| {
            Ok(self
                .outcome(ResumeText {
                    document_id,
                    languages,
                    job,
                })?
                .into_iter()
                .map(Into::into)
                .collect())
        })
    }

    pub fn stop_text(&self, document_id: Option<String>) -> Result<u32, ScanFailure> {
        self.outcome(CancelText { document_id })
    }

    pub fn retry_page_text(&self, page_id: String) -> Result<(), ScanFailure> {
        self.outcome(RetryPageText { page_id })
    }

    pub fn text_status(&self, document_id: String) -> Result<Vec<ScanPageTextState>, ScanFailure> {
        Ok(self
            .outcome(TextStatus { document_id })?
            .into_iter()
            .map(Into::into)
            .collect())
    }

    pub fn page_text(&self, page_id: String) -> Result<Vec<ScanTextLine>, ScanFailure> {
        Ok(self
            .outcome(PageText { page_id })?
            .into_iter()
            .map(Into::into)
            .collect())
    }

    pub fn search_text(&self, query: String, folder_id: Option<String>) -> Result<Vec<ScanSearchHit>, ScanFailure> {
        Ok(self
            .outcome(SearchText { query, folder_id })?
            .into_iter()
            .map(Into::into)
            .collect())
    }

    pub fn export_plain_text(
        &self,
        ticket: u64,
        document_id: String,
        destination: String,
        page_marker: String,
    ) -> Result<ScanTextFile, ScanFailure> {
        self.with_ticket(ticket, |job| {
            self.outcome(ExportPlainText {
                document_id,
                destination,
                page_marker,
                job,
            })
            .map(ScanTextFile::from)
        })
    }

    pub fn export_word(
        &self,
        ticket: u64,
        document_id: String,
        destination: String,
        with_images: bool,
    ) -> Result<ScanTextFile, ScanFailure> {
        self.with_ticket(ticket, |job| {
            self.outcome(ExportWord {
                document_id,
                destination,
                with_images,
                job,
            })
            .map(ScanTextFile::from)
        })
    }

    pub fn propose_contact(&self, document_id: String) -> Result<ScanContact, ScanFailure> {
        Ok(self.outcome(ProposeContact { document_id })?.into())
    }

    pub fn write_contact(&self, contact: ScanContact, destination: String) -> Result<u64, ScanFailure> {
        self.outcome(WriteContact {
            contact: contact.into(),
            destination,
        })
    }

    pub fn suggest_titles(&self, document_id: String) -> Result<ScanTitleSuggestions, ScanFailure> {
        Ok(self.outcome(SuggestTitles { document_id })?.into())
    }

    pub fn find_text(&self, document_id: String, query: String) -> Result<Vec<ScanFoundLine>, ScanFailure> {
        Ok(self
            .outcome(FindText { document_id, query })?
            .into_iter()
            .map(Into::into)
            .collect())
    }

    pub fn document_info(&self, document_id: String) -> Result<ScanDocumentInfo, ScanFailure> {
        Ok(self.outcome(GetDocumentInfo { document_id })?.into())
    }

    pub fn rerecognise_text(
        &self,
        ticket: u64,
        document_id: String,
        languages: Vec<String>,
    ) -> Result<Vec<ScanPageTextState>, ScanFailure> {
        self.with_ticket(ticket, |job| {
            Ok(self
                .outcome(RerecogniseText {
                    document_id,
                    languages,
                    job,
                })?
                .into_iter()
                .map(Into::into)
                .collect())
        })
    }

    pub fn add_stroke(
        &self,
        page_id: String,
        kind: String,
        colour: String,
        width: f64,
        points: Vec<f64>,
    ) -> Result<ScanMarking, ScanFailure> {
        let kind = marking_kind_from_code(&kind)?;
        Ok(self
            .outcome(AddMarking {
                page_id,
                kind,
                colour,
                width: Some(width),
                points: points_from_flat(&points),
                at: None,
                note: None,
            })?
            .into())
    }

    pub fn add_note(
        &self,
        page_id: String,
        colour: String,
        x: f64,
        y: f64,
        text: String,
    ) -> Result<ScanMarking, ScanFailure> {
        Ok(self
            .outcome(AddMarking {
                page_id,
                kind: MarkingKind::Note,
                colour,
                width: None,
                points: Vec::new(),
                at: Some(brick_scan_imaging::Point { x, y }),
                note: Some(text),
            })?
            .into())
    }

    pub fn update_marking(
        &self,
        id: String,
        move_x: Option<f64>,
        move_y: Option<f64>,
        colour: Option<String>,
        width: Option<f64>,
        note: Option<String>,
    ) -> Result<ScanMarking, ScanFailure> {
        let move_by = match (move_x, move_y) {
            (None, None) => None,
            (x, y) => Some(brick_scan_imaging::Point {
                x: x.unwrap_or(0.0),
                y: y.unwrap_or(0.0),
            }),
        };
        Ok(self
            .outcome(UpdateMarking {
                id,
                move_by,
                colour,
                width,
                note,
            })?
            .into())
    }

    pub fn delete_marking(&self, id: String) -> Result<(), ScanFailure> {
        self.outcome(DeleteMarking { id })
    }

    pub fn list_markings(&self, page_id: String) -> Result<Vec<ScanMarking>, ScanFailure> {
        Ok(self
            .outcome(ListMarkings { page_id })?
            .into_iter()
            .map(Into::into)
            .collect())
    }

    pub fn set_erase(&self, page_id: String, strokes: Vec<ScanEraseStroke>) -> Result<ScanPage, ScanFailure> {
        Ok(self
            .outcome(SetErase {
                page_id,
                strokes: strokes.into_iter().map(Into::into).collect(),
            })?
            .into())
    }

    pub fn erase_strokes(&self, page_id: String) -> Result<Vec<ScanEraseStroke>, ScanFailure> {
        Ok(self
            .outcome(GetErase { page_id })?
            .into_iter()
            .map(Into::into)
            .collect())
    }

    pub fn preview_erase(
        &self,
        page_id: String,
        strokes: Vec<ScanEraseStroke>,
        max_side: u32,
    ) -> Result<Vec<u8>, ScanFailure> {
        self.outcome(PreviewErase {
            page_id,
            strokes: strokes.into_iter().map(Into::into).collect(),
            max_side,
        })
    }

    pub fn flatten_page(&self, ticket: u64, page_id: String, enabled: bool) -> Result<ScanFlattenReport, ScanFailure> {
        self.with_ticket(ticket, |job| {
            Ok(self
                .outcome(Flatten {
                    target: FlattenTarget::Page(page_id),
                    on: enabled,
                    job,
                })?
                .into())
        })
    }

    pub fn flatten_document(
        &self,
        ticket: u64,
        document_id: String,
        enabled: bool,
    ) -> Result<ScanFlattenReport, ScanFailure> {
        self.with_ticket(ticket, |job| {
            Ok(self
                .outcome(Flatten {
                    target: FlattenTarget::Document(document_id),
                    on: enabled,
                    job,
                })?
                .into())
        })
    }

    pub fn preview_flatten(&self, page_id: String, max_side: u32) -> Result<Vec<u8>, ScanFailure> {
        self.outcome(PreviewFlatten { page_id, max_side })
    }

    pub fn check_photo(&self, image: Vec<u8>) -> Result<ScanPhotoCheck, ScanFailure> {
        Ok(self.outcome(CheckPhoto { image })?.into())
    }

    pub fn mark_photos(&self, photo_ids: Vec<String>, imported: bool) -> Result<(), ScanFailure> {
        let mark = if imported {
            PhotoMark::Imported
        } else {
            PhotoMark::Dismissed
        };
        Ok(self.engine.dispatch(MarkPhotos { photo_ids, mark })?)
    }

    pub fn known_photos(&self, photo_ids: Vec<String>) -> Result<Vec<String>, ScanFailure> {
        Ok(self.engine.dispatch(KnownPhotos { photo_ids })?)
    }

    pub fn forget_photos(&self) -> Result<u32, ScanFailure> {
        Ok(self.engine.dispatch(ForgetPhotos)?)
    }

    pub fn pending_text(&self) -> Result<Vec<String>, ScanFailure> {
        Ok(self.engine.dispatch(PendingText)?)
    }

    pub fn take_print(&self, file_id: String) -> Result<Vec<u8>, ScanFailure> {
        self.outcome(TakePrint { file_id })
    }

    pub fn export_archive(
        &self,
        ticket: u64,
        folder_ids: Option<Vec<String>>,
        include_unfiled: bool,
        destination: String,
    ) -> Result<ScanArchiveSummary, ScanFailure> {
        let scope = match folder_ids {
            None => ArchiveScope::Everything,
            Some(ids) => ArchiveScope::Folders {
                ids,
                unfiled: include_unfiled,
            },
        };
        self.with_ticket(ticket, |job| {
            self.outcome(ExportArchive {
                scope,
                destination,
                job,
            })
            .map(ScanArchiveSummary::from)
        })
    }

    pub fn inspect_archive(&self, path: String) -> Result<ScanArchiveInfo, ScanFailure> {
        self.outcome(InspectArchive { path }).map(ScanArchiveInfo::from)
    }

    pub fn import_archive(&self, ticket: u64, path: String) -> Result<ScanImportReport, ScanFailure> {
        self.with_ticket(ticket, |job| {
            self.outcome(ImportArchive { path, job }).map(ScanImportReport::from)
        })
    }

    pub fn list_deleted(&self) -> Result<Vec<ScanDeletedDocument>, ScanFailure> {
        self.list_deleted_at(now())
    }

    #[frb(ignore)]
    pub fn list_deleted_at(&self, now: i64) -> Result<Vec<ScanDeletedDocument>, ScanFailure> {
        self.engine.dispatch(PurgeExpired { now })?;
        let listed = self.engine.dispatch(ListDeleted { now })?;
        Ok(listed.into_iter().map(ScanDeletedDocument::from).collect())
    }

    pub fn restore_deleted(&self, id: String) -> Result<ScanRestored, ScanFailure> {
        self.outcome(RestoreDeleted { id }).map(ScanRestored::from)
    }

    pub fn purge_deleted(&self, id: Option<String>) -> Result<u32, ScanFailure> {
        self.outcome(PurgeDeleted { id })
    }

    pub fn move_documents(
        &self,
        ids: Vec<String>,
        folder_id: Option<String>,
    ) -> Result<Vec<ScanMovedDocument>, ScanFailure> {
        Ok(self
            .outcome(MoveDocuments { ids, folder_id })?
            .into_iter()
            .map(ScanMovedDocument::from)
            .collect())
    }

    pub fn pin_documents(&self, ids: Vec<String>, pinned: bool) -> Result<Vec<ScanPinState>, ScanFailure> {
        Ok(self
            .outcome(PinDocuments { ids, pinned })?
            .into_iter()
            .map(ScanPinState::from)
            .collect())
    }

    pub fn restore_pins(&self, states: Vec<ScanPinState>) -> Result<Vec<ScanPinState>, ScanFailure> {
        let states = states.into_iter().map(PinState::from).collect();
        Ok(self
            .outcome(RestorePins { states })?
            .into_iter()
            .map(ScanPinState::from)
            .collect())
    }

    pub fn set_page_words(&self, words: Vec<String>) -> Result<(), ScanFailure> {
        Ok(self.engine.dispatch(SetPageWords { words })?)
    }

    pub fn delete_documents(&self, ids: Vec<String>) -> Result<u32, ScanFailure> {
        self.outcome(DeleteDocuments { ids })
    }

    pub fn restore_documents(&self, ids: Vec<String>) -> Result<Vec<ScanRestored>, ScanFailure> {
        Ok(self
            .outcome(RestoreDocuments { ids })?
            .into_iter()
            .map(ScanRestored::from)
            .collect())
    }

    fn with_ticket<T>(
        &self,
        ticket: u64,
        run: impl FnOnce(JobContext) -> Result<T, ScanFailure>,
    ) -> Result<T, ScanFailure> {
        let guard = self.engine.begin_job(self.tickets.sink(ticket));
        let result = if self.tickets.attach(ticket, &guard) {
            run(guard.context())
        } else {
            Err(Refusal::TicketUnknown.into())
        };
        self.tickets.close(ticket);
        result
    }

    #[frb(sync)]
    pub fn corner_problem(width: u32, height: u32, corners: ScanCorners) -> Option<String> {
        brick_scan_imaging::Quad::from(corners)
            .validate(width, height)
            .err()
            .map(|problem| corner_problem_code(problem).to_owned())
    }

    #[frb(sync)]
    pub fn trim_problem(width: u32, height: u32, corners: Option<ScanCorners>, trim: ScanTrim) -> Option<String> {
        let corners = corners.map(brick_scan_imaging::Quad::from);
        let (width, height) = brick_scan_imaging::straightened_size(width, height, corners.as_ref());
        brick_scan_imaging::Trim::from(trim)
            .validate(width, height)
            .err()
            .map(|problem| trim_problem_code(problem).to_owned())
    }

    #[frb(sync)]
    pub fn marking_colours() -> Vec<ScanMarkColour> {
        marking_colours()
            .into_iter()
            .map(|(kind, name, [red, green, blue])| ScanMarkColour {
                kind: kind.name().to_owned(),
                name: name.to_owned(),
                red,
                green,
                blue,
            })
            .collect()
    }

    #[frb(sync)]
    pub fn default_corners(width: u32, height: u32) -> ScanCorners {
        brick_scan_imaging::Quad::default_corners(width, height).into()
    }

    #[frb(sync)]
    pub fn command_names(&self) -> Vec<String> {
        self.engine.command_names().into_iter().map(str::to_owned).collect()
    }
}

fn corner_problem_code(problem: brick_scan_imaging::CornerProblem) -> &'static str {
    use brick_scan_imaging::CornerProblem;
    match problem {
        CornerProblem::NotFinite | CornerProblem::OutsideImage => "outside_image",
        CornerProblem::NotConvex => "not_convex",
        CornerProblem::TooSmall => "too_small",
        _ => "invalid",
    }
}
