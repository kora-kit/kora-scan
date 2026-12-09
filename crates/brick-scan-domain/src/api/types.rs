use crate::api::finish::ScanTrim;
use brick_engine::EngineError;
use brick_scan_imaging::{EraseStroke, Finish, FoundCode, InkPoint, Look, PageSize, Point, Quad, Retouch};

use crate::commands::FlattenReport;
use crate::commands::FoundLine;
use crate::commands::LongImageFile;
use crate::commands::MovedDocument;
use crate::commands::MovedFolder;
use crate::commands::PhotoCheck;
use crate::commands::PinState;
use crate::commands::PreviewReading;
use crate::commands::{
    ArchiveInfo, ArchiveSummary, CardSide, DeletedDocument, Document, DocumentDetail, DocumentKind, DrawnInk,
    ExportedFile, Folder, ImportReport, ImportedImage, NewPage, Page, PendingCapture, Placement, PrintFile,
    RedactionBox, Refusal, Restored, Signature, SplitPart,
};
use crate::commands::{MarkedRange, PageTextState, RecognisedLine, SearchHit, TextState};
use crate::commands::{Marking, MarkingKind};
use crate::commands::{TextFile, TitleSuggestions};
use crate::contact::Contact;
use crate::ranges::PageRange;

#[derive(Debug, Clone)]
pub struct ScanFailure {
    pub code: String,
    pub message: String,
}

impl From<EngineError> for ScanFailure {
    fn from(error: EngineError) -> Self {
        Self {
            code: error.code().to_owned(),
            message: error.to_string(),
        }
    }
}

impl From<Refusal> for ScanFailure {
    fn from(refusal: Refusal) -> Self {
        Self {
            code: refusal.code().to_owned(),
            message: refusal.code().to_owned(),
        }
    }
}

#[derive(Debug, Clone)]
pub struct ScanFolder {
    pub id: String,
    pub name: String,
    pub created_at: i64,
    pub parent_id: Option<String>,
    pub depth: u32,
    pub document_count: u32,
}

impl From<Folder> for ScanFolder {
    fn from(folder: Folder) -> Self {
        Self {
            id: folder.id,
            name: folder.name,
            created_at: folder.created_at,
            parent_id: folder.parent_id,
            depth: folder.depth,
            document_count: folder.document_count,
        }
    }
}

#[derive(Debug, Clone)]
pub struct ScanMovedFolder {
    pub folder: ScanFolder,
    pub previous_parent_id: Option<String>,
}

impl From<MovedFolder> for ScanMovedFolder {
    fn from(moved: MovedFolder) -> Self {
        Self {
            folder: moved.folder.into(),
            previous_parent_id: moved.previous_parent_id,
        }
    }
}

#[derive(Debug, Clone, Copy)]
pub struct ScanCorners {
    pub top_left_x: f64,
    pub top_left_y: f64,
    pub top_right_x: f64,
    pub top_right_y: f64,
    pub bottom_right_x: f64,
    pub bottom_right_y: f64,
    pub bottom_left_x: f64,
    pub bottom_left_y: f64,
}

impl From<Quad> for ScanCorners {
    fn from(q: Quad) -> Self {
        Self {
            top_left_x: q.top_left.x,
            top_left_y: q.top_left.y,
            top_right_x: q.top_right.x,
            top_right_y: q.top_right.y,
            bottom_right_x: q.bottom_right.x,
            bottom_right_y: q.bottom_right.y,
            bottom_left_x: q.bottom_left.x,
            bottom_left_y: q.bottom_left.y,
        }
    }
}

impl From<ScanCorners> for Quad {
    fn from(c: ScanCorners) -> Self {
        Quad::new(
            Point::new(c.top_left_x, c.top_left_y),
            Point::new(c.top_right_x, c.top_right_y),
            Point::new(c.bottom_right_x, c.bottom_right_y),
            Point::new(c.bottom_left_x, c.bottom_left_y),
        )
    }
}

#[derive(Debug, Clone)]
pub struct ScanImportedImage {
    pub file_id: String,
    pub width: u32,
    pub height: u32,
    pub detected: Option<ScanCorners>,
}

impl From<ImportedImage> for ScanImportedImage {
    fn from(image: ImportedImage) -> Self {
        Self {
            file_id: image.file_id,
            width: image.width,
            height: image.height,
            detected: image.detected.map(ScanCorners::from),
        }
    }
}

