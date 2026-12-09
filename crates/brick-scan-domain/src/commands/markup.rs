use brick_engine::sql::{Connection, OptionalExtension, params};
use brick_engine::{Command, CommandError, StorageError};
use brick_scan_imaging::{PageStroke, Point};
use brick_scan_pdf::{MarkNote, MarkStroke, PageMarks};
use uuid::Uuid;

use super::context::ScanContext;
use super::now;
use super::refusal::{Outcome, Refusal};

pub const MAX_MARKINGS: usize = 500;
pub const MAX_NOTE_CHARS: usize = 2000;
pub const MAX_STROKE_POINTS: usize = 4000;
pub const MAX_MARK_WIDTH: f64 = 0.2;
pub const PEN_COLOURS: [&str; 4] = ["ink", "red", "blue", "green"];
pub const HIGHLIGHT_COLOURS: [&str; 4] = ["yellow", "green", "pink", "blue"];

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum MarkingKind {
    Pen,
    Highlight,
    Note,
}

impl MarkingKind {
    pub fn name(self) -> &'static str {
        match self {
            Self::Pen => "pen",
            Self::Highlight => "highlight",
            Self::Note => "note",
        }
    }

    pub fn from_name(name: &str) -> Option<Self> {
        match name {
            "pen" => Some(Self::Pen),
            "highlight" => Some(Self::Highlight),
            "note" => Some(Self::Note),
            _ => None,
        }
    }

    fn colours(self) -> &'static [&'static str] {
        match self {
            Self::Pen | Self::Note => &PEN_COLOURS,
            Self::Highlight => &HIGHLIGHT_COLOURS,
        }
    }
}

#[derive(Debug, Clone, PartialEq)]
pub struct Marking {
    pub id: String,
    pub page_id: String,
    pub kind: MarkingKind,
    pub colour: String,
    pub width: Option<f64>,
    pub points: Vec<Point>,
    pub at: Option<Point>,
    pub note: Option<String>,
}

pub struct AddMarking {
    pub page_id: String,
    pub kind: MarkingKind,
    pub colour: String,
    pub width: Option<f64>,
    pub points: Vec<Point>,
    pub at: Option<Point>,
    pub note: Option<String>,
}

impl Command for AddMarking {
    const NAME: &'static str = "scan.markup.add";
    type Output = Outcome<Marking>;
}

pub struct UpdateMarking {
    pub id: String,
    pub move_by: Option<Point>,
    pub colour: Option<String>,
    pub width: Option<f64>,
    pub note: Option<String>,
}

impl Command for UpdateMarking {
    const NAME: &'static str = "scan.markup.update";
    type Output = Outcome<Marking>;
}

pub struct DeleteMarking {
    pub id: String,
}

impl Command for DeleteMarking {
    const NAME: &'static str = "scan.markup.delete";
    type Output = Outcome<()>;
}

pub struct ListMarkings {
    pub page_id: String,
}

impl Command for ListMarkings {
    const NAME: &'static str = "scan.markup.list";
    type Output = Outcome<Vec<Marking>>;
}

fn in_page(point: &Point) -> bool {
    point.x.is_finite() && point.y.is_finite() && (0.0..=1.0).contains(&point.x) && (0.0..=1.0).contains(&point.y)
}

pub(super) fn stored_point(shown: Point, quarter_turns: u8) -> Point {
    (0..quarter_turns % 4).fold(shown, |p, _| Point { x: p.y, y: 1.0 - p.x })
}

pub(super) fn shown_point(stored: Point, quarter_turns: u8) -> Point {
    (0..quarter_turns % 4).fold(stored, |p, _| Point { x: 1.0 - p.y, y: p.x })
}

fn stored_shift(shown: Point, quarter_turns: u8) -> Point {
    (0..quarter_turns % 4).fold(shown, |p, _| Point { x: p.y, y: -p.x })
}

fn valid_width(width: f64) -> bool {
    width.is_finite() && width > 0.0 && width <= MAX_MARK_WIDTH
}

fn valid_note(note: &str) -> Outcome<String> {
    let note = note.trim();
    if note.chars().count() > MAX_NOTE_CHARS {
        return Err(Refusal::NoteTooLong);
    }
    if note.is_empty() {
        return Err(Refusal::InvalidMarking);
    }
    Ok(note.to_owned())
}

pub(super) fn points_text(points: &[Point]) -> String {
    let flat: Vec<String> = points.iter().flat_map(|p| [p.x.to_string(), p.y.to_string()]).collect();
    flat.join(",")
}

