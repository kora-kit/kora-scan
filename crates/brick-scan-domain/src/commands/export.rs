use std::fs;
use std::path::{Path, PathBuf};

use brick_engine::{Command, CommandError, JobContext};
use brick_scan_imaging::{RgbImage, STAMP_FONT, draw_strokes, encode_jpeg, encode_png, fit_within};

use super::card::render_whole;
use super::compress::{MIN_TARGET_BYTES, sized_pdf};
use super::context::ScanContext;
use brick_scan_pdf::{
    LayerLine, MAX_PASSWORD_BYTES, PageMarks, PdfError, PickedPage, Shrink, assemble, mark_up, protect, shrink_images,
    text_layer, watermark,
};

use super::text::{RecognisedLine, page_lines};

use super::document::{Document, Page, read_document, read_pages};
use super::markup::shown_marks;
use super::page::load_original;
use super::pdf_import::{refusal_for, source_pdf};
use super::refusal::{Outcome, Refusal};
use crate::pdf::{Paper, PdfBuilder, Placement};

pub const EXPORT_MAX_SIDE: u32 = 3000;
pub const EXPORT_QUALITY: u8 = 85;
pub(super) const PRODUCER: &str = concat!("Brick Scan ", env!("CARGO_PKG_VERSION"));

pub struct ExportPdf {
    pub document_id: String,
    pub paper: String,
    pub destination: String,
    pub target_bytes: Option<u64>,
    pub password: Option<String>,
    pub watermark: Option<String>,
    pub text_layer: bool,
    pub markings: bool,
    pub job: JobContext,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ExportedFile {
    pub path: String,
    pub page_count: u32,
    pub byte_size: u64,
    pub over_target: bool,
}

impl Command for ExportPdf {
    const NAME: &'static str = "scan.pdf.export";
    type Output = Outcome<ExportedFile>;
}

pub(super) fn export_pdf(context: &ScanContext, command: ExportPdf) -> Result<Outcome<ExportedFile>, CommandError> {
    let Some(paper) = Paper::from_name(&command.paper) else {
        return Ok(Err(Refusal::UnknownPaper));
    };
    let Some(destination) = writable_destination(&command.destination) else {
        return Ok(Err(Refusal::ExportFailed));
    };
    if command
        .password
        .as_deref()
        .is_some_and(|password| password.is_empty() || password.len() > MAX_PASSWORD_BYTES)
    {
        return Ok(Err(Refusal::BadPassword));
    }
    let Some(_work) = context.begin_work::<ExportPdf>(&command.document_id)? else {
        return Ok(Err(Refusal::Busy));
    };
    let loaded = context.store.command::<ExportPdf, _>(|store| {
        let connection = store.connection();
        Ok(match read_document(connection, &command.document_id)? {
            Some(document) => Some((document, read_pages(connection, &command.document_id)?)),
            None => None,
        })
    })?;
    let Some((document, pages)) = loaded else {
        return Ok(Err(Refusal::DocumentNotFound));
    };
    let total = u64::try_from(pages.len()).unwrap_or(u64::MAX);
    let layout = Layout {
        paper,
        text: command.text_layer,
        markings: command.markings,
    };
    let made = match command.target_bytes {
        Some(target) if target < MIN_TARGET_BYTES => return Ok(Err(Refusal::TargetTooSmall)),
        Some(target) => sized_pdf::<ExportPdf>(context, &document, &pages, layout, target, |done, total| {
            command.job.advance::<ExportPdf>(done, Some(total))
        })?
        .map(|sized| (sized.bytes, !sized.reached)),
        None => pdf_bytes_at::<ExportPdf>(context, &document, &pages, layout, FULL_SIZE, |done| {
            command.job.advance::<ExportPdf>(done, Some(total))
        })?
        .map(|bytes| (bytes, false)),
    };
    let (bytes, over_target) = match made {
        Ok(made) => made,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let bytes = match command.watermark.as_deref() {
        Some(text) => match watermark(&bytes, text, STAMP_FONT) {
            Ok(marked) => marked,
            Err(PdfError::UnsupportedText) => return Ok(Err(Refusal::WatermarkText)),
            Err(_) => return Ok(Err(Refusal::ExportFailed)),
        },
        None => bytes,
    };
    let bytes = match command.password.as_deref() {
        Some(password) => match locked(&bytes, password) {
            Ok(locked) => locked,
            Err(refusal) => return Ok(Err(refusal)),
        },
        None => bytes,
    };
    let over_target = over_target
        || command
            .target_bytes
            .is_some_and(|target| u64::try_from(bytes.len()).unwrap_or(u64::MAX) > target);
    command.job.advance::<ExportPdf>(total, Some(total))?;
    if write_whole(&destination, &bytes).is_err() {
        return Ok(Err(Refusal::ExportFailed));
    }
    Ok(Ok(ExportedFile {
        path: destination.to_string_lossy().into_owned(),
        page_count: u32::try_from(pages.len()).unwrap_or(u32::MAX),
        byte_size: u64::try_from(bytes.len()).unwrap_or(u64::MAX),
        over_target,
    }))
}

fn locked(bytes: &[u8], password: &str) -> Outcome<Vec<u8>> {
    let mut key = [0_u8; 32];
    getrandom::fill(&mut key).map_err(|_| Refusal::ExportFailed)?;
    protect(bytes, password, &key).map_err(|error| match error {
        PdfError::BadPassword => Refusal::BadPassword,
        _ => Refusal::ExportFailed,
    })
}

pub(super) const FULL_SIZE: Shrink = Shrink {
    max_side: EXPORT_MAX_SIDE,
    quality: EXPORT_QUALITY,
};

pub(super) fn pdf_bytes<C: Command>(
    context: &ScanContext,
    document: &Document,
    pages: &[Page],
    paper: Paper,
    progress: impl FnMut(u64) -> Result<(), CommandError>,
) -> Result<Outcome<Vec<u8>>, CommandError> {
    pdf_bytes_at::<C>(
        context,
        document,
        pages,
        Layout {
            paper,
            text: false,
            markings: false,
        },
        FULL_SIZE,
        progress,
    )
}

#[derive(Clone, Copy)]
pub(super) struct Layout {
    pub(super) paper: Paper,
    pub(super) text: bool,
    pub(super) markings: bool,
}

pub(super) fn pdf_bytes_at<C: Command>(
    context: &ScanContext,
    document: &Document,
    pages: &[Page],
    layout: Layout,
    shrink: Shrink,
    mut progress: impl FnMut(u64) -> Result<(), CommandError>,
) -> Result<Outcome<Vec<u8>>, CommandError> {
    if pages.iter().all(|page| page.source_page.is_none()) {
        return scanned_pdf::<C>(context, &document.title, pages, layout, shrink, progress);
    }
    let source = match source_pdf::<C>(context, &document.id)? {
        Ok(source) if shrink == FULL_SIZE => source,
        Ok(source) => match shrink_images(&source, shrink) {
            Ok(smaller) => smaller,
            Err(error) => return Ok(Err(refusal_for(error))),
        },
        Err(refusal) => return Ok(Err(refusal)),
    };
    let scanned_pages: Vec<Page> = pages
        .iter()
        .filter(|page| page.source_page.is_none())
        .cloned()
        .collect();
    let scanned = if scanned_pages.is_empty() {
        Vec::new()
    } else {
        match scanned_pdf::<C>(context, &document.title, &scanned_pages, layout, shrink, &mut progress)? {
            Ok(bytes) => bytes,
            Err(refusal) => return Ok(Err(refusal)),
        }
    };
    let mut next_scanned = 0;
    let picks = pages
        .iter()
        .map(|page| match page.source_page {
            Some(index) => PickedPage {
                source: 0,
                index: usize::try_from(index).unwrap_or(usize::MAX),
                quarter_turns: page.quarter_turns,
            },
            None => {
                next_scanned += 1;
                PickedPage {
                    source: 1,
                    index: next_scanned - 1,
                    quarter_turns: 0,
                }
            }
        })
        .collect::<Vec<_>>();
    progress(u64::try_from(pages.len()).unwrap_or(u64::MAX))?;
    let whole = match assemble(&[&source, &scanned], &picks) {
        Ok(whole) => whole,
        Err(error) => return Ok(Err(refusal_for(error))),
    };
    if !layout.markings {
        return Ok(Ok(whole));
    }
    let marks = context.store.command::<C, _>(|store| {
        let connection = store.connection();
        let mut marks = Vec::with_capacity(pages.len());
        for page in pages {
            marks.push(match page.source_page {
                Some(_) => shown_marks(connection, &page.id, page.quarter_turns)?.for_pdf(None),
                None => PageMarks::default(),
            });
        }
        Ok(marks)
    })?;
    Ok(mark_up(&whole, &marks).map_err(|_| Refusal::ExportFailed))
}

fn scanned_pdf<C: Command>(
    context: &ScanContext,
    title: &str,
    pages: &[Page],
    layout: Layout,
    shrink: Shrink,
    mut progress: impl FnMut(u64) -> Result<(), CommandError>,
) -> Result<Outcome<Vec<u8>>, CommandError> {
    let mut builder = PdfBuilder::new(layout.paper);
    for (done, page) in (0_u64..).zip(pages) {
        progress(done)?;
        let image = match rendered::<C>(context, page)? {
            Ok(image) => image,
            Err(refusal) => return Ok(Err(refusal)),
        };
        let image = fit_within(&image, shrink.max_side);
        let jpeg = encode_jpeg(&image, shrink.quality).map_err(|e| CommandError::failed::<C>(e.to_string()))?;
        let physical = page
            .card
            .as_ref()
            .map(|card| card.paper)
            .or(page.page_size)
            .map(|size| {
                let (w, h) = size.oriented_like(image.width(), image.height());
                (millimetres_to_points(w), millimetres_to_points(h))
            });
        builder.add_jpeg_page(&jpeg, image.width(), image.height(), physical);
    }
    let placements = builder.placements().to_vec();
    let bytes = builder.finish(title, PRODUCER);
    let bytes = if layout.markings {
        let marks = context.store.command::<C, _>(|store| {
            let connection = store.connection();
            let mut marks = Vec::with_capacity(pages.len());
            for (page, placed) in pages.iter().zip(&placements) {
                let (x, y) = (f64::from(placed.origin.0), f64::from(placed.origin.1));
                let area = [x, y, x + f64::from(placed.size.0), y + f64::from(placed.size.1)];
                marks.push(shown_marks(connection, &page.id, page.quarter_turns)?.for_pdf(Some(area)));
            }
            Ok(marks)
        })?;
        match mark_up(&bytes, &marks) {
            Ok(marked) => marked,
            Err(_) => return Ok(Err(Refusal::ExportFailed)),
        }
    } else {
        bytes
    };
    if !layout.text {
        return Ok(Ok(bytes));
    }
    let lines = context.store.command::<C, _>(|store| {
        let connection = store.connection();
        let mut lines = Vec::with_capacity(pages.len());
        for page in pages {
            lines.push(page_lines(connection, &page.id, page.quarter_turns)?.unwrap_or_default());
        }
        Ok(lines)
    })?;
    let layers: Vec<Vec<LayerLine>> = lines
        .into_iter()
        .zip(&placements)
        .map(|(lines, placed)| lines.into_iter().map(|line| laid(&line, placed)).collect())
        .collect();
    Ok(text_layer(&bytes, &layers, STAMP_FONT).map_err(|_| Refusal::ExportFailed))
}

fn laid(line: &RecognisedLine, placed: &Placement) -> LayerLine {
    let (width, height) = (f64::from(placed.size.0), f64::from(placed.size.1));
    LayerLine {
        text: line.text.clone(),
        x: f64::from(placed.origin.0) + line.x * width,
        y: f64::from(placed.origin.1) + (1.0 - line.y - line.height) * height,
        width: line.width * width,
        height: line.height * height,
    }
}

pub(super) fn writable_destination(destination: &str) -> Option<PathBuf> {
    let path = Path::new(destination);
    let parent = path.parent()?;
    (path.is_absolute() && path.file_name().is_some() && parent.is_dir() && !path.exists()).then(|| path.to_path_buf())
}

pub(super) fn write_whole(destination: &Path, bytes: &[u8]) -> std::io::Result<()> {
    let mut partial = destination.as_os_str().to_owned();
    partial.push(".partial");
    let partial = PathBuf::from(partial);
    let written = fs::write(&partial, bytes).and_then(|()| fs::rename(&partial, destination));
    if written.is_err() {
        let _ = fs::remove_file(&partial);
    }
    written
}

pub struct ExportImages {
    pub document_id: String,
    pub page_ids: Option<Vec<String>>,
    pub format: String,
    pub folder: String,
    pub base_name: String,
    pub job: JobContext,
}

impl Command for ExportImages {
    const NAME: &'static str = "scan.page.export_images";
    type Output = Outcome<Vec<String>>;
}

#[derive(Clone, Copy)]
enum ImageFormat {
    Jpeg,
    Png,
}

impl ImageFormat {
    fn from_name(name: &str) -> Option<Self> {
        match name {
            "jpeg" => Some(Self::Jpeg),
            "png" => Some(Self::Png),
            _ => None,
        }
    }

    fn extension(self) -> &'static str {
        match self {
            Self::Jpeg => "jpg",
            Self::Png => "png",
        }
    }
}

pub(super) fn export_images(
    context: &ScanContext,
    command: ExportImages,
) -> Result<Outcome<Vec<String>>, CommandError> {
    let Some(format) = ImageFormat::from_name(&command.format) else {
        return Ok(Err(Refusal::UnknownImageFormat));
    };
    let folder = PathBuf::from(&command.folder);
    if !empty_folder(&folder) || !safe_base_name(&command.base_name) {
        return Ok(Err(Refusal::ExportFailed));
    }
    let Some(_work) = context.begin_work::<ExportImages>(&command.document_id)? else {
        return Ok(Err(Refusal::Busy));
    };
    let pages = context.store.command::<ExportImages, _>(|store| {
        let connection = store.connection();
        Ok(match read_document(connection, &command.document_id)? {
            Some(_) => Some(read_pages(connection, &command.document_id)?),
            None => None,
        })
    })?;
    let Some(pages) = pages else {
        return Ok(Err(Refusal::DocumentNotFound));
    };
    let chosen = match chosen_pages(pages, command.page_ids.as_deref()) {
        Ok(chosen) => chosen,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let mut written = Vec::with_capacity(chosen.len());
    let result = write_images(context, &command, format, &folder, &chosen, &mut written)
        .map(|outcome| outcome.and_then(|()| publish(&written)));
    if !matches!(result, Ok(Ok(_))) {
        for (partial, target) in &written {
            let _ = fs::remove_file(partial);
            let _ = fs::remove_file(target);
        }
    }
    result
}

pub(super) fn chosen_pages(pages: Vec<Page>, ids: Option<&[String]>) -> Outcome<Vec<Page>> {
    let Some(ids) = ids else {
        return Ok(pages);
    };
    if ids.is_empty() {
        return Err(Refusal::NoPages);
    }
    let mut chosen = Vec::with_capacity(ids.len());
    for id in ids {
        let Some(page) = pages.iter().find(|page| &page.id == id) else {
            return Err(Refusal::PageNotFound);
        };
        if chosen.iter().any(|kept: &Page| &kept.id == id) {
            return Err(Refusal::PageNotFound);
        }
        chosen.push(page.clone());
    }
    chosen.sort_by_key(|page| page.position);
    Ok(chosen)
}

fn write_images(
    context: &ScanContext,
    command: &ExportImages,
    format: ImageFormat,
    folder: &Path,
    pages: &[Page],
    written: &mut Vec<(PathBuf, PathBuf)>,
) -> Result<Outcome<()>, CommandError> {
    let total = u64::try_from(pages.len()).unwrap_or(u64::MAX);
    let width = pages.len().to_string().len();
    for (done, (index, page)) in (0_u64..).zip(pages.iter().enumerate()) {
        command.job.advance::<ExportImages>(done, Some(total))?;
        let image = match rendered_marked::<ExportImages>(context, page)? {
            Ok(image) => image,
            Err(refusal) => return Ok(Err(refusal)),
        };
        let bytes = match format {
            ImageFormat::Jpeg => encode_jpeg(&image, EXPORT_QUALITY),
            ImageFormat::Png => encode_png(&image),
        }
        .map_err(|e| CommandError::failed::<ExportImages>(e.to_string()))?;
        let name = format!("{} {:0width$}.{}", command.base_name, index + 1, format.extension());
        let target = folder.join(name);
        let mut partial = target.as_os_str().to_owned();
        partial.push(".partial");
        let partial = PathBuf::from(partial);
        if fs::write(&partial, &bytes).is_err() {
            let _ = fs::remove_file(&partial);
            return Ok(Err(Refusal::ExportFailed));
        }
        written.push((partial, target));
    }
    command.job.advance::<ExportImages>(total, Some(total))?;
    Ok(Ok(()))
}

pub(super) fn rendered<C: Command>(context: &ScanContext, page: &Page) -> Result<Outcome<RgbImage>, CommandError> {
    let original = match load_original::<C>(context, &page.id)? {
        Ok((_, original)) => original,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let rendered = match render_whole::<C>(context, page, &original, page.look, page.quarter_turns, page.finish)? {
        Ok(rendered) => rendered,
        Err(refusal) => return Ok(Err(refusal)),
    };
    Ok(Ok(fit_within(&rendered, EXPORT_MAX_SIDE)))
}

pub(super) fn rendered_marked<C: Command>(
    context: &ScanContext,
    page: &Page,
) -> Result<Outcome<RgbImage>, CommandError> {
    let mut image = match rendered::<C>(context, page)? {
        Ok(image) => image,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let marks = context
        .store
        .command::<C, _>(|store| shown_marks(store.connection(), &page.id, page.quarter_turns))?;
    if !marks.is_empty() {
        draw_strokes(&mut image, &marks.strokes);
    }
    Ok(Ok(image))
}

fn publish(written: &[(PathBuf, PathBuf)]) -> Outcome<Vec<String>> {
    for (partial, target) in written {
        if fs::rename(partial, target).is_err() {
            return Err(Refusal::ExportFailed);
        }
    }
    Ok(written
        .iter()
        .map(|(_, target)| target.to_string_lossy().into_owned())
        .collect())
}

pub(super) fn empty_folder(folder: &Path) -> bool {
    folder.is_absolute() && fs::read_dir(folder).is_ok_and(|mut entries| entries.next().is_none())
}

pub(super) fn safe_base_name(name: &str) -> bool {
    !name.trim().is_empty()
        && name.chars().count() <= 80
        && !name.starts_with('.')
        && !name
            .chars()
            .any(|c| matches!(c, '/' | '\\' | ':' | '\0') || c.is_control())
}

fn millimetres_to_points(millimetres: f64) -> f32 {
    (millimetres * 72.0 / 25.4) as f32
}