#[derive(Debug, Clone)]
pub struct ScanPendingCapture {
    pub file_id: String,
    pub folder_id: Option<String>,
    pub width: u32,
    pub height: u32,
    pub detected: Option<ScanCorners>,
    pub captured_at: i64,
}

impl From<PendingCapture> for ScanPendingCapture {
    fn from(capture: PendingCapture) -> Self {
        Self {
            file_id: capture.file_id,
            folder_id: capture.folder_id,
            width: capture.width,
            height: capture.height,
            detected: capture.detected.map(ScanCorners::from),
            captured_at: capture.captured_at,
        }
    }
}

#[derive(Debug, Clone, Copy)]
pub struct ScanPreviewReading {
    pub outline: Option<ScanCorners>,
    pub dark: bool,
    pub glare: bool,
    pub blurred: bool,
}

impl From<PreviewReading> for ScanPreviewReading {
    fn from(reading: PreviewReading) -> Self {
        Self {
            outline: reading.outline.map(ScanCorners::from),
            dark: reading.hints.dark,
            glare: reading.hints.glare,
            blurred: reading.hints.blurred,
        }
    }
}

#[derive(Debug, Clone)]
pub struct ScanNewPage {
    pub file_id: String,
    pub corners: Option<ScanCorners>,
    pub look: String,
    pub quarter_turns: u8,
}

impl TryFrom<ScanNewPage> for NewPage {
    type Error = ScanFailure;

    fn try_from(page: ScanNewPage) -> Result<Self, ScanFailure> {
        Ok(NewPage {
            file_id: page.file_id,
            corners: page.corners.map(Quad::from),
            look: look_from_code(&page.look)?,
            quarter_turns: page.quarter_turns,
            page_size: None,
            card: None,
            retouch: Retouch::default(),
            finish: Finish::default(),
        })
    }
}

pub(crate) fn look_from_code(code: &str) -> Result<Look, ScanFailure> {
    match code {
        "original" => Ok(Look::Original),
        "shadow_free" => Ok(Look::ShadowFree),
        "clean_colour" => Ok(Look::CleanColour),
        "greyscale" => Ok(Look::Greyscale),
        "black_white" => Ok(Look::BlackWhite),
        "whiteboard" => Ok(Look::Whiteboard),
        _ => Err(ScanFailure {
            code: "scan.page.unknown_look".to_owned(),
            message: "this look does not exist".to_owned(),
        }),
    }
}

pub(crate) fn size_from_code(code: &str) -> Result<PageSize, ScanFailure> {
    match code {
        "a4" => Ok(PageSize::A4),
        "letter" => Ok(PageSize::Letter),
        "id_1" => Ok(PageSize::IdCard),
        "id_3" => Ok(PageSize::Passport),
        _ => Err(ScanFailure {
            code: "scan.page.unknown_size".to_owned(),
            message: "this page size does not exist".to_owned(),
        }),
    }
}

pub(crate) fn size_code(size: PageSize) -> String {
    match size {
        PageSize::A4 => "a4",
        PageSize::Letter => "letter",
        PageSize::IdCard => "id_1",
        PageSize::Passport => "id_3",
    }
    .to_owned()
}

pub(crate) fn look_code(look: Look) -> String {
    match look {
        Look::Original => "original",
        Look::ShadowFree => "shadow_free",
        Look::CleanColour => "clean_colour",
        Look::Greyscale => "greyscale",
        Look::BlackWhite => "black_white",
        Look::Whiteboard => "whiteboard",
    }
    .to_owned()
}

#[derive(Debug, Clone)]
pub struct ScanDocument {
    pub id: String,
    pub folder_id: Option<String>,
    pub title: String,
    pub imported_pdf: bool,
    pub page_count: u32,
    pub created_at: i64,
    pub changed_at: i64,
    pub pinned_at: Option<i64>,
    pub title_is_default: bool,
}

impl From<Document> for ScanDocument {
    fn from(document: Document) -> Self {
        Self {
            id: document.id,
            folder_id: document.folder_id,
            title: document.title,
            imported_pdf: document.kind == DocumentKind::ImportedPdf,
            page_count: document.page_count,
            created_at: document.created_at,
            changed_at: document.changed_at,
            pinned_at: document.pinned_at,
            title_is_default: document.title_is_default,
        }
    }
}

#[derive(Debug, Clone)]
pub struct ScanPage {
    pub id: String,
    pub position: u32,
    pub width: u32,
    pub height: u32,
    pub corners: Option<ScanCorners>,
    pub look: String,
    pub quarter_turns: u8,
    pub from_pdf: bool,
    pub page_size: Option<String>,
    pub card: Option<ScanCard>,
    pub erased: bool,
    pub flattened: bool,
    pub brightness: i8,
    pub contrast: i8,
    pub trim: Option<ScanTrim>,
}