pub(super) fn points_from(text: &str) -> Vec<Point> {
    let flat: Vec<f64> = text.split(',').filter_map(|value| value.parse().ok()).collect();
    flat.as_chunks::<2>()
        .0
        .iter()
        .map(|[x, y]| Point { x: *x, y: *y })
        .collect()
}

struct Stored {
    marking: Marking,
    quarter_turns: u8,
}

const COLUMNS: &str = "m.id, m.page_id, m.kind, m.colour, m.width, m.points, m.x, m.y, m.note, p.quarter_turns \
     FROM scan_markings m JOIN scan_pages p ON p.id = m.page_id AND p.state = 'live'";

fn stored_from(row: &brick_engine::sql::Row<'_>) -> Result<Stored, brick_engine::sql::Error> {
    let kind: String = row.get(2)?;
    let points: Option<String> = row.get(5)?;
    let (x, y): (Option<f64>, Option<f64>) = (row.get(6)?, row.get(7)?);
    Ok(Stored {
        marking: Marking {
            id: row.get(0)?,
            page_id: row.get(1)?,
            kind: MarkingKind::from_name(&kind).unwrap_or(MarkingKind::Pen),
            colour: row.get(3)?,
            width: row.get(4)?,
            points: points.as_deref().map(points_from).unwrap_or_default(),
            at: x.zip(y).map(|(x, y)| Point { x, y }),
            note: row.get(8)?,
        },
        quarter_turns: row.get(9)?,
    })
}

fn shown(stored: Stored) -> Marking {
    let turns = stored.quarter_turns;
    let mut marking = stored.marking;
    marking.points = marking.points.into_iter().map(|p| shown_point(p, turns)).collect();
    marking.at = marking.at.map(|p| shown_point(p, turns));
    marking
}

fn read_marking(connection: &Connection, id: &str) -> Result<Option<Stored>, StorageError> {
    Ok(connection
        .query_row(&format!("SELECT {COLUMNS} WHERE m.id = ?1;"), params![id], stored_from)
        .optional()?)
}

pub(super) fn stored_markings(connection: &Connection, page_id: &str) -> Result<Vec<Marking>, StorageError> {
    let mut statement = connection.prepare(&format!(
        "SELECT {COLUMNS} WHERE m.page_id = ?1 ORDER BY m.drawn_order, m.id;"
    ))?;
    let rows = statement.query_map(params![page_id], stored_from)?;
    let mut markings = Vec::new();
    for row in rows {
        markings.push(row?.marking);
    }
    Ok(markings)
}

fn page_turns(connection: &Connection, page_id: &str) -> Result<Option<u8>, StorageError> {
    Ok(connection
        .query_row(
            "SELECT quarter_turns FROM scan_pages WHERE id = ?1 AND state = 'live';",
            params![page_id],
            |row| row.get(0),
        )
        .optional()?)
}

fn touch_document(connection: &Connection, page_id: &str) -> Result<(), StorageError> {
    connection.execute(
        "UPDATE scan_documents SET changed_at = ?2 WHERE id = (SELECT document_id FROM scan_pages WHERE id = ?1);",
        params![page_id, now()],
    )?;
    Ok(())
}

pub(super) fn checked(command: &AddMarking) -> Outcome<Option<String>> {
    if !command.kind.colours().contains(&command.colour.as_str()) {
        return Err(Refusal::InvalidMarking);
    }
    match command.kind {
        MarkingKind::Note => {
            let placed = command.at.as_ref().is_some_and(in_page);
            if !placed || !command.points.is_empty() || command.width.is_some() {
                return Err(Refusal::InvalidMarking);
            }
            valid_note(command.note.as_deref().unwrap_or_default()).map(Some)
        }
        MarkingKind::Pen | MarkingKind::Highlight => {
            let drawn = !command.points.is_empty()
                && command.points.len() <= MAX_STROKE_POINTS
                && command.points.iter().all(in_page);
            if !drawn || command.at.is_some() || command.note.is_some() || !command.width.is_some_and(valid_width) {
                return Err(Refusal::InvalidMarking);
            }
            Ok(None)
        }
    }
}

