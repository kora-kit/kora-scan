use brick_engine::sql::{Connection, params};
use brick_engine::{Command, CommandError, StorageError};
use uuid::Uuid;

use super::context::ScanContext;
use super::document::{Document, Page};
use super::markup::{Marking, MarkingKind, points_text, shown_point, stored_markings, stored_point};
use super::now;
use brick_scan_imaging::Point;

pub(super) type Keeps<'a> = &'a dyn Fn(&Page, &Marking) -> bool;

pub(super) fn keep_all(_: &Page, _: &Marking) -> bool {
    true
}

pub(super) fn shown_on(connection: &Connection, page: &Page) -> Result<Vec<Marking>, StorageError> {
    let mut markings = stored_markings(connection, &page.id)?;
    for marking in &mut markings {
        for point in &mut marking.points {
            *point = shown_point(*point, page.quarter_turns);
        }
        marking.at = marking.at.map(|p| shown_point(p, page.quarter_turns));
    }
    Ok(markings)
}

fn place(connection: &Connection, to_page: &str, to_turns: u8, shown: &[&Marking]) -> Result<(), StorageError> {
    let time = now();
    for (order, marking) in (0_i64..).zip(shown) {
        let points: Vec<Point> = marking.points.iter().map(|p| stored_point(*p, to_turns)).collect();
        let at = marking.at.map(|p| stored_point(p, to_turns));
        connection.execute(
            "INSERT INTO scan_markings \
             (id, page_id, kind, colour, width, points, x, y, note, drawn_order, created_at, changed_at) \
             VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?11);",
            params![
                Uuid::now_v7().to_string(),
                to_page,
                marking.kind.name(),
                marking.colour,
                marking.width,
                (!points.is_empty()).then(|| points_text(&points)),
                at.map(|p| p.x),
                at.map(|p| p.y),
                marking.note,
                order,
                time
            ],
        )?;
    }
    Ok(())
}

pub(super) fn carry(
    connection: &Connection,
    from: &Page,
    to_page: &str,
    to_turns: u8,
    keeps: Keeps<'_>,
) -> Result<(), StorageError> {
    let shown = shown_on(connection, from)?;
    let kept: Vec<&Marking> = shown.iter().filter(|marking| keeps(from, marking)).collect();
    place(connection, to_page, to_turns, &kept)
}

fn live_pages(connection: &Connection, document_id: &str) -> Result<Vec<(String, u8)>, StorageError> {
    let mut statement = connection.prepare(
        "SELECT id, quarter_turns FROM scan_pages WHERE document_id = ?1 AND state = 'live' ORDER BY position;",
    )?;
    let pages = statement
        .query_map(params![document_id], |row| Ok((row.get(0)?, row.get(1)?)))?
        .collect::<Result<_, _>>()?;
    Ok(pages)
}

pub(super) fn place_on_document<C: Command>(
    context: &ScanContext,
    document_id: &str,
    shown: &[Vec<Marking>],
) -> Result<(), CommandError> {
    if shown.iter().all(Vec::is_empty) {
        return Ok(());
    }
    context.store.command::<C, _>(|store| {
        store.transaction(|tx| {
            for (markings, (page_id, turns)) in shown.iter().zip(live_pages(tx, document_id)?) {
                place(tx, &page_id, turns, &markings.iter().collect::<Vec<_>>())?;
            }
            Ok(())
        })
    })
}

pub(super) fn carry_to_documents<C: Command>(
    context: &ScanContext,
    made: &[(&Document, Vec<&Page>)],
    keeps: Keeps<'_>,
) -> Result<(), CommandError> {
    context.store.command::<C, _>(|store| {
        store.transaction(|tx| {
            for (document, sources) in made {
                let targets = live_pages(tx, &document.id)?;
                for (source, (page_id, turns)) in sources.iter().zip(&targets) {
                    carry(tx, source, page_id, *turns, keeps)?;
                }
            }
            Ok(())
        })
    })
}

pub(super) fn touches(marking: &Marking, left: f64, top: f64, right: f64, bottom: f64) -> bool {
    let reach = match marking.kind {
        MarkingKind::Note => 0.0,
        MarkingKind::Pen | MarkingKind::Highlight => marking.width.unwrap_or(0.0) / 2.0,
    };
    let (left, top, right, bottom) = (left - reach, top - reach, right + reach, bottom + reach);
    let inside = |p: &Point| p.x >= left && p.x <= right && p.y >= top && p.y <= bottom;
    if marking.at.as_ref().is_some_and(inside) || marking.points.iter().any(inside) {
        return true;
    }
    marking
        .points
        .windows(2)
        .any(|pair| crosses(pair[0], pair[1], left, top, right, bottom))
}

fn crosses(from: Point, to: Point, left: f64, top: f64, right: f64, bottom: f64) -> bool {
    let (dx, dy) = (to.x - from.x, to.y - from.y);
    let mut enter = 0.0_f64;
    let mut leave = 1.0_f64;
    for (step, near, far) in [(dx, left - from.x, right - from.x), (dy, top - from.y, bottom - from.y)] {
        if step == 0.0 {
            if near > 0.0 || far < 0.0 {
                return false;
            }
            continue;
        }
        let (first, second) = (near / step, far / step);
        enter = enter.max(first.min(second));
        leave = leave.min(first.max(second));
    }
    enter <= leave
}
