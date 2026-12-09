use std::fs::{self, File};
use std::io::Write;
use std::path::{Path, PathBuf};

use brick_engine::files::FileKey;
use brick_engine::sql::{Connection, params};
use brick_engine::{Command, CommandError, JobContext, StorageError};
use brick_scan_imaging::Quad;
use serde::{Deserialize, Serialize};
use zip::ZipWriter;
use zip::write::SimpleFileOptions;

use super::carry::shown_on;
use super::combine::original_of;
use super::context::ScanContext;
use super::document::{Document, DocumentKind, Page, read_document, read_pages};
use super::export::{PRODUCER, pdf_bytes, writable_destination};
use super::flatten::FLATTEN_ENGINE;
use super::folder::{Folder, all_folders};
use super::pdf_import::source_pdf;
use super::refusal::{Outcome, Refusal};
use super::retouch::stored_retouch;
use super::rows::{look_name, size_name};
use super::signature::{Signature, list_signatures};
use crate::pdf::Paper;

pub const ARCHIVE_FORMAT: &str = "brick-scan-archive";
pub(super) const SOURCE_PDF: &str = "source.pdf";
pub const ARCHIVE_VERSION: u32 = 1;
const MILLIS: i64 = 1000;

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ArchiveScope {
    Everything,
    Folders { ids: Vec<String>, unfiled: bool },
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ArchiveSummary {
    pub path: String,
    pub folders: u32,
    pub documents: u32,
    pub pages: u32,
    pub signatures: u32,
    pub byte_size: u64,
}

pub struct ExportArchive {
    pub scope: ArchiveScope,
    pub destination: String,
    pub job: JobContext,
}

impl Command for ExportArchive {
    const NAME: &'static str = "scan.data.export";
    type Output = Outcome<ArchiveSummary>;
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub(super) struct Manifest {
    pub(super) format: String,
    pub(super) version: u32,
    pub(super) writer: String,
    pub(super) created: i64,
    pub(super) counts: Counts,
    pub(super) folders: Vec<FolderEntry>,
    pub(super) documents: Vec<String>,
    pub(super) signatures: Vec<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
pub(super) struct Counts {
    pub(super) folders: u32,
    pub(super) documents: u32,
    pub(super) pages: u32,
    pub(super) signatures: u32,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub(super) struct FolderEntry {
    pub(super) id: String,
    pub(super) name: String,
    #[serde(default)]
    pub(super) parent_id: Option<String>,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub(super) struct DocumentEntry {
    pub(super) id: String,
    pub(super) folder_id: Option<String>,
    pub(super) title: String,
    pub(super) kind: String,
    pub(super) created: i64,
    pub(super) changed: i64,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub(super) pinned: Option<i64>,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    pub(super) default_title: bool,
    pub(super) pages: Vec<PageEntry>,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub(super) struct PageEntry {
    pub(super) id: String,
    pub(super) file: String,
    pub(super) corners: Option<[[f64; 2]; 4]>,
    pub(super) look: String,
    pub(super) quarter_turns: u8,
    pub(super) source_page: Option<u32>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub(super) page_size: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub(super) card: Option<CardEntry>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub(super) markings: Vec<MarkingEntry>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub(super) erase: Vec<EraseEntry>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub(super) flatten: Option<FlattenEntry>,
    #[serde(default, skip_serializing_if = "is_zero")]
    pub(super) brightness: i8,
    #[serde(default, skip_serializing_if = "is_zero")]
    pub(super) contrast: i8,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub(super) trim: Option<[f64; 4]>,
}

fn is_zero(value: &i8) -> bool {
    *value == 0
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub(super) struct FlattenEntry {
    pub(super) engine: String,
    pub(super) lines: Vec<[f64; 4]>,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub(super) struct EraseEntry {
    pub(super) width: f64,
    pub(super) points: Vec<[f64; 2]>,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub(super) struct MarkingEntry {
    pub(super) kind: String,
    pub(super) colour: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub(super) width: Option<f64>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub(super) points: Vec<[f64; 2]>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub(super) at: Option<[f64; 2]>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub(super) note: Option<String>,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub(super) struct CardEntry {
    pub(super) paper: String,
    pub(super) back: Option<CardBackEntry>,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub(super) struct CardBackEntry {
    pub(super) file: String,
    pub(super) corners: Option<[[f64; 2]; 4]>,
}

struct Selection {
    folders: Vec<Folder>,
    documents: Vec<(Document, Vec<Page>)>,
    signatures: Vec<Signature>,
}

pub(super) fn export_archive(
    context: &ScanContext,
    command: ExportArchive,
) -> Result<Outcome<ArchiveSummary>, CommandError> {
    let Some(destination) = writable_destination(&command.destination) else {
        return Ok(Err(Refusal::ExportFailed));
    };
    let selection = match select(context, &command.scope)? {
        Ok(selection) => selection,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let mut partial = destination.as_os_str().to_owned();
    partial.push(".partial");
    let partial = PathBuf::from(partial);
    let written = write_archive(context, &selection, &partial, &command.job);
    let finished = match written {
        Ok(Ok(())) => match fs::rename(&partial, &destination) {
            Ok(()) => Ok(Ok(())),
            Err(_) => Ok(Err(Refusal::ExportFailed)),
        },
        other => other,
    };
    if !matches!(finished, Ok(Ok(()))) {
        let _ = fs::remove_file(&partial);
    }
    finished?
        .map(|()| summary(&destination, &selection))
        .map_or_else(|r| Ok(Err(r)), |s| Ok(Ok(s)))
}

fn summary(destination: &Path, selection: &Selection) -> ArchiveSummary {
    let counts = counts(selection);
    ArchiveSummary {
        path: destination.to_string_lossy().into_owned(),
        folders: counts.folders,
        documents: counts.documents,
        pages: counts.pages,
        signatures: counts.signatures,
        byte_size: fs::metadata(destination).map_or(0, |m| m.len()),
    }
}

fn counts(selection: &Selection) -> Counts {
    let count = |n: usize| u32::try_from(n).unwrap_or(u32::MAX);
    Counts {
        folders: count(selection.folders.len()),
        documents: count(selection.documents.len()),
        pages: count(selection.documents.iter().map(|(_, pages)| pages.len()).sum()),
        signatures: count(selection.signatures.len()),
    }
}

fn select(context: &ScanContext, scope: &ArchiveScope) -> Result<Outcome<Selection>, CommandError> {
    let every_folder = all_folders(&context.store)?;
    let folders: Vec<Folder> = match scope {
        ArchiveScope::Everything => every_folder,
        ArchiveScope::Folders { ids, .. } => {
            if ids.iter().any(|id| !every_folder.iter().any(|f| &f.id == id)) {
                return Ok(Err(Refusal::FolderNotFound));
            }
            every_folder.into_iter().filter(|f| ids.contains(&f.id)).collect()
        }
    };
    let unfiled = match scope {
        ArchiveScope::Everything => true,
        ArchiveScope::Folders { unfiled, .. } => *unfiled,
    };
    let documents = context.store.command::<ExportArchive, _>(|store| {
        let connection = store.connection();
        let mut chosen = Vec::new();
        for id in document_ids(connection)? {
            let Some(document) = read_document(connection, &id)? else {
                continue;
            };
            let wanted = match &document.folder_id {
                Some(folder) => folders.iter().any(|f| &f.id == folder),
                None => unfiled,
            };
            if wanted {
                let pages = read_pages(connection, &id)?;
                chosen.push((document, pages));
            }
        }
        Ok(chosen)
    })?;
    let signatures = match list_signatures(context)? {
        Ok(signatures) => signatures,
        Err(refusal) => return Ok(Err(refusal)),
    };
    Ok(Ok(Selection {
        folders,
        documents,
        signatures,
    }))
}

fn document_ids(connection: &Connection) -> Result<Vec<String>, StorageError> {
    let mut statement =
        connection.prepare("SELECT id FROM scan_documents WHERE deleted_at IS NULL ORDER BY created_at, id;")?;
    let ids = statement
        .query_map([], |row| row.get(0))?
        .collect::<Result<Vec<_>, _>>()?;
    Ok(ids)
}

fn write_archive(
    context: &ScanContext,
    selection: &Selection,
    path: &Path,
    job: &JobContext,
) -> Result<Outcome<()>, CommandError> {
    let fail = |e: &dyn std::fmt::Display| CommandError::failed::<ExportArchive>(e.to_string());
    let Ok(file) = File::create_new(path) else {
        return Ok(Err(Refusal::ExportFailed));
    };
    let mut zip = ZipWriter::new(file);
    let text = SimpleFileOptions::default().compression_method(zip::CompressionMethod::Deflated);
    let stored = SimpleFileOptions::default().compression_method(zip::CompressionMethod::Stored);
    let manifest = Manifest {
        format: ARCHIVE_FORMAT.to_owned(),
        version: ARCHIVE_VERSION,
        writer: PRODUCER.to_owned(),
        created: super::now().saturating_mul(MILLIS),
        counts: counts(selection),
        folders: selection
            .folders
            .iter()
            .map(|f| FolderEntry {
                id: f.id.clone(),
                name: f.name.clone(),
                parent_id: f.parent_id.clone(),
            })
            .collect(),
        documents: selection.documents.iter().map(|(d, _)| d.id.clone()).collect(),
        signatures: selection.signatures.iter().map(|s| s.id.clone()).collect(),
    };
    let json = serde_json::to_vec_pretty(&manifest).map_err(|e| fail(&e))?;
    if put(&mut zip, "manifest.json", text, &json).is_err() {
        return Ok(Err(Refusal::ExportFailed));
    }
    let total = u64::from(manifest.counts.pages) * 2 + u64::from(manifest.counts.signatures);
    let mut done = 0_u64;
    for (document, pages) in &selection.documents {
        let base = format!("documents/{}", document.id);
        let mut entries = Vec::with_capacity(pages.len());
        let source = if pages.iter().any(|page| page.source_page.is_some()) {
            let source = match source_pdf::<ExportArchive>(context, &document.id)? {
                Ok(source) => source,
                Err(refusal) => return Ok(Err(refusal)),
            };
            if put(&mut zip, &format!("{base}/{SOURCE_PDF}"), stored, &source).is_err() {
                return Ok(Err(Refusal::ExportFailed));
            }
            true
        } else {
            false
        };
        for page in pages {
            job.advance::<ExportArchive>(done, Some(total))?;
            if source && page.source_page.is_some() {
                let mut entry = page_entry(page, SOURCE_PDF.to_owned());
                entry.markings = marking_entries(context, page)?;
                entries.push(entry);
                done += 1;
                continue;
            }
            let Some(bytes) = original_bytes(context, &page.id)? else {
                return Ok(Err(Refusal::ImageNotFound));
            };
            let file = format!("pages/{}-{}.{}", page.position, page.id, extension(&bytes));
            if put(&mut zip, &format!("{base}/{file}"), stored, &bytes).is_err() {
                return Ok(Err(Refusal::ExportFailed));
            }
            let mut entry = page_entry(page, file);
            entry.markings = marking_entries(context, page)?;
            (entry.erase, entry.flatten) = retouch_entries(context, page)?;
            if let Some(card) = &page.card {
                let back = match &card.back {
                    None => None,
                    Some(back) => {
                        let Some(bytes) = file_bytes(context, &back.file_id)? else {
                            return Ok(Err(Refusal::ImageNotFound));
                        };
                        let file = format!("pages/{}-{}-back.{}", page.position, page.id, extension(&bytes));
                        if put(&mut zip, &format!("{base}/{file}"), stored, &bytes).is_err() {
                            return Ok(Err(Refusal::ExportFailed));
                        }
                        Some(CardBackEntry {
                            file,
                            corners: back.corners.as_ref().map(corner_array),
                        })
                    }
                };
                entry.card = Some(CardEntry {
                    paper: size_name(card.paper).to_owned(),
                    back,
                });
            }
            entries.push(entry);
            done += 1;
        }
        let entry = document_entry(document, entries);
        let json = serde_json::to_vec_pretty(&entry).map_err(|e| fail(&e))?;
        if put(&mut zip, &format!("{base}/document.json"), text, &json).is_err() {
            return Ok(Err(Refusal::ExportFailed));
        }
        let pdf = match pdf_bytes::<ExportArchive>(context, document, pages, Paper::FitImage, |step| {
            job.advance::<ExportArchive>(done + step, Some(total))
        })? {
            Ok(pdf) => pdf,
            Err(refusal) => return Ok(Err(refusal)),
        };
        done += u64::try_from(pages.len()).unwrap_or(u64::MAX);
        if put(&mut zip, &format!("{base}/export.pdf"), stored, &pdf).is_err() {
            return Ok(Err(Refusal::ExportFailed));
        }
    }
    for signature in &selection.signatures {
        job.advance::<ExportArchive>(done, Some(total))?;
        let Some(bytes) = signature_bytes(context, &signature.id)? else {
            return Ok(Err(Refusal::SignatureNotFound));
        };
        if put(&mut zip, &format!("signatures/{}.png", signature.id), stored, &bytes).is_err() {
            return Ok(Err(Refusal::ExportFailed));
        }
        done += 1;
    }
    job.advance::<ExportArchive>(total, Some(total))?;
    match zip.finish() {
        Ok(file) if file.sync_all().is_ok() => Ok(Ok(())),
        _ => Ok(Err(Refusal::ExportFailed)),
    }
}

fn put(zip: &mut ZipWriter<File>, name: &str, options: SimpleFileOptions, bytes: &[u8]) -> Result<(), ()> {
    zip.start_file(name, options).map_err(|_| ())?;
    zip.write_all(bytes).map_err(|_| ())
}

fn extension(bytes: &[u8]) -> &'static str {
    if bytes.starts_with(&[0x89, b'P', b'N', b'G']) {
        "png"
    } else {
        "jpg"
    }
}

fn page_entry(page: &Page, file: String) -> PageEntry {
    PageEntry {
        id: page.id.clone(),
        file,
        corners: page.corners.as_ref().map(corner_array),
        look: look_name(page.look).to_owned(),
        quarter_turns: page.quarter_turns,
        source_page: page.source_page,
        page_size: page.page_size.map(|size| size_name(size).to_owned()),
        card: None,
        markings: Vec::new(),
        erase: Vec::new(),
        flatten: None,
        brightness: page.finish.adjustments.brightness,
        contrast: page.finish.adjustments.contrast,
        trim: page.finish.trim.map(|trim| [trim.x, trim.y, trim.width, trim.height]),
    }
}

fn retouch_entries(
    context: &ScanContext,
    page: &Page,
) -> Result<(Vec<EraseEntry>, Option<FlattenEntry>), CommandError> {
    let stored = context
        .store
        .command::<ExportArchive, _>(|store| stored_retouch(store.connection(), &page.id))?;
    let erase = stored
        .erase
        .into_iter()
        .map(|stroke| EraseEntry {
            width: stroke.width,
            points: stroke.points.into_iter().map(|(x, y)| [x, y]).collect(),
        })
        .collect();
    let flatten = stored.surface.map(|surface| FlattenEntry {
        engine: FLATTEN_ENGINE.to_owned(),
        lines: surface
            .lines
            .iter()
            .map(|line| [line.level, line.slope, line.bow, line.twist])
            .collect(),
    });
    Ok((erase, flatten))
}

fn marking_entries(context: &ScanContext, page: &Page) -> Result<Vec<MarkingEntry>, CommandError> {
    let shown = context
        .store
        .command::<ExportArchive, _>(|store| shown_on(store.connection(), page))?;
    Ok(shown
        .into_iter()
        .map(|marking| MarkingEntry {
            kind: marking.kind.name().to_owned(),
            colour: marking.colour,
            width: marking.width,
            points: marking.points.iter().map(|p| [p.x, p.y]).collect(),
            at: marking.at.map(|p| [p.x, p.y]),
            note: marking.note,
        })
        .collect())
}

fn corner_array(quad: &Quad) -> [[f64; 2]; 4] {
    [quad.top_left, quad.top_right, quad.bottom_right, quad.bottom_left].map(|p| [p.x, p.y])
}

fn document_entry(document: &Document, pages: Vec<PageEntry>) -> DocumentEntry {
    DocumentEntry {
        id: document.id.clone(),
        folder_id: document.folder_id.clone(),
        title: document.title.clone(),
        kind: match document.kind {
            DocumentKind::Scanned => "scanned",
            DocumentKind::ImportedPdf => "imported_pdf",
        }
        .to_owned(),
        created: document.created_at.saturating_mul(MILLIS),
        changed: document.changed_at.saturating_mul(MILLIS),
        pinned: document.pinned_at.map(|at| at.saturating_mul(MILLIS)),
        default_title: document.title_is_default,
        pages,
    }
}

fn original_bytes(context: &ScanContext, page_id: &str) -> Result<Option<Vec<u8>>, CommandError> {
    let source = context
        .store
        .command::<ExportArchive, _>(|store| original_of(store.connection(), page_id))?;
    read_sealed(context, source)
}

fn file_bytes(context: &ScanContext, file_id: &str) -> Result<Option<Vec<u8>>, CommandError> {
    let source = context.store.command::<ExportArchive, _>(|store| {
        let mut statement = store
            .connection()
            .prepare("SELECT id, file_key FROM scan_files WHERE id = ?1;")?;
        let mut rows = statement.query_map(params![file_id], |row| Ok((row.get(0)?, row.get(1)?)))?;
        Ok(rows.next().transpose()?)
    })?;
    read_sealed(context, source)
}

fn signature_bytes(context: &ScanContext, id: &str) -> Result<Option<Vec<u8>>, CommandError> {
    let source = context.store.command::<ExportArchive, _>(|store| {
        let mut statement = store.connection().prepare(
            "SELECT f.id, f.file_key FROM scan_signatures s JOIN scan_files f ON f.id = s.drawing_file_id \
             WHERE s.id = ?1;",
        )?;
        let mut rows = statement.query_map(params![id], |row| Ok((row.get(0)?, row.get(1)?)))?;
        Ok(rows.next().transpose()?)
    })?;
    read_sealed(context, source)
}

fn read_sealed(context: &ScanContext, source: Option<(String, Vec<u8>)>) -> Result<Option<Vec<u8>>, CommandError> {
    let Some((file_id, key)) = source else {
        return Ok(None);
    };
    let key = FileKey::from_bytes(&key).map_err(|e| CommandError::failed::<ExportArchive>(e.to_string()))?;
    Ok(context.files.read_to_vec(&file_id, &key).ok())
}