pub(super) fn add(context: &ScanContext, command: &AddMarking) -> Result<Outcome<Marking>, CommandError> {
    let note = match checked(command) {
        Ok(note) => note,
        Err(refusal) => return Ok(Err(refusal)),
    };
    context.store.command::<AddMarking, _>(|store| {
        store.transaction(|tx| {
            let Some(turns) = page_turns(tx, &command.page_id)? else {
                return Ok(Err(Refusal::PageNotFound));
            };
            let (count, last): (i64, i64) = tx.query_row(
                "SELECT COUNT(*), COALESCE(MAX(drawn_order), -1) FROM scan_markings WHERE page_id = ?1;",
                params![command.page_id],
                |row| Ok((row.get(0)?, row.get(1)?)),
            )?;
            if usize::try_from(count).unwrap_or(usize::MAX) >= MAX_MARKINGS {
                return Ok(Err(Refusal::TooManyMarkings));
            }
            let id = Uuid::now_v7().to_string();
            let points: Vec<Point> = command.points.iter().map(|p| stored_point(*p, turns)).collect();
            let at = command.at.map(|p| stored_point(p, turns));
            let points_text = if points.is_empty() {
                None
            } else {
                Some(points_text(&points))
            };
            let time = now();
            tx.execute(
                "INSERT INTO scan_markings \
                 (id, page_id, kind, colour, width, points, x, y, note, drawn_order, created_at, changed_at) \
                 VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?11);",
                params![
                    id,
                    command.page_id,
                    command.kind.name(),
                    command.colour,
                    command.width,
                    points_text,
                    at.map(|p| p.x),
                    at.map(|p| p.y),
                    note,
                    last + 1,
                    time
                ],
            )?;
            touch_document(tx, &command.page_id)?;
            Ok(read_marking(tx, &id)?.map(shown).ok_or(Refusal::MarkingNotFound))
        })
    })
}

fn kept_in_page(points: &[Point], shift: Point) -> Point {
    let bound = |low: f64, high: f64, by: f64| by.clamp(-low, 1.0 - high);
    let (min_x, max_x) = points
        .iter()
        .fold((1.0_f64, 0.0_f64), |(lo, hi), p| (lo.min(p.x), hi.max(p.x)));
    let (min_y, max_y) = points
        .iter()
        .fold((1.0_f64, 0.0_f64), |(lo, hi), p| (lo.min(p.y), hi.max(p.y)));
    Point {
        x: bound(min_x, max_x, shift.x),
        y: bound(min_y, max_y, shift.y),
    }
}

fn changed(stored: &Stored, command: &UpdateMarking) -> Outcome<Marking> {
    let mut marking = stored.marking.clone();
    if let Some(colour) = &command.colour {
        if !marking.kind.colours().contains(&colour.as_str()) {
            return Err(Refusal::InvalidMarking);
        }
        marking.colour.clone_from(colour);
    }
    if let Some(width) = command.width {
        if marking.kind == MarkingKind::Note || !valid_width(width) {
            return Err(Refusal::InvalidMarking);
        }
        marking.width = Some(width);
    }
    if let Some(note) = &command.note {
        if marking.kind != MarkingKind::Note {
            return Err(Refusal::InvalidMarking);
        }
        marking.note = Some(valid_note(note)?);
    }
    if let Some(shift) = command.move_by {
        if !(shift.x.is_finite() && shift.y.is_finite()) {
            return Err(Refusal::InvalidMarking);
        }
        let shift = stored_shift(shift, stored.quarter_turns);
        let all: Vec<Point> = marking.points.iter().copied().chain(marking.at).collect();
        let shift = kept_in_page(&all, shift);
        let moved = |p: Point| Point {
            x: (p.x + shift.x).clamp(0.0, 1.0),
            y: (p.y + shift.y).clamp(0.0, 1.0),
        };
        marking.points = marking.points.into_iter().map(moved).collect();
        marking.at = marking.at.map(moved);
    }
    Ok(marking)
}

pub(super) fn update(context: &ScanContext, command: &UpdateMarking) -> Result<Outcome<Marking>, CommandError> {
    context.store.command::<UpdateMarking, _>(|store| {
        store.transaction(|tx| {
            let Some(stored) = read_marking(tx, &command.id)? else {
                return Ok(Err(Refusal::MarkingNotFound));
            };
            let marking = match changed(&stored, command) {
                Ok(marking) => marking,
                Err(refusal) => return Ok(Err(refusal)),
            };
            let points_text = if marking.points.is_empty() {
                None
            } else {
                Some(points_text(&marking.points))
            };
            tx.execute(
                "UPDATE scan_markings SET colour = ?2, width = ?3, points = ?4, x = ?5, y = ?6, note = ?7, \
                 changed_at = ?8 WHERE id = ?1;",
                params![
                    marking.id,
                    marking.colour,
                    marking.width,
                    points_text,
                    marking.at.map(|p| p.x),
                    marking.at.map(|p| p.y),
                    marking.note,
                    now()
                ],
            )?;
            touch_document(tx, &marking.page_id)?;
            Ok(read_marking(tx, &command.id)?
                .map(shown)
                .ok_or(Refusal::MarkingNotFound))
        })
    })
}

