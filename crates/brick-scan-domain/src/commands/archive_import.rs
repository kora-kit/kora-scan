use std::collections::{HashMap, HashSet};
use std::fs::File;
use std::io::{Read, Seek};

use brick_engine::sql::{OptionalExtension, params};
use brick_engine::{Command, CommandError, JobContext};
use brick_scan_imaging::{
    Adjustments, EraseStroke, Finish, FlatLine, MAX_IMAGE_BYTES, PageSize, Point, Quad, Retouch, Surface, Trim, decode,
    decode_ink, estimate_surface, straighten, straightened_size,
};
use brick_scan_pdf::{PickedPage, assemble, inspect};
use uuid::Uuid;
use zip::ZipArchive;

use super::archive::{
    ARCHIVE_FORMAT, ARCHIVE_VERSION, CardEntry, DocumentEntry, FolderEntry, Manifest, MarkingEntry, PageEntry,
    SOURCE_PDF,
};
use super::card::{Card, CardBack};
use super::carry::{keep_all, place_on_document};
use super::combine::{Built, store_all};
use super::context::ScanContext;
use super::document::{Document, DocumentKind, MAX_PAGES, NewPage, document_title};
use super::files::{ORIGINAL_IMAGE, insert_unclaimed, remove_files};
use super::flatten::FLATTEN_ENGINE;
use super::folder::{MAX_FOLDER_DEPTH, MAX_FOLDER_NAME_CHARS};
use super::markup::{AddMarking, MAX_MARKINGS, Marking, MarkingKind, checked};
use super::now;
use super::pdf_import::{MAX_PDF_BYTES, MAX_PDF_PAGES, refusal_for, store_pdfs};
use super::refusal::{Outcome, Refusal};
use super::retouch::sound;
use super::rows::{look_from_name, size_from_name};
use super::signature::store_signature;

pub const MAX_ARCHIVE_ENTRIES: usize = 100_000;
const MAX_JSON_BYTES: u64 = 4 * 1024 * 1024;
const MILLIS: i64 = 1000;

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ArchiveInfo {
    pub version: u32,
    pub writer: String,
    pub created: i64,
    pub folders: u32,
    pub documents: u32,
    pub pages: u32,
    pub signatures: u32,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RefusedItem {
    pub item: String,
    pub code: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ImportReport {
    pub folders_created: u32,
    pub documents: u32,
    pub pages: u32,
    pub signatures: u32,
    pub refused: Vec<RefusedItem>,
    pub cancelled: bool,
}

pub struct InspectArchive {
    pub path: String,
}

impl Command for InspectArchive {
    const NAME: &'static str = "scan.data.inspect";
    type Output = Outcome<ArchiveInfo>;
}

pub struct ImportArchive {
    pub path: String,
    pub job: JobContext,
}

impl Command for ImportArchive {
    const NAME: &'static str = "scan.data.import";
    type Output = Outcome<ImportReport>;
}

type Zip = ZipArchive<File>;
type ReadPages = Vec<(NewPage, (u32, u32))>;

struct Progress<'a> {
    job: &'a JobContext,
    done: u64,
    total: u64,
}

impl Progress<'_> {
    fn step(&self) -> Result<(), CommandError> {
        self.job.advance::<ImportArchive>(self.done, Some(self.total))
    }
}

pub(super) fn inspect_archive(command: &InspectArchive) -> Outcome<ArchiveInfo> {
    let (_, manifest) = open_checked(&command.path)?;
    Ok(ArchiveInfo {
        version: manifest.version,
        writer: manifest.writer,
        created: manifest.created,
        folders: manifest.counts.folders,
        documents: manifest.counts.documents,
        pages: manifest.counts.pages,
        signatures: manifest.counts.signatures,
    })
}

