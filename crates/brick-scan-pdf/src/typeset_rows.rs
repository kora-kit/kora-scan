use crate::PdfError;
use crate::markfont::MarkFont;
use crate::typeset::{Block, MAX_TABLE_COLUMNS, MAX_TYPESET_PAGES, Run};
use crate::typeset_wrap::{Line, Style, Wrapper};

const BODY: f64 = 11.0;
const CODE: f64 = 9.5;
const CELL: f64 = 10.0;
const LEADING: f64 = 1.4;
const ASCENT: f64 = 1.02;
const INDENT: f64 = 18.0;
const CODE_PAD: f64 = 8.0;
const CELL_PAD: f64 = 4.0;
const RULE_HEIGHT: f64 = 14.0;

pub(crate) struct Piece {
    pub(crate) x: f64,
    pub(crate) dy: f64,
    pub(crate) size: f64,
    pub(crate) hex: String,
    pub(crate) strong: bool,
    pub(crate) slanted: bool,
}

pub(crate) enum Shape {
    Fill { x: f64, y: f64, width: f64, height: f64 },
    Line { x0: f64, x1: f64, y: f64 },
}

#[derive(Default)]
pub(crate) struct Row {
    pub(crate) height: f64,
    pub(crate) reserve: f64,
    pub(crate) gap: bool,
    pub(crate) pieces: Vec<Piece>,
    pub(crate) shapes: Vec<Shape>,
}

pub(crate) struct Sheet<'a> {
    pub(crate) font: &'a MarkFont,
    pub(crate) width: f64,
    pub(crate) height: f64,
}

struct Rows<'a> {
    sheet: &'a Sheet<'a>,
    rows: Vec<Row>,
    total: f64,
}

pub(crate) fn rows_for(blocks: &[Block], sheet: &Sheet<'_>) -> Result<Vec<Row>, PdfError> {
    let mut rows = Rows {
        sheet,
        rows: Vec::new(),
        total: 0.0,
    };
    for block in blocks {
        match block {
            Block::Heading { level, runs } => rows.heading(*level, runs)?,
            Block::Paragraph { runs } => rows.paragraph(runs)?,
            Block::Item { depth, marker, runs } => rows.item(*depth, marker, runs)?,
            Block::Lines { lines, code } => rows.lines(lines, *code)?,
            Block::Table { rows: cells } => rows.table(cells)?,
            Block::Rule => rows.rule()?,
        }
    }
    Ok(rows.rows)
}

fn heading_size(level: u8) -> f64 {
    match level {
        0 | 1 => 22.0,
        2 => 18.0,
        3 => 15.0,
        4 => 13.0,
        5 => 12.0,
        _ => BODY,
    }
}