pub(super) fn delete(context: &ScanContext, command: &DeleteMarking) -> Result<Outcome<()>, CommandError> {
    context.store.command::<DeleteMarking, _>(|store| {
        store.transaction(|tx| {
            let Some(stored) = read_marking(tx, &command.id)? else {
                return Ok(Err(Refusal::MarkingNotFound));
            };
            tx.execute("DELETE FROM scan_markings WHERE id = ?1;", params![command.id])?;
            touch_document(tx, &stored.marking.page_id)?;
            Ok(Ok(()))
        })
    })
}

pub(super) fn list(context: &ScanContext, command: &ListMarkings) -> Result<Outcome<Vec<Marking>>, CommandError> {
    context.store.command::<ListMarkings, _>(|store| {
        let connection = store.connection();
        let Some(turns) = page_turns(connection, &command.page_id)? else {
            return Ok(Err(Refusal::PageNotFound));
        };
        let markings = stored_markings(connection, &command.page_id)?
            .into_iter()
            .map(|marking| {
                shown(Stored {
                    marking,
                    quarter_turns: turns,
                })
            })
            .collect();
        Ok(Ok(markings))
    })
}

fn colour_rgb(kind: MarkingKind, colour: &str) -> [u8; 3] {
    match (kind, colour) {
        (MarkingKind::Highlight, "green") => [140, 230, 115],
        (MarkingKind::Highlight, "pink") => [255, 153, 204],
        (MarkingKind::Highlight, "blue") => [128, 204, 255],
        (MarkingKind::Highlight, _) => [255, 235, 51],
        (_, "red") => [209, 38, 38],
        (_, "blue") => [31, 89, 217],
        (_, "green") => [26, 140, 64],
        _ => [23, 28, 51],
    }
}

pub fn marking_colours() -> Vec<(MarkingKind, &'static str, [u8; 3])> {
    let of = |kind: MarkingKind, names: &'static [&'static str]| {
        names.iter().map(move |name| (kind, *name, colour_rgb(kind, name)))
    };
    of(MarkingKind::Pen, &PEN_COLOURS)
        .chain(of(MarkingKind::Highlight, &HIGHLIGHT_COLOURS))
        .collect()
}

pub(super) struct ShownMarks {
    pub(super) strokes: Vec<PageStroke>,
    notes: Vec<MarkNote>,
}

impl ShownMarks {
    pub(super) fn is_empty(&self) -> bool {
        self.strokes.is_empty() && self.notes.is_empty()
    }

    pub(super) fn for_pdf(self, area: Option<[f64; 4]>) -> PageMarks {
        PageMarks {
            area,
            strokes: self
                .strokes
                .into_iter()
                .map(|stroke| MarkStroke {
                    points: stroke.points,
                    width: stroke.width,
                    rgb: stroke.rgb.map(|c| f64::from(c) / 255.0),
                    highlight: stroke.highlight,
                })
                .collect(),
            notes: self.notes,
        }
    }
}

pub(super) fn shown_marks(
    connection: &Connection,
    page_id: &str,
    quarter_turns: u8,
) -> Result<ShownMarks, StorageError> {
    let mut marks = ShownMarks {
        strokes: Vec::new(),
        notes: Vec::new(),
    };
    for marking in stored_markings(connection, page_id)? {
        let rgb = colour_rgb(marking.kind, &marking.colour);
        match (marking.at, marking.note, marking.width) {
            (Some(at), Some(text), _) => {
                let at = shown_point(at, quarter_turns);
                marks.notes.push(MarkNote {
                    x: at.x,
                    y: at.y,
                    text,
                    rgb: rgb.map(|c| f64::from(c) / 255.0),
                });
            }
            (_, _, Some(width)) => marks.strokes.push(PageStroke {
                points: marking
                    .points
                    .iter()
                    .map(|p| shown_point(*p, quarter_turns))
                    .map(|p| (p.x, p.y))
                    .collect(),
                width,
                rgb,
                highlight: marking.kind == MarkingKind::Highlight,
            }),
            _ => {}
        }
    }
    Ok(marks)
}
