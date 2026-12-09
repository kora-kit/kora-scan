use std::fmt::Write as _;

use lopdf::{Dictionary, Document, Object, ObjectId, Stream};

use crate::PdfError;
use crate::markfont::embed;
use crate::typeset_rows::{Piece, Row, Shape, Sheet, rows_for};

pub const MAX_TYPESET_PAGES: usize = 500;
pub const MAX_TABLE_COLUMNS: usize = 8;
const MARGIN: f64 = 56.0;
const FONT_KEY: &str = "BrickBody";
const SLANT: f64 = 0.2;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum SheetSize {
    A4,
    Letter,
}

impl SheetSize {
    fn points(self) -> (f64, f64) {
        match self {
            Self::A4 => (595.276, 841.89),
            Self::Letter => (612.0, 792.0),
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq, Default)]
pub struct Run {
    pub text: String,
    pub strong: bool,
    pub slanted: bool,
    pub code: bool,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Block {
    Heading { level: u8, runs: Vec<Run> },
    Paragraph { runs: Vec<Run> },
    Item { depth: u8, marker: String, runs: Vec<Run> },
    Lines { lines: Vec<String>, code: bool },
    Table { rows: Vec<Vec<Vec<Run>>> },
    Rule,
}

pub fn typeset(blocks: &[Block], size: SheetSize, font: &[u8]) -> Result<Vec<u8>, PdfError> {
    let mut document = Document::with_version("1.7");
    let font = embed(&mut document, font, characters(blocks), true)?;
    let (width, height) = size.points();
    let sheet = Sheet {
        font: &font,
        width: width - MARGIN * 2.0,
        height: height - MARGIN * 2.0,
    };
    let rows = rows_for(blocks, &sheet)?;
    let contents = paginate(&rows, &sheet, height)?;
    if contents.is_empty() {
        return Err(PdfError::NoPages);
    }
    let pages_id = document.new_object_id();
    let mut fonts = Dictionary::new();
    fonts.set(FONT_KEY, Object::Reference(font.id));
    let mut resources = Dictionary::new();
    resources.set("Font", Object::Dictionary(fonts));
    let resources = document.add_object(resources);
    let mut kids = Vec::with_capacity(contents.len());
    for content in contents {
        let stream = document.add_object(Stream::new(Dictionary::new(), content.into_bytes()));
        kids.push(Object::Reference(page(
            &mut document,
            pages_id,
            resources,
            stream,
            (width, height),
        )));
    }
    let mut pages = Dictionary::new();
    pages.set("Type", Object::Name(b"Pages".to_vec()));
    pages.set(
        "Count",
        Object::Integer(i64::try_from(kids.len()).map_err(|_| PdfError::Damaged)?),
    );
    pages.set("Kids", Object::Array(kids));
    document.objects.insert(pages_id, Object::Dictionary(pages));
    let mut catalog = Dictionary::new();
    catalog.set("Type", Object::Name(b"Catalog".to_vec()));
    catalog.set("Pages", Object::Reference(pages_id));
    let catalog = document.add_object(catalog);
    document.trailer.set("Root", Object::Reference(catalog));
    document.compress();
    let mut out = Vec::new();
    document.save_to(&mut out).map_err(|_| PdfError::Damaged)?;
    Ok(out)
}

fn page(
    document: &mut Document,
    parent: ObjectId,
    resources: ObjectId,
    contents: ObjectId,
    (width, height): (f64, f64),
) -> ObjectId {
    let mut page = Dictionary::new();
    page.set("Type", Object::Name(b"Page".to_vec()));
    page.set("Parent", Object::Reference(parent));
    page.set(
        "MediaBox",
        Object::Array(vec![
            Object::Integer(0),
            Object::Integer(0),
            Object::Real(width),
            Object::Real(height),
        ]),
    );
    page.set("Resources", Object::Reference(resources));
    page.set("Contents", Object::Reference(contents));
    document.add_object(page)
}

fn characters(blocks: &[Block]) -> impl Iterator<Item = char> + '_ {
    blocks
        .iter()
        .flat_map(|block| -> Box<dyn Iterator<Item = char> + '_> {
            match block {
                Block::Heading { runs, .. } | Block::Paragraph { runs } => Box::new(run_characters(runs)),
                Block::Item { marker, runs, .. } => Box::new(marker.chars().chain(run_characters(runs))),
                Block::Lines { lines, .. } => Box::new(lines.iter().flat_map(|line| line.chars())),
                Block::Table { rows } => Box::new(rows.iter().flatten().flat_map(|cell| run_characters(cell))),
                Block::Rule => Box::new(std::iter::empty()),
            }
        })
        .chain(std::iter::once(' '))
        .filter(|character| *character != '\n')
}

fn run_characters(runs: &[Run]) -> impl Iterator<Item = char> + '_ {
    runs.iter().flat_map(|run| run.text.chars())
}

fn paginate(rows: &[Row], sheet: &Sheet<'_>, page_height: f64) -> Result<Vec<String>, PdfError> {
    let mut pages: Vec<String> = Vec::new();
    let mut used = 0.0;
    for row in rows {
        let full = used > 0.0 && used + row.height + row.reserve > sheet.height;
        if pages.is_empty() || full {
            if pages.len() == MAX_TYPESET_PAGES {
                return Err(PdfError::TooManyPages {
                    pages: MAX_TYPESET_PAGES + 1,
                    limit: MAX_TYPESET_PAGES,
                });
            }
            pages.push(String::new());
            used = 0.0;
        }
        if row.gap && used == 0.0 {
            continue;
        }
        let top = page_height - MARGIN - used;
        if let Some(content) = pages.last_mut() {
            draw(content, row, top)?;
        }
        used += row.height;
    }
    Ok(pages)
}

fn draw(content: &mut String, row: &Row, top: f64) -> Result<(), PdfError> {
    for shape in &row.shapes {
        match shape {
            Shape::Fill { x, y, width, height } => writeln!(
                content,
                "q 0.93 g {:.2} {:.2} {width:.2} {height:.2} re f Q",
                MARGIN + x,
                top - y - height
            ),
            Shape::Line { x0, x1, y } => writeln!(
                content,
                "q 0.6 G 0.6 w {:.2} {at:.2} m {:.2} {at:.2} l S Q",
                MARGIN + x0,
                MARGIN + x1,
                at = top - y
            ),
        }
        .map_err(|_| PdfError::Damaged)?;
    }
    for piece in &row.pieces {
        show(content, piece, top).map_err(|_| PdfError::Damaged)?;
    }
    Ok(())
}

fn show(content: &mut String, piece: &Piece, top: f64) -> std::fmt::Result {
    let Piece { x, dy, size, hex, .. } = piece;
    let slant = if piece.slanted { SLANT } else { 0.0 };
    let mode = if piece.strong { 2 } else { 0 };
    writeln!(
        content,
        "q {:.3} w BT /{FONT_KEY} {size:.2} Tf 1 0 {slant:.2} 1 {:.2} {:.2} Tm {mode} Tr {hex} Tj ET Q",
        size * 0.03,
        MARGIN + x,
        top - dy
    )
}