impl Rows<'_> {
    fn push(&mut self, row: Row) -> Result<(), PdfError> {
        self.total += row.height;
        if self.total > self.sheet.height * MAX_TYPESET_PAGES as f64 {
            return Err(PdfError::TooManyPages {
                pages: MAX_TYPESET_PAGES + 1,
                limit: MAX_TYPESET_PAGES,
            });
        }
        self.rows.push(row);
        Ok(())
    }

    fn gap(&mut self, height: f64) -> Result<(), PdfError> {
        self.push(Row {
            height,
            gap: true,
            ..Row::default()
        })
    }

    fn wrapped(&self, runs: &[Run], size: f64, width: f64, strong: bool) -> Vec<Line> {
        let mut wrapper = Wrapper::new(self.sheet.font, size, width, false);
        for run in runs {
            let mut style = Style::of(run);
            style.strong |= strong;
            wrapper.feed(&run.text, style);
        }
        wrapper.finish()
    }

    fn text_row(&self, line: &Line, size: f64, x: f64) -> Row {
        let mut row = Row {
            height: size * LEADING,
            ..Row::default()
        };
        self.place(&mut row, line, size, x, 0.0);
        row
    }

    fn place(&self, row: &mut Row, line: &Line, size: f64, x: f64, top: f64) {
        for segment in line {
            if segment.style.code {
                row.shapes.push(Shape::Fill {
                    x: x + segment.x - 1.5,
                    y: top + size * 0.12,
                    width: segment.width + 3.0,
                    height: size * 1.22,
                });
            }
            row.pieces.push(Piece {
                x: x + segment.x,
                dy: top + size * ASCENT,
                size,
                hex: self.sheet.font.shown(&segment.text).hex,
                strong: segment.style.strong,
                slanted: segment.style.slanted,
            });
        }
    }

    fn heading(&mut self, level: u8, runs: &[Run]) -> Result<(), PdfError> {
        let size = heading_size(level);
        self.gap(size * 0.5)?;
        let lines = self.wrapped(runs, size, self.sheet.width, true);
        for line in &lines {
            let mut row = self.text_row(line, size, 0.0);
            row.reserve = BODY * LEADING * 2.0;
            self.push(row)?;
        }
        self.gap(size * 0.3)
    }

    fn paragraph(&mut self, runs: &[Run]) -> Result<(), PdfError> {
        let lines = self.wrapped(runs, BODY, self.sheet.width, false);
        for line in &lines {
            self.push(self.text_row(line, BODY, 0.0))?;
        }
        self.gap(BODY * 0.6)
    }

    fn item(&mut self, depth: u8, marker: &str, runs: &[Run]) -> Result<(), PdfError> {
        let inset = f64::from(depth.min(6)) * INDENT;
        let hang = self.marker_width(marker).max(INDENT);
        let width = self.sheet.width - inset - hang;
        let lines = self.wrapped(runs, BODY, width, false);
        for (index, line) in lines.iter().enumerate() {
            let mut row = self.text_row(line, BODY, inset + hang);
            if index == 0 && !marker.is_empty() {
                row.pieces.push(Piece {
                    x: inset,
                    dy: BODY * ASCENT,
                    size: BODY,
                    hex: self.sheet.font.shown(marker).hex,
                    strong: false,
                    slanted: false,
                });
            }
            self.push(row)?;
        }
        self.gap(BODY * 0.25)
    }

    fn marker_width(&self, marker: &str) -> f64 {
        let font = self.sheet.font;
        marker.chars().map(|c| font.advance(c)).sum::<f64>() * BODY + font.advance(' ') * BODY
    }

    fn lines(&mut self, lines: &[String], code: bool) -> Result<(), PdfError> {
        let (size, pad) = if code { (CODE, CODE_PAD) } else { (BODY, 0.0) };
        let width = self.sheet.width;
        for text in lines {
            let mut wrapper = Wrapper::new(self.sheet.font, size, width - pad * 2.0, true);
            wrapper.feed(text, Style::default());
            for line in &wrapper.finish() {
                let mut row = self.text_row(line, size, pad);
                if code {
                    row.shapes.insert(
                        0,
                        Shape::Fill {
                            x: 0.0,
                            y: 0.0,
                            width,
                            height: row.height,
                        },
                    );
                }
                self.push(row)?;
            }
        }
        self.gap(BODY * 0.6)
    }

    fn rule(&mut self) -> Result<(), PdfError> {
        self.push(Row {
            height: RULE_HEIGHT,
            shapes: vec![Shape::Line {
                x0: 0.0,
                x1: self.sheet.width,
                y: RULE_HEIGHT / 2.0,
            }],
            ..Row::default()
        })
    }

    fn table(&mut self, cells: &[Vec<Vec<Run>>]) -> Result<(), PdfError> {
        let columns = cells.iter().map(Vec::len).max().unwrap_or(0);
        if columns == 0 {
            return Ok(());
        }
        if columns > MAX_TABLE_COLUMNS {
            return Err(PdfError::TableTooLarge);
        }
        let column = self.sheet.width / columns as f64;
        for (index, cells) in cells.iter().enumerate() {
            let row = self.table_row(cells, column, index == 0)?;
            self.push(row)?;
        }
        self.gap(BODY * 0.6)
    }

    fn table_row(&self, cells: &[Vec<Run>], column: f64, head: bool) -> Result<Row, PdfError> {
        let step = CELL * LEADING;
        let mut row = Row::default();
        let mut deepest = 1;
        for (index, runs) in cells.iter().enumerate() {
            let lines = self.wrapped(runs, CELL, column - CELL_PAD * 2.0, head);
            deepest = deepest.max(lines.len());
            let x = index as f64 * column + CELL_PAD;
            for (position, line) in lines.iter().enumerate() {
                self.place(&mut row, line, CELL, x, CELL_PAD + position as f64 * step);
            }
        }
        row.height = deepest as f64 * step + CELL_PAD * 2.0;
        if row.height > self.sheet.height {
            return Err(PdfError::TableTooLarge);
        }
        let width = self.sheet.width;
        if head {
            row.shapes.insert(
                0,
                Shape::Fill {
                    x: 0.0,
                    y: 0.0,
                    width,
                    height: row.height,
                },
            );
            row.shapes.push(Shape::Line {
                x0: 0.0,
                x1: width,
                y: 0.0,
            });
        }
        row.shapes.push(Shape::Line {
            x0: 0.0,
            x1: width,
            y: row.height,
        });
        Ok(row)
    }
}