#[derive(Debug, Clone)]
pub struct ScanCard {
    pub paper: String,
    pub back: Option<ScanCardBack>,
}

#[derive(Debug, Clone)]
pub struct ScanCardBack {
    pub width: u32,
    pub height: u32,
    pub corners: Option<ScanCorners>,
}

#[derive(Debug, Clone)]
pub struct ScanCardSide {
    pub file_id: String,
    pub corners: Option<ScanCorners>,
}

impl From<ScanCardSide> for CardSide {
    fn from(side: ScanCardSide) -> Self {
        Self {
            file_id: side.file_id,
            corners: side.corners.map(Quad::from),
        }
    }
}

impl From<Page> for ScanPage {
    fn from(page: Page) -> Self {
        Self {
            id: page.id,
            position: page.position,
            width: page.width,
            height: page.height,
            corners: page.corners.map(ScanCorners::from),
            look: look_code(page.look),
            quarter_turns: page.quarter_turns,
            from_pdf: page.source_page.is_some(),
            page_size: page.page_size.map(size_code),
            erased: page.erased,
            flattened: page.flattened,
            brightness: page.finish.adjustments.brightness,
            contrast: page.finish.adjustments.contrast,
            trim: page.finish.trim.map(ScanTrim::from),
            card: page.card.map(|card| ScanCard {
                paper: size_code(card.paper),
                back: card.back.map(|back| ScanCardBack {
                    width: back.width,
                    height: back.height,
                    corners: back.corners.map(ScanCorners::from),
                }),
            }),
        }
    }
}

#[derive(Debug, Clone)]
pub struct ScanDocumentDetail {
    pub document: ScanDocument,
    pub pages: Vec<ScanPage>,
}

impl From<DocumentDetail> for ScanDocumentDetail {
    fn from(detail: DocumentDetail) -> Self {
        Self {
            document: detail.document.into(),
            pages: detail.pages.into_iter().map(ScanPage::from).collect(),
        }
    }
}

#[derive(Debug, Clone)]
pub struct ScanExportedFile {
    pub path: String,
    pub page_count: u32,
    pub byte_size: u64,
    pub over_target: bool,
}

#[derive(Clone)]
pub struct ScanLongImageOptions {
    pub page_ids: Option<Vec<String>>,
    pub gap: bool,
    pub width: u32,
}

#[derive(Clone)]
pub struct ScanLongImage {
    pub path: String,
    pub width: u32,
    pub height: u32,
    pub page_count: u32,
}

impl From<LongImageFile> for ScanLongImage {
    fn from(file: LongImageFile) -> Self {
        Self {
            path: file.path,
            width: file.width,
            height: file.height,
            page_count: file.page_count,
        }
    }
}

#[derive(Clone)]
pub struct ScanPrintFile {
    pub file_id: String,
    pub page_count: u32,
    pub byte_size: u64,
}

impl From<PrintFile> for ScanPrintFile {
    fn from(file: PrintFile) -> Self {
        Self {
            file_id: file.file_id,
            page_count: file.page_count,
            byte_size: file.byte_size,
        }
    }
}

#[derive(Clone)]
pub struct ScanRedactionBox {
    pub page_id: String,
    pub x: f64,
    pub y: f64,
    pub width: f64,
    pub height: f64,
}

impl From<ScanRedactionBox> for RedactionBox {
    fn from(area: ScanRedactionBox) -> Self {
        Self {
            page_id: area.page_id,
            x: area.x,
            y: area.y,
            width: area.width,
            height: area.height,
        }
    }
}

#[derive(Clone)]
pub struct ScanPdfOptions {
    pub paper: String,
    pub target_bytes: Option<u64>,
    pub password: Option<String>,
    pub watermark: Option<String>,
    pub text_layer: bool,
    pub markings: bool,
}

impl From<ExportedFile> for ScanExportedFile {
    fn from(file: ExportedFile) -> Self {
        Self {
            path: file.path,
            page_count: file.page_count,
            byte_size: file.byte_size,
            over_target: file.over_target,
        }
    }
}

