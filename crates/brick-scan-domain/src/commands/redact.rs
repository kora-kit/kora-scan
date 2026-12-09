use std::collections::HashMap;

use brick_engine::{Command, CommandError, JobContext};
use brick_scan_imaging::RgbImage;

use super::carry::touches;
use super::context::ScanContext;
use super::document::{Document, Page, document_title, read_document, read_pages};
use super::markup::Marking;
use super::refusal::{Outcome, Refusal};
use super::rework::Rework;

pub const MAX_REDACTION_BOXES: usize = 200;
pub const MIN_REDACTION_SIDE: f64 = 0.01;

#[derive(Debug, Clone, PartialEq)]
pub struct RedactionBox {
    pub page_id: String,
    pub x: f64,
    pub y: f64,
    pub width: f64,
    pub height: f64,
}

pub struct RedactDocument {
    pub document_id: String,
    pub boxes: Vec<RedactionBox>,
    pub title: String,
    pub job: JobContext,
}

impl Command for RedactDocument {
    const NAME: &'static str = "scan.document.redact";
    type Output = Outcome<Document>;
}

pub(super) fn redact_document(
    context: &ScanContext,
    command: RedactDocument,
) -> Result<Outcome<Document>, CommandError> {
    if command.boxes.is_empty() || command.boxes.len() > MAX_REDACTION_BOXES {
        return Ok(Err(Refusal::EmptyRedaction));
    }
    let Some(title) = document_title(&command.title) else {
        return Ok(Err(Refusal::InvalidTitle));
    };
    if let Some(refusal) = command.boxes.iter().find_map(problem) {
        return Ok(Err(refusal));
    }
    let source = context.store.command::<RedactDocument, _>(|store| {
        let connection = store.connection();
        Ok(match read_document(connection, &command.document_id)? {
            Some(document) => Some((document, read_pages(connection, &command.document_id)?)),
            None => None,
        })
    })?;
    let Some((document, pages)) = source else {
        return Ok(Err(Refusal::DocumentNotFound));
    };
    let mut by_page: HashMap<&str, Vec<&RedactionBox>> = HashMap::new();
    for area in &command.boxes {
        if !pages.iter().any(|page| page.id == area.page_id) {
            return Ok(Err(Refusal::PageNotFound));
        }
        by_page.entry(area.page_id.as_str()).or_default().push(area);
    }
    Rework {
        context,
        job: &command.job,
        touched: |page: &Page| by_page.contains_key(page.id.as_str()),
        draw: |page: &Page, sheet: &mut RgbImage| {
            for area in by_page.get(page.id.as_str()).map(Vec::as_slice).unwrap_or_default() {
                black_out(sheet, area);
            }
            Ok(())
        },
        keeps: |page: &Page, marking: &Marking| {
            !by_page
                .get(page.id.as_str())
                .map(Vec::as_slice)
                .unwrap_or_default()
                .iter()
                .any(|area| touches(marking, area.x, area.y, area.x + area.width, area.y + area.height))
        },
    }
    .document::<RedactDocument>(&document, &pages, title)
}

fn problem(area: &RedactionBox) -> Option<Refusal> {
    let numbers = [area.x, area.y, area.width, area.height];
    if numbers.iter().any(|n| !n.is_finite()) {
        return Some(Refusal::RedactionOutOfPage);
    }
    if area.x < 0.0 || area.y < 0.0 || area.x + area.width > 1.0 || area.y + area.height > 1.0 {
        return Some(Refusal::RedactionOutOfPage);
    }
    if area.width < MIN_REDACTION_SIDE || area.height < MIN_REDACTION_SIDE {
        return Some(Refusal::RedactionTooSmall);
    }
    None
}

fn black_out(sheet: &mut RgbImage, area: &RedactionBox) {
    let (width, height) = (sheet.width(), sheet.height());
    let left = pixel((area.x * f64::from(width)).floor(), width);
    let top = pixel((area.y * f64::from(height)).floor(), height);
    let right = pixel(((area.x + area.width) * f64::from(width)).ceil(), width);
    let bottom = pixel(((area.y + area.height) * f64::from(height)).ceil(), height);
    for y in top..bottom {
        for x in left..right {
            sheet.get_pixel_mut(x, y).0 = [0, 0, 0];
        }
    }
}

fn pixel(value: f64, limit: u32) -> u32 {
    (value.clamp(0.0, f64::from(limit))) as u32
}