pub(super) fn import_archive(
    context: &ScanContext,
    command: ImportArchive,
) -> Result<Outcome<ImportReport>, CommandError> {
    let (mut zip, manifest) = match open_checked(&command.path) {
        Ok(opened) => opened,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let mut report = ImportReport {
        folders_created: 0,
        documents: 0,
        pages: 0,
        signatures: 0,
        refused: Vec::new(),
        cancelled: false,
    };
    let folders = map_folders(context, &manifest, &mut report)?;
    let total = u64::from(manifest.counts.pages) + u64::try_from(manifest.signatures.len()).unwrap_or(u64::MAX);
    let mut progress = Progress {
        job: &command.job,
        done: 0,
        total,
    };
    for id in &manifest.documents {
        if cancelled(progress.step(), &mut report)? {
            return Ok(Ok(report));
        }
        let outcome = import_document(context, &mut zip, id, &folders, &mut progress);
        match outcome {
            Ok(Ok(pages)) => {
                report.documents += 1;
                report.pages += pages;
            }
            Ok(Err(refusal)) => report.refused.push(refused(&format!("documents/{id}"), refusal)),
            Err(CommandError::Cancelled(_)) => {
                report.cancelled = true;
                return Ok(Ok(report));
            }
            Err(error) => return Err(error),
        }
    }
    for id in &manifest.signatures {
        if cancelled(progress.step(), &mut report)? {
            return Ok(Ok(report));
        }
        match import_signature(context, &mut zip, id)? {
            Ok(()) => report.signatures += 1,
            Err(refusal) => report.refused.push(refused(&format!("signatures/{id}"), refusal)),
        }
        progress.done += 1;
    }
    command.job.advance::<ImportArchive>(total, Some(total))?;
    Ok(Ok(report))
}

fn cancelled(step: Result<(), CommandError>, report: &mut ImportReport) -> Result<bool, CommandError> {
    match step {
        Ok(()) => Ok(false),
        Err(CommandError::Cancelled(_)) => {
            report.cancelled = true;
            Ok(true)
        }
        Err(error) => Err(error),
    }
}

fn refused(item: &str, refusal: Refusal) -> RefusedItem {
    RefusedItem {
        item: item.to_owned(),
        code: refusal.code().to_owned(),
    }
}

fn open_checked(path: &str) -> Outcome<(Zip, Manifest)> {
    let file = File::open(path).map_err(|_| Refusal::ArchiveDamaged)?;
    let mut zip = ZipArchive::new(file).map_err(|_| Refusal::ArchiveNotRecognised)?;
    if zip.is_empty() || zip.len() > MAX_ARCHIVE_ENTRIES {
        return Err(Refusal::ArchiveDamaged);
    }
    for index in 0..zip.len() {
        let entry = zip.by_index_raw(index).map_err(|_| Refusal::ArchiveDamaged)?;
        let name = entry.name().map_err(|_| Refusal::ArchiveDamaged)?.into_owned();
        let safe = entry
            .enclosed_name()
            .is_some_and(|enclosed| enclosed.to_str() == Some(name.as_str()))
            && !name.contains('\\')
            && !name.split('/').any(|part| part == ".." || part == ".")
            && !entry.is_symlink()
            && matches!(
                entry.compression(),
                zip::CompressionMethod::Stored | zip::CompressionMethod::Deflated
            );
        if !safe || (index == 0 && name != "manifest.json") {
            return Err(Refusal::ArchiveDamaged);
        }
    }
    let bytes = read_entry(&mut zip, "manifest.json", MAX_JSON_BYTES)?;
    let value: serde_json::Value = serde_json::from_slice(&bytes).map_err(|_| Refusal::ArchiveNotRecognised)?;
    if value.get("format").and_then(serde_json::Value::as_str) != Some(ARCHIVE_FORMAT) {
        return Err(Refusal::ArchiveNotRecognised);
    }
    let version = value.get("version").and_then(serde_json::Value::as_u64);
    if version.is_none_or(|v| v > u64::from(ARCHIVE_VERSION)) {
        return Err(Refusal::ArchiveTooNew);
    }
    let manifest: Manifest = serde_json::from_value(value).map_err(|_| Refusal::ArchiveDamaged)?;
    Ok((zip, manifest))
}

fn read_entry<R: Read + Seek>(zip: &mut ZipArchive<R>, name: &str, limit: u64) -> Outcome<Vec<u8>> {
    let entry = zip.by_name(name).map_err(|_| Refusal::ArchiveDamaged)?;
    if entry.size() > limit {
        return Err(Refusal::ArchiveDamaged);
    }
    let mut bytes = Vec::new();
    entry
        .take(limit + 1)
        .read_to_end(&mut bytes)
        .map_err(|_| Refusal::ArchiveDamaged)?;
    if u64::try_from(bytes.len()).unwrap_or(u64::MAX) > limit {
        return Err(Refusal::ArchiveDamaged);
    }
    Ok(bytes)
}

fn map_folders(
    context: &ScanContext,
    manifest: &Manifest,
    report: &mut ImportReport,
) -> Result<HashMap<String, String>, CommandError> {
    let mut mapped: HashMap<String, (String, u32)> = HashMap::new();
    let known: HashSet<&str> = manifest.folders.iter().map(|f| f.id.as_str()).collect();
    let mut pending: Vec<&FolderEntry> = Vec::new();
    for folder in &manifest.folders {
        let name = folder.name.trim();
        if name.is_empty() || name.chars().count() > MAX_FOLDER_NAME_CHARS {
            report
                .refused
                .push(refused(&format!("folders/{}", folder.id), Refusal::InvalidTitle));
        } else {
            pending.push(folder);
        }
    }
    let mut stuck = false;
    while !pending.is_empty() {
        let (ready, waiting): (Vec<&FolderEntry>, Vec<&FolderEntry>) = pending.into_iter().partition(|f| {
            stuck
                || f.parent_id
                    .as_deref()
                    .is_none_or(|p| !known.contains(p) || mapped.contains_key(p))
        });
        stuck = ready.is_empty();
        pending = waiting;
        for folder in ready {
            let parent = folder
                .parent_id
                .as_ref()
                .and_then(|p| mapped.get(p).cloned())
                .filter(|(_, depth)| *depth < MAX_FOLDER_DEPTH);
            let (parent_id, depth) = match parent {
                Some((id, depth)) => (Some(id), depth.saturating_add(1)),
                None => (None, 1),
            };
            let (id, created) = place_folder(context, folder.name.trim(), parent_id.as_deref())?;
            report.folders_created += u32::from(created);
            mapped.insert(folder.id.clone(), (id, depth));
        }
    }
    Ok(mapped.into_iter().map(|(from, (to, _))| (from, to)).collect())
}

fn place_folder(context: &ScanContext, name: &str, parent_id: Option<&str>) -> Result<(String, bool), CommandError> {
    context.store.command::<ImportArchive, _>(|store| {
        let connection = store.connection();
        let existing: Option<String> = connection
            .query_row(
                "SELECT id FROM scan_folders WHERE ifnull(parent_id, '') = ifnull(?2, '') AND name = ?1 COLLATE NOCASE;",
                params![name, parent_id],
                |row| row.get(0),
            )
            .optional()?;
        if let Some(id) = existing {
            return Ok((id, false));
        }
        let id = Uuid::now_v7().to_string();
        connection.execute(
            "INSERT INTO scan_folders (id, name, created_at, parent_id) VALUES (?1, ?2, ?3, ?4);",
            params![id, name, now(), parent_id],
        )?;
        Ok((id, true))
    })
}

fn import_document(
    context: &ScanContext,
    zip: &mut Zip,
    id: &str,
    folders: &HashMap<String, String>,
    progress: &mut Progress<'_>,
) -> Result<Outcome<u32>, CommandError> {
    let base = format!("documents/{id}");
    let entry: DocumentEntry = match read_entry(zip, &format!("{base}/document.json"), MAX_JSON_BYTES)
        .and_then(|bytes| serde_json::from_slice(&bytes).map_err(|_| Refusal::ArchiveDamaged))
    {
        Ok(entry) => entry,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let Some(title) = document_title(&entry.title) else {
        return Ok(Err(Refusal::InvalidTitle));
    };
    let folder_id = entry.folder_id.as_ref().and_then(|f| folders.get(f).cloned());
    match entry.kind.as_str() {
        "scanned" => {}
        "imported_pdf" => return import_pdf_document(context, zip, &base, &entry, folder_id, title, progress),
        _ => return Ok(Err(Refusal::UnsupportedArchiveItem)),
    }
    if entry.pages.is_empty() || entry.pages.len() > MAX_PAGES {
        return Ok(Err(Refusal::TooManyPages));
    }
    let Some(markings) = page_markings(&entry.pages) else {
        return Ok(Err(Refusal::ArchiveDamaged));
    };
    let mut copied = Vec::new();
    let result = import_pages(context, zip, &base, &entry.pages, progress, &mut copied);
    let pages = match result {
        Ok(Ok(pages)) => pages,
        other => {
            remove_files(context, &copied)?;
            return other.map(|outcome| outcome.map(|_| 0));
        }
    };
    let count = u32::try_from(pages.len()).unwrap_or(u32::MAX);
    let time = now();
    let created = if entry.created > 0 {
        entry.created / MILLIS
    } else {
        time
    };
    let built = Built {
        document: Document {
            id: Uuid::now_v7().to_string(),
            folder_id,
            title,
            kind: DocumentKind::Scanned,
            page_count: count,
            created_at: created,
            changed_at: time,
            pinned_at: entry.pinned.map(|at| at / MILLIS),
            title_is_default: entry.default_title,
        },
        pages,
        from: Vec::new(),
    };
    let stored = store_all::<ImportArchive>(context, std::slice::from_ref(&built), &keep_all);
    if !matches!(stored, Ok(Ok(()))) {
        remove_files(context, &copied)?;
    }
    if matches!(stored, Ok(Ok(()))) {
        place_on_document::<ImportArchive>(context, &built.document.id, &markings)?;
    }
    Ok(stored?.map(|()| count))
}

fn import_pages(
    context: &ScanContext,
    zip: &mut Zip,
    base: &str,
    entries: &[PageEntry],
    progress: &mut Progress<'_>,
    copied: &mut Vec<String>,
) -> Result<Outcome<ReadPages>, CommandError> {
    let mut pages = Vec::with_capacity(entries.len());
    for entry in entries {
        progress.step()?;
        let (bytes, (width, height), corners) = match page_image(zip, base, &entry.file, entry.corners)? {
            Ok(read) => read,
            Err(refusal) => return Ok(Err(refusal)),
        };
        let Some(look) = look_from_name(&entry.look) else {
            return Ok(Err(Refusal::ArchiveDamaged));
        };
        let page_size = match entry.page_size.as_deref().map(size_from_name) {
            None => None,
            Some(Some(size)) => Some(size),
            Some(None) => return Ok(Err(Refusal::ArchiveDamaged)),
        };
        let card = match &entry.card {
            None => None,
            Some(card) => match import_card(context, zip, base, card, copied)? {
                Ok(card) => Some(card),
                Err(refusal) => return Ok(Err(refusal)),
            },
        };
        let erase: Vec<EraseStroke> = entry
            .erase
            .iter()
            .map(|stroke| EraseStroke {
                width: stroke.width,
                points: stroke.points.iter().map(|[x, y]| (*x, *y)).collect(),
            })
            .collect();
        if entry.card.is_some() && !erase.is_empty() || !sound(&erase) {
            return Ok(Err(Refusal::ArchiveDamaged));
        }
        let surface = match &entry.flatten {
            None => None,
            Some(_) if entry.card.is_some() => return Ok(Err(Refusal::ArchiveDamaged)),
            Some(flatten) if flatten.engine == FLATTEN_ENGINE => {
                let surface = Surface {
                    lines: flatten
                        .lines
                        .iter()
                        .map(|[level, slope, bow, twist]| FlatLine {
                            level: *level,
                            slope: *slope,
                            bow: *bow,
                            twist: *twist,
                        })
                        .collect(),
                };
                if !surface.sound() {
                    return Ok(Err(Refusal::ArchiveDamaged));
                }
                Some(surface)
            }
            Some(_) => decode(&bytes)
                .ok()
                .and_then(|original| straighten(&original, corners.as_ref()).ok())
                .and_then(|straight| estimate_surface(&straight)),
        };
        let Some(finish) = imported_finish(entry, (width, height), corners.as_ref()) else {
            return Ok(Err(Refusal::ArchiveDamaged));
        };
        let file_id = store_original(context, &bytes, copied)?;
        pages.push((
            NewPage {
                file_id,
                corners,
                look,
                quarter_turns: entry.quarter_turns % 4,
                page_size,
                card,
                retouch: Retouch { surface, erase },
                finish,
            },
            (width, height),
        ));
        progress.done += 1;
    }
    Ok(Ok(pages))
}

fn imported_finish(entry: &PageEntry, (width, height): (u32, u32), corners: Option<&Quad>) -> Option<Finish> {
    let adjustments = Adjustments::new(i32::from(entry.brightness), i32::from(entry.contrast))?;
    let trim = match entry.trim {
        None => None,
        Some(_) if entry.card.is_some() || entry.source_page.is_some() => return None,
        Some([x, y, width_share, height_share]) => {
            let trim = Trim {
                x,
                y,
                width: width_share,
                height: height_share,
            };
            let (straight_width, straight_height) = straightened_size(width, height, corners);
            trim.validate(straight_width, straight_height).ok()?;
            Some(trim)
        }
    };
    Some(Finish { adjustments, trim })
}

type PageImage = (Vec<u8>, (u32, u32), Option<Quad>);

fn page_image(
    zip: &mut Zip,
    base: &str,
    file: &str,
    corners: Option<[[f64; 2]; 4]>,
) -> Result<Outcome<PageImage>, CommandError> {
    if !file.starts_with("pages/") || file.contains("..") {
        return Ok(Err(Refusal::ArchiveDamaged));
    }
    let bytes = match read_entry(zip, &format!("{base}/{file}"), MAX_IMAGE_BYTES) {
        Ok(bytes) => bytes,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let Ok(image) = decode(&bytes) else {
        return Ok(Err(Refusal::DamagedImage));
    };
    let size = (image.width(), image.height());
    let corners = corners.map(quad);
    if corners.as_ref().is_some_and(|c| c.validate(size.0, size.1).is_err()) {
        return Ok(Err(Refusal::InvalidCorners));
    }
    Ok(Ok((bytes, size, corners)))
}

fn store_original(context: &ScanContext, bytes: &[u8], copied: &mut Vec<String>) -> Result<String, CommandError> {
    let file_id = Uuid::now_v7().to_string();
    let seal = context
        .files
        .write_bytes(&file_id, bytes)
        .map_err(|e| CommandError::failed::<ImportArchive>(e.to_string()))?;
    copied.push(file_id.clone());
    context.store.command::<ImportArchive, _>(|store| {
        insert_unclaimed(store.connection(), &file_id, ORIGINAL_IMAGE, &seal, now())
    })?;
    Ok(file_id)
}

fn import_card(
    context: &ScanContext,
    zip: &mut Zip,
    base: &str,
    entry: &CardEntry,
    copied: &mut Vec<String>,
) -> Result<Outcome<Card>, CommandError> {
    let paper = match size_from_name(&entry.paper) {
        Some(paper @ (PageSize::A4 | PageSize::Letter)) => paper,
        _ => return Ok(Err(Refusal::ArchiveDamaged)),
    };
    let back = match &entry.back {
        None => None,
        Some(back) => {
            let (bytes, (width, height), corners) = match page_image(zip, base, &back.file, back.corners)? {
                Ok(read) => read,
                Err(refusal) => return Ok(Err(refusal)),
            };
            Some(CardBack {
                file_id: store_original(context, &bytes, copied)?,
                width,
                height,
                corners,
            })
        }
    };
    Ok(Ok(Card { paper, back }))
}

fn quad(corners: [[f64; 2]; 4]) -> Quad {
    let [tl, tr, br, bl] = corners.map(|[x, y]| Point::new(x, y));
    Quad {
        top_left: tl,
        top_right: tr,
        bottom_right: br,
        bottom_left: bl,
    }
}

fn import_signature(context: &ScanContext, zip: &mut Zip, id: &str) -> Result<Outcome<()>, CommandError> {
    let bytes = match read_entry(zip, &format!("signatures/{id}.png"), MAX_IMAGE_BYTES) {
        Ok(bytes) => bytes,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let Ok(ink) = decode_ink(&bytes) else {
        return Ok(Err(Refusal::DamagedImage));
    };
    store_signature::<ImportArchive>(context, &bytes, ink.width(), ink.height())?;
    Ok(Ok(()))
}

fn import_pdf_document(
    context: &ScanContext,
    zip: &mut Zip,
    base: &str,
    entry: &DocumentEntry,
    folder_id: Option<String>,
    title: String,
    progress: &mut Progress<'_>,
) -> Result<Outcome<u32>, CommandError> {
    progress.step()?;
    if entry.pages.is_empty() || entry.pages.len() > MAX_PDF_PAGES {
        return Ok(Err(Refusal::PdfTooManyPages));
    }
    let Some(markings) = page_markings(&entry.pages) else {
        return Ok(Err(Refusal::ArchiveDamaged));
    };
    let mut picks = Vec::with_capacity(entry.pages.len());
    for page in &entry.pages {
        let Some(index) = page.source_page.filter(|_| page.file == SOURCE_PDF) else {
            return Ok(Err(Refusal::UnsupportedArchiveItem));
        };
        picks.push(PickedPage {
            source: 0,
            index: usize::try_from(index).unwrap_or(usize::MAX),
            quarter_turns: page.quarter_turns % 4,
        });
    }
    let source = match read_entry(zip, &format!("{base}/{SOURCE_PDF}"), MAX_PDF_BYTES) {
        Ok(source) => source,
        Err(refusal) => return Ok(Err(refusal)),
    };
    if let Err(error) = inspect(&source, MAX_PDF_PAGES) {
        return Ok(Err(refusal_for(error)));
    }
    let bytes = match assemble(&[&source], &picks) {
        Ok(bytes) => bytes,
        Err(error) => return Ok(Err(refusal_for(error))),
    };
    let count = u32::try_from(picks.len()).unwrap_or(u32::MAX);
    let stored = store_pdfs::<ImportArchive>(context, vec![(folder_id, title, bytes)])?;
    progress.done += u64::from(count);
    if let Ok(documents) = &stored {
        for document in documents {
            place_on_document::<ImportArchive>(context, &document.id, &markings)?;
            keep_marks(context, &document.id, entry)?;
        }
    }
    Ok(stored.map(|_| count))
}

fn keep_marks(context: &ScanContext, document_id: &str, entry: &DocumentEntry) -> Result<(), CommandError> {
    context.store.command::<ImportArchive, _>(|store| {
        store.connection().execute(
            "UPDATE scan_documents SET pinned_at = ?2, title_is_default = ?3 WHERE id = ?1;",
            params![document_id, entry.pinned.map(|at| at / MILLIS), entry.default_title],
        )?;
        Ok(())
    })
}

fn page_markings(pages: &[PageEntry]) -> Option<Vec<Vec<Marking>>> {
    pages
        .iter()
        .map(|page| {
            if page.markings.len() > MAX_MARKINGS {
                return None;
            }
            page.markings.iter().map(marking_from).collect()
        })
        .collect()
}

fn marking_from(entry: &MarkingEntry) -> Option<Marking> {
    let point = |[x, y]: &[f64; 2]| Point { x: *x, y: *y };
    let proposed = AddMarking {
        page_id: String::new(),
        kind: MarkingKind::from_name(&entry.kind)?,
        colour: entry.colour.clone(),
        width: entry.width,
        points: entry.points.iter().map(point).collect(),
        at: entry.at.as_ref().map(point),
        note: entry.note.clone(),
    };
    let note = checked(&proposed).ok()?;
    Some(Marking {
        id: String::new(),
        page_id: String::new(),
        kind: proposed.kind,
        colour: proposed.colour,
        width: proposed.width,
        points: proposed.points,
        at: proposed.at,
        note,
    })
}