#[derive(Debug, Clone, Copy)]
pub struct ScanJobProgress {
    pub done: u64,
    pub total: u64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ScanPageRange {
    pub first: u32,
    pub last: u32,
}

impl From<PageRange> for ScanPageRange {
    fn from(range: PageRange) -> Self {
        Self {
            first: range.first,
            last: range.last,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ScanSplitPart {
    pub first: u32,
    pub last: u32,
    pub title: String,
}

impl From<ScanSplitPart> for SplitPart {
    fn from(part: ScanSplitPart) -> Self {
        Self {
            range: PageRange {
                first: part.first,
                last: part.last,
            },
            title: part.title,
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq)]
pub struct ScanInkPoint {
    pub x: f32,
    pub y: f32,
    pub pressure: f32,
}

impl From<ScanInkPoint> for InkPoint {
    fn from(point: ScanInkPoint) -> Self {
        Self {
            x: point.x,
            y: point.y,
            pressure: point.pressure,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ScanSignature {
    pub id: String,
    pub width: u32,
    pub height: u32,
    pub created_at: i64,
}

impl From<Signature> for ScanSignature {
    fn from(signature: Signature) -> Self {
        Self {
            id: signature.id,
            width: signature.width,
            height: signature.height,
            created_at: signature.created_at,
        }
    }
}

#[derive(Debug, Clone, PartialEq)]
pub struct ScanPlacement {
    pub page_id: String,
    pub signature_id: Option<String>,
    pub text: Option<String>,
    pub left: f64,
    pub top: f64,
    pub width: f64,
    pub turn: f64,
}

impl From<ScanPlacement> for Placement {
    fn from(placement: ScanPlacement) -> Self {
        Self {
            page_id: placement.page_id,
            signature_id: placement.signature_id,
            text: placement.text,
            left: placement.left,
            top: placement.top,
            width: placement.width,
            turn: placement.turn,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ScanArchiveSummary {
    pub path: String,
    pub folders: u32,
    pub documents: u32,
    pub pages: u32,
    pub signatures: u32,
    pub byte_size: u64,
}

impl From<ArchiveSummary> for ScanArchiveSummary {
    fn from(summary: ArchiveSummary) -> Self {
        Self {
            path: summary.path,
            folders: summary.folders,
            documents: summary.documents,
            pages: summary.pages,
            signatures: summary.signatures,
            byte_size: summary.byte_size,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ScanArchiveInfo {
    pub version: u32,
    pub writer: String,
    pub created_millis: i64,
    pub folders: u32,
    pub documents: u32,
    pub pages: u32,
    pub signatures: u32,
}

impl From<ArchiveInfo> for ScanArchiveInfo {
    fn from(info: ArchiveInfo) -> Self {
        Self {
            version: info.version,
            writer: info.writer,
            created_millis: info.created,
            folders: info.folders,
            documents: info.documents,
            pages: info.pages,
            signatures: info.signatures,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ScanRefusedItem {
    pub item: String,
    pub code: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ScanImportReport {
    pub folders_created: u32,
    pub documents: u32,
    pub pages: u32,
    pub signatures: u32,
    pub refused: Vec<ScanRefusedItem>,
    pub cancelled: bool,
}

impl From<ImportReport> for ScanImportReport {
    fn from(report: ImportReport) -> Self {
        Self {
            folders_created: report.folders_created,
            documents: report.documents,
            pages: report.pages,
            signatures: report.signatures,
            refused: report
                .refused
                .into_iter()
                .map(|r| ScanRefusedItem {
                    item: r.item,
                    code: r.code,
                })
                .collect(),
            cancelled: report.cancelled,
        }
    }
}

#[derive(Debug, Clone)]
pub struct ScanDeletedDocument {
    pub document: ScanDocument,
    pub deleted_at: i64,
    pub days_left: u32,
}

impl From<DeletedDocument> for ScanDeletedDocument {
    fn from(deleted: DeletedDocument) -> Self {
        Self {
            document: deleted.document.into(),
            deleted_at: deleted.deleted_at,
            days_left: deleted.days_left,
        }
    }
}

#[derive(Debug, Clone)]
pub struct ScanRestored {
    pub document: ScanDocument,
    pub folder_missing: bool,
}

impl From<Restored> for ScanRestored {
    fn from(restored: Restored) -> Self {
        Self {
            document: restored.document.into(),
            folder_missing: restored.folder_missing,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ScanDrawnInk {
    pub png: Vec<u8>,
    pub width: u32,
    pub height: u32,
}

impl From<DrawnInk> for ScanDrawnInk {
    fn from(ink: DrawnInk) -> Self {
        Self {
            png: ink.png,
            width: ink.width,
            height: ink.height,
        }
    }
}

#[derive(Debug, Clone)]
pub struct ScanCode {
    pub text: Option<String>,
    pub web_address: bool,
}

impl From<FoundCode> for ScanCode {
    fn from(code: FoundCode) -> Self {
        match code {
            FoundCode::Text(text) => Self {
                web_address: is_web_address(&text),
                text: Some(text),
            },
            FoundCode::Unreadable => Self {
                text: None,
                web_address: false,
            },
        }
    }
}

fn is_web_address(text: &str) -> bool {
    let lower = text.trim().to_ascii_lowercase();
    (lower.starts_with("https://") || lower.starts_with("http://"))
        && !text.trim().chars().any(char::is_whitespace)
        && lower.len() > "https://".len()
}

#[derive(Clone)]
pub struct ScanPageTextState {
    pub page_id: String,
    pub state: String,
}

impl From<PageTextState> for ScanPageTextState {
    fn from(page: PageTextState) -> Self {
        Self {
            page_id: page.page_id,
            state: match page.state {
                TextState::None => "none",
                TextState::Queued => "queued",
                TextState::Running => "running",
                TextState::Done => "done",
                TextState::Stopped => "stopped",
                TextState::Failed => "failed",
            }
            .to_owned(),
        }
    }
}

#[derive(Clone)]
pub struct ScanTextLine {
    pub text: String,
    pub confidence: f64,
    pub low_confidence: bool,
    pub x: f64,
    pub y: f64,
    pub width: f64,
    pub height: f64,
}

impl From<RecognisedLine> for ScanTextLine {
    fn from(line: RecognisedLine) -> Self {
        Self {
            text: line.text,
            confidence: line.confidence,
            low_confidence: line.low_confidence,
            x: line.x,
            y: line.y,
            width: line.width,
            height: line.height,
        }
    }
}

#[derive(Clone)]
pub struct ScanMarkedRange {
    pub start: u32,
    pub length: u32,
}

#[derive(Clone)]
pub struct ScanSearchHit {
    pub document: ScanDocument,
    pub title_marks: Vec<ScanMarkedRange>,
    pub page_ids: Vec<String>,
    pub excerpt: Option<String>,
    pub excerpt_marks: Vec<ScanMarkedRange>,
}

impl From<SearchHit> for ScanSearchHit {
    fn from(hit: SearchHit) -> Self {
        let ranges = |marks: Vec<MarkedRange>| {
            marks
                .into_iter()
                .map(|mark| ScanMarkedRange {
                    start: mark.start,
                    length: mark.length,
                })
                .collect()
        };
        Self {
            document: hit.document.into(),
            title_marks: ranges(hit.title_marks),
            page_ids: hit.page_ids,
            excerpt: hit.excerpt,
            excerpt_marks: ranges(hit.excerpt_marks),
        }
    }
}

#[derive(Clone)]
pub struct ScanTextFile {
    pub path: String,
    pub page_count: u32,
    pub unread_pages: u32,
    pub byte_size: u64,
}

impl From<TextFile> for ScanTextFile {
    fn from(file: TextFile) -> Self {
        Self {
            path: file.path,
            page_count: file.page_count,
            unread_pages: file.unread_pages,
            byte_size: file.byte_size,
        }
    }
}

#[derive(Clone)]
pub struct ScanContact {
    pub name: String,
    pub organisation: String,
    pub job_title: String,
    pub phones: Vec<String>,
    pub emails: Vec<String>,
    pub web: String,
    pub address: String,
}

impl From<Contact> for ScanContact {
    fn from(contact: Contact) -> Self {
        Self {
            name: contact.name,
            organisation: contact.organisation,
            job_title: contact.job_title,
            phones: contact.phones,
            emails: contact.emails,
            web: contact.web,
            address: contact.address,
        }
    }
}

impl From<ScanContact> for Contact {
    fn from(contact: ScanContact) -> Self {
        Self {
            name: contact.name,
            organisation: contact.organisation,
            job_title: contact.job_title,
            phones: contact.phones,
            emails: contact.emails,
            web: contact.web,
            address: contact.address,
        }
    }
}

#[derive(Clone)]
pub struct ScanFoundDate {
    pub year: i32,
    pub month: u8,
    pub day: u8,
}

#[derive(Clone)]
pub struct ScanTitleSuggestions {
    pub headings: Vec<String>,
    pub date: Option<ScanFoundDate>,
}

impl From<TitleSuggestions> for ScanTitleSuggestions {
    fn from(found: TitleSuggestions) -> Self {
        Self {
            headings: found.headings,
            date: found.date.map(|date| ScanFoundDate {
                year: date.year,
                month: date.month,
                day: date.day,
            }),
        }
    }
}

#[derive(Clone)]
pub struct ScanFoundLine {
    pub page_id: String,
    pub text: String,
    pub x: f64,
    pub y: f64,
    pub width: f64,
    pub height: f64,
}

impl From<FoundLine> for ScanFoundLine {
    fn from(line: FoundLine) -> Self {
        Self {
            page_id: line.page_id,
            text: line.text,
            x: line.x,
            y: line.y,
            width: line.width,
            height: line.height,
        }
    }
}

#[derive(Clone)]
pub struct ScanMarking {
    pub id: String,
    pub page_id: String,
    pub kind: String,
    pub colour: String,
    pub width: Option<f64>,
    pub points: Vec<f64>,
    pub x: Option<f64>,
    pub y: Option<f64>,
    pub note: Option<String>,
}

impl From<Marking> for ScanMarking {
    fn from(marking: Marking) -> Self {
        Self {
            id: marking.id,
            page_id: marking.page_id,
            kind: marking.kind.name().to_owned(),
            colour: marking.colour,
            width: marking.width,
            points: marking.points.iter().flat_map(|p| [p.x, p.y]).collect(),
            x: marking.at.map(|p| p.x),
            y: marking.at.map(|p| p.y),
            note: marking.note,
        }
    }
}

pub(crate) fn marking_kind_from_code(code: &str) -> Result<MarkingKind, ScanFailure> {
    MarkingKind::from_name(code).ok_or_else(|| ScanFailure {
        code: "scan.markup.invalid".to_owned(),
        message: "this kind of marking does not exist".to_owned(),
    })
}

pub(crate) fn points_from_flat(flat: &[f64]) -> Vec<Point> {
    flat.as_chunks::<2>()
        .0
        .iter()
        .map(|[x, y]| Point { x: *x, y: *y })
        .collect()
}

#[derive(Clone)]
pub struct ScanMarkColour {
    pub kind: String,
    pub name: String,
    pub red: u8,
    pub green: u8,
    pub blue: u8,
}

#[derive(Clone)]
pub struct ScanEraseStroke {
    pub width: f64,
    pub points: Vec<f64>,
}

impl From<ScanEraseStroke> for EraseStroke {
    fn from(stroke: ScanEraseStroke) -> Self {
        Self {
            width: stroke.width,
            points: stroke.points.as_chunks::<2>().0.iter().map(|[x, y]| (*x, *y)).collect(),
        }
    }
}

impl From<EraseStroke> for ScanEraseStroke {
    fn from(stroke: EraseStroke) -> Self {
        Self {
            width: stroke.width,
            points: stroke.points.into_iter().flat_map(|(x, y)| [x, y]).collect(),
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ScanFlattenReport {
    pub flattened: Vec<String>,
    pub refused: Vec<String>,
    pub cancelled: bool,
}

impl From<FlattenReport> for ScanFlattenReport {
    fn from(report: FlattenReport) -> Self {
        Self {
            flattened: report.flattened,
            refused: report.refused,
            cancelled: report.cancelled,
        }
    }
}

#[derive(Debug, Clone)]
pub struct ScanPhotoCheck {
    pub corners: Option<ScanCorners>,
    pub width: u32,
    pub height: u32,
    pub document: bool,
}

impl From<PhotoCheck> for ScanPhotoCheck {
    fn from(check: PhotoCheck) -> Self {
        Self {
            corners: check.corners.map(ScanCorners::from),
            width: check.width,
            height: check.height,
            document: check.document,
        }
    }
}

#[derive(Debug, Clone)]
pub struct ScanPinState {
    pub id: String,
    pub pinned_at: Option<i64>,
}

impl From<PinState> for ScanPinState {
    fn from(state: PinState) -> Self {
        Self {
            id: state.id,
            pinned_at: state.pinned_at,
        }
    }
}

impl From<ScanPinState> for PinState {
    fn from(state: ScanPinState) -> Self {
        Self {
            id: state.id,
            pinned_at: state.pinned_at,
        }
    }
}

#[derive(Debug, Clone)]
pub struct ScanMovedDocument {
    pub id: String,
    pub previous_folder_id: Option<String>,
}

impl From<MovedDocument> for ScanMovedDocument {
    fn from(moved: MovedDocument) -> Self {
        Self {
            id: moved.id,
            previous_folder_id: moved.previous_folder_id,
        }
    }
}
