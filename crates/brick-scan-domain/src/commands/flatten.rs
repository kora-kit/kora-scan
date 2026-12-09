use brick_engine::{Command, CommandError, JobContext};
use brick_scan_imaging::{FlatLine, Retouch, Surface, estimate_surface, straighten};

use super::card::render_with;
use super::context::ScanContext;
use super::document::{Page, read_document, read_pages};
use super::page::{load_original, preview, read_page, touch};
use super::refusal::{Outcome, Refusal};
use super::retouch::{store_surface, stored_retouch};
use super::text::forget_page_text;

pub(super) const FLATTEN_ENGINE: &str = "lines-1";

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum FlattenTarget {
    Page(String),
    Document(String),
}

pub struct Flatten {
    pub target: FlattenTarget,
    pub on: bool,
    pub job: JobContext,
}

impl Command for Flatten {
    const NAME: &'static str = "scan.retouch.flatten";
    type Output = Outcome<FlattenReport>;
}

pub struct PreviewFlatten {
    pub page_id: String,
    pub max_side: u32,
}

impl Command for PreviewFlatten {
    const NAME: &'static str = "scan.retouch.preview_flatten";
    type Output = Outcome<Vec<u8>>;
}

#[derive(Debug, Clone, PartialEq, Eq, Default)]
pub struct FlattenReport {
    pub flattened: Vec<String>,
    pub refused: Vec<String>,
    pub cancelled: bool,
}

pub(super) fn surface_text(surface: &Surface) -> String {
    surface
        .lines
        .iter()
        .map(|line| format!("{},{},{},{}", line.level, line.slope, line.bow, line.twist))
        .collect::<Vec<_>>()
        .join("|")
}

pub(super) fn surface_from(text: &str) -> Option<Surface> {
    let lines = text
        .split('|')
        .map(|part| {
            let values: Vec<f64> = part.split(',').filter_map(|value| value.parse().ok()).collect();
            match values[..] {
                [level, slope, bow, twist] => Some(FlatLine {
                    level,
                    slope,
                    bow,
                    twist,
                }),
                _ => None,
            }
        })
        .collect::<Option<Vec<_>>>()?;
    let surface = Surface { lines };
    surface.sound().then_some(surface)
}

fn fits(page: &Page) -> Outcome<()> {
    if page.source_page.is_some() {
        return Err(Refusal::ImportedPdfPage);
    }
    if page.card.is_some() {
        return Err(Refusal::CardSheet);
    }
    Ok(())
}

fn found<C: Command>(context: &ScanContext, page_id: &str) -> Result<Outcome<Surface>, CommandError> {
    let (page, original) = match load_original::<C>(context, page_id)? {
        Ok(loaded) => loaded,
        Err(refusal) => return Ok(Err(refusal)),
    };
    if let Err(refusal) = fits(&page) {
        return Ok(Err(refusal));
    }
    let Ok(straight) = straighten(&original, page.corners.as_ref()) else {
        return Ok(Err(Refusal::InvalidCorners));
    };
    Ok(estimate_surface(&straight).ok_or(Refusal::CannotFlatten))
}

fn keep<C: Command>(context: &ScanContext, page_id: &str, surface: Option<&Surface>) -> Result<bool, CommandError> {
    context.store.command::<C, _>(|store| {
        store.transaction(|tx| {
            let Some(stored) = read_page(tx, page_id)? else {
                return Ok(false);
            };
            store_surface(tx, page_id, surface)?;
            forget_page_text(tx, page_id)?;
            touch(tx, &stored.document_id)?;
            Ok(true)
        })
    })
}

pub(super) fn refresh_surface<C: Command>(context: &ScanContext, page_id: &str) -> Result<(), CommandError> {
    let surface = found::<C>(context, page_id)?.ok();
    keep::<C>(context, page_id, surface.as_ref())?;
    Ok(())
}

fn set<C: Command>(context: &ScanContext, page_id: &str, on: bool) -> Result<Outcome<()>, CommandError> {
    let surface = if on {
        match found::<C>(context, page_id)? {
            Ok(surface) => Some(surface),
            Err(refusal) => return Ok(Err(refusal)),
        }
    } else {
        None
    };
    Ok(if keep::<C>(context, page_id, surface.as_ref())? {
        Ok(())
    } else {
        Err(Refusal::PageNotFound)
    })
}

pub(super) fn flatten(context: &ScanContext, command: &Flatten) -> Result<Outcome<FlattenReport>, CommandError> {
    let mut report = FlattenReport::default();
    let pages = match &command.target {
        FlattenTarget::Page(page_id) => {
            command.job.step(0, Some(1));
            return Ok(set::<Flatten>(context, page_id, command.on)?.map(|()| {
                command.job.step(1, Some(1));
                report.flattened.push(page_id.clone());
                report
            }));
        }
        FlattenTarget::Document(document_id) => context.store.command::<Flatten, _>(|store| {
            let connection = store.connection();
            Ok(match read_document(connection, document_id)? {
                Some(_) => Some(read_pages(connection, document_id)?),
                None => None,
            })
        })?,
    };
    let Some(pages) = pages else {
        return Ok(Err(Refusal::DocumentNotFound));
    };
    let total = u64::try_from(pages.len()).unwrap_or(u64::MAX);
    for (done, page) in (0u64..).zip(&pages) {
        command.job.step(done, Some(total));
        if command.job.is_cancelled() {
            report.cancelled = true;
            return Ok(Ok(report));
        }
        if page.flattened == command.on && command.on {
            report.flattened.push(page.id.clone());
            continue;
        }
        match set::<Flatten>(context, &page.id, command.on)? {
            Ok(()) => report.flattened.push(page.id.clone()),
            Err(_) => report.refused.push(page.id.clone()),
        }
    }
    command.job.step(total, Some(total));
    Ok(Ok(report))
}

pub(super) fn preview_flatten(
    context: &ScanContext,
    command: &PreviewFlatten,
) -> Result<Outcome<Vec<u8>>, CommandError> {
    let surface = match found::<PreviewFlatten>(context, &command.page_id)? {
        Ok(surface) => surface,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let (page, original) = match load_original::<PreviewFlatten>(context, &command.page_id)? {
        Ok(loaded) => loaded,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let erase = context
        .store
        .command::<PreviewFlatten, _>(|store| stored_retouch(store.connection(), &page.id))?
        .erase;
    let retouch = Retouch {
        surface: Some(surface),
        erase,
    };
    Ok(
        match render_with(&page, &original, page.look, page.quarter_turns, &retouch, &page.finish) {
            Ok(shown) => Ok(preview::<PreviewFlatten>(&shown, command.max_side)?),
            Err(refusal) => Err(refusal),
        },
    )
}
