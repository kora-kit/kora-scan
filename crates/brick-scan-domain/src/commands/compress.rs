use brick_engine::{Command, CommandError};
use brick_scan_imaging::{encode_jpeg, fit_within};
use brick_scan_pdf::{Shrink, shrink_images};

use super::context::ScanContext;
use super::document::{Document, Page};
use super::export::{FULL_SIZE, pdf_bytes_at, rendered};
use super::pdf_import::{refusal_for, source_pdf};
use super::refusal::Outcome;
use crate::pdf::Paper;

pub const MIN_TARGET_BYTES: u64 = 50_000;

pub(super) const STEPS: [Shrink; 6] = [
    FULL_SIZE,
    Shrink {
        max_side: 2500,
        quality: 75,
    },
    Shrink {
        max_side: 2100,
        quality: 65,
    },
    Shrink {
        max_side: 1800,
        quality: 55,
    },
    Shrink {
        max_side: 1500,
        quality: 48,
    },
    Shrink {
        max_side: 1200,
        quality: 40,
    },
];

pub(super) struct Sized {
    pub bytes: Vec<u8>,
    pub reached: bool,
}

pub(super) fn sized_pdf<C: Command>(
    context: &ScanContext,
    document: &Document,
    pages: &[Page],
    paper: Paper,
    target: u64,
    mut progress: impl FnMut(u64, u64) -> Result<(), CommandError>,
) -> Result<Outcome<Sized>, CommandError> {
    let count = u64::try_from(pages.len()).unwrap_or(u64::MAX);
    let total = count.saturating_mul(2);
    let estimates = match estimate::<C>(context, document, pages, |done| progress(done, total))? {
        Ok(estimates) => estimates,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let first = estimates
        .iter()
        .position(|&size| size <= target)
        .unwrap_or(STEPS.len() - 1);
    let mut smallest: Option<Vec<u8>> = None;
    for (attempt, shrink) in STEPS.iter().enumerate().skip(first) {
        let base = count.saturating_add(count.saturating_mul(u64::try_from(attempt - first).unwrap_or(0)));
        let total = base.saturating_add(count);
        let bytes = match pdf_bytes_at::<C>(context, document, pages, paper, *shrink, |done| {
            progress(base.saturating_add(done), total)
        })? {
            Ok(bytes) => bytes,
            Err(refusal) => return Ok(Err(refusal)),
        };
        if u64::try_from(bytes.len()).unwrap_or(u64::MAX) <= target {
            return Ok(Ok(Sized { bytes, reached: true }));
        }
        if smallest.as_ref().is_none_or(|kept| bytes.len() < kept.len()) {
            smallest = Some(bytes);
        }
    }
    Ok(Ok(Sized {
        bytes: smallest.unwrap_or_default(),
        reached: false,
    }))
}

fn estimate<C: Command>(
    context: &ScanContext,
    document: &Document,
    pages: &[Page],
    mut progress: impl FnMut(u64) -> Result<(), CommandError>,
) -> Result<Outcome<[u64; STEPS.len()]>, CommandError> {
    let mut sizes = [0_u64; STEPS.len()];
    for (done, page) in (0_u64..).zip(pages) {
        progress(done)?;
        if page.source_page.is_some() {
            continue;
        }
        let image = match rendered::<C>(context, page)? {
            Ok(image) => image,
            Err(refusal) => return Ok(Err(refusal)),
        };
        for (size, shrink) in sizes.iter_mut().zip(STEPS) {
            let jpeg = encode_jpeg(&fit_within(&image, shrink.max_side), shrink.quality)
                .map_err(|e| CommandError::failed::<C>(e.to_string()))?;
            *size = size.saturating_add(u64::try_from(jpeg.len()).unwrap_or(u64::MAX));
        }
    }
    if pages.iter().any(|page| page.source_page.is_some()) {
        let source = match source_pdf::<C>(context, &document.id)? {
            Ok(source) => source,
            Err(refusal) => return Ok(Err(refusal)),
        };
        for (size, shrink) in sizes.iter_mut().zip(STEPS) {
            let shrunk = if shrink == FULL_SIZE {
                source.len()
            } else {
                match shrink_images(&source, shrink) {
                    Ok(bytes) => bytes.len(),
                    Err(error) => return Ok(Err(refusal_for(error))),
                }
            };
            *size = size.saturating_add(u64::try_from(shrunk).unwrap_or(u64::MAX));
        }
    }
    Ok(Ok(sizes))
}
