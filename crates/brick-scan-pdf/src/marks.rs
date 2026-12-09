use std::fmt::Write as _;

use lopdf::{Dictionary, Document, Object, ObjectId, Stream, StringFormat};

use crate::PdfError;
use crate::assemble::flatten;
use crate::watermark::resolved_dictionary;

const STATE_KEY: &str = "BrickHighlight";
const NOTE_SIDE: f64 = 20.0;

#[derive(Debug, Clone, PartialEq)]
pub struct MarkStroke {
    pub points: Vec<(f64, f64)>,
    pub width: f64,
    pub rgb: [f64; 3],
    pub highlight: bool,
}

#[derive(Debug, Clone, PartialEq)]
pub struct MarkNote {
    pub x: f64,
    pub y: f64,
    pub text: String,
    pub rgb: [f64; 3],
}

#[derive(Debug, Clone, PartialEq, Default)]
pub struct PageMarks {
    pub area: Option<[f64; 4]>,
    pub strokes: Vec<MarkStroke>,
    pub notes: Vec<MarkNote>,
}

impl PageMarks {
    fn is_empty(&self) -> bool {
        self.strokes.is_empty() && self.notes.is_empty()
    }
}

struct Frame {
    area: [f64; 4],
    turns: i64,
}

impl Frame {
    fn shown_width(&self) -> f64 {
        let [x0, y0, x1, y1] = self.area;
        if self.turns % 2 == 0 { x1 - x0 } else { y1 - y0 }
    }

    fn place(&self, (x, y): (f64, f64)) -> (f64, f64) {
        let (a, b) = (0..self.turns).fold((x, y), |(x, y), _| (y, 1.0 - x));
        let [x0, y0, x1, y1] = self.area;
        (x0 + a * (x1 - x0), y1 - b * (y1 - y0))
    }
}

pub fn mark_up(bytes: &[u8], pages: &[PageMarks]) -> Result<Vec<u8>, PdfError> {
    if pages.iter().all(PageMarks::is_empty) {
        return Ok(bytes.to_vec());
    }
    let mut document = Document::load_mem(bytes).map_err(|_| PdfError::Damaged)?;
    if document.is_encrypted() {
        return Err(PdfError::Protected);
    }
    let state = document.add_object(highlight_state());
    let open = document.add_object(Stream::new(Dictionary::new(), b"q\n".to_vec()));
    let page_ids: Vec<ObjectId> = document.get_pages().into_values().collect();
    for (page_id, marks) in page_ids.into_iter().zip(pages) {
        if marks.is_empty() {
            continue;
        }
        flatten(&mut document, page_id, 0)?;
        let frame = frame_of(&document, page_id, marks.area)?;
        let content = strokes_content(&frame, &marks.strokes)?;
        if !content.is_empty() {
            draw(&mut document, page_id, open, state, content)?;
        }
        if !marks.notes.is_empty() {
            annotate(&mut document, page_id, &frame, &marks.notes)?;
        }
    }
    document.compress();
    let mut out = Vec::new();
    document.save_to(&mut out).map_err(|_| PdfError::Damaged)?;
    Ok(out)
}

fn highlight_state() -> Dictionary {
    let mut state = Dictionary::new();
    state.set("Type", Object::Name(b"ExtGState".to_vec()));
    state.set("ca", Object::Real(0.45));
    state.set("CA", Object::Real(0.45));
    state.set("BM", Object::Name(b"Multiply".to_vec()));
    state
}

fn page_box(document: &Document, page: &Dictionary, key: &[u8]) -> Option<[f64; 4]> {
    let values = page
        .get(key)
        .and_then(|object| document.dereference(object).map(|(_, object)| object))
        .and_then(Object::as_array)
        .ok()?;
    let numbers: Vec<f64> = values
        .iter()
        .filter_map(|n| n.as_float().ok().map(f64::from))
        .filter(|n| n.is_finite())
        .collect();
    match numbers.as_slice() {
        [x0, y0, x1, y1] if (x1 - x0).abs() > 1.0 && (y1 - y0).abs() > 1.0 => {
            Some([x0.min(*x1), y0.min(*y1), x0.max(*x1), y0.max(*y1)])
        }
        _ => None,
    }
}

fn frame_of(document: &Document, page_id: ObjectId, area: Option<[f64; 4]>) -> Result<Frame, PdfError> {
    let page = document.get_dictionary(page_id).map_err(|_| PdfError::Damaged)?;
    let turns = page
        .get(b"Rotate")
        .and_then(Object::as_i64)
        .unwrap_or(0)
        .rem_euclid(360)
        / 90;
    let area = match area {
        Some(area) if area.iter().all(|n| n.is_finite()) => area,
        Some(_) => return Err(PdfError::Damaged),
        None => page_box(document, page, b"CropBox")
            .or_else(|| page_box(document, page, b"MediaBox"))
            .ok_or(PdfError::Damaged)?,
    };
    Ok(Frame { area, turns })
}

fn strokes_content(frame: &Frame, strokes: &[MarkStroke]) -> Result<Vec<u8>, PdfError> {
    let mut content = String::new();
    for stroke in strokes {
        let sound = stroke.width.is_finite()
            && stroke.width > 0.0
            && stroke.rgb.iter().all(|c| (0.0..=1.0).contains(c))
            && stroke.points.iter().all(|(x, y)| x.is_finite() && y.is_finite());
        let Some(first) = stroke.points.first().filter(|_| sound) else {
            continue;
        };
        let [r, g, b] = stroke.rgb;
        let width = stroke.width * frame.shown_width();
        let state = if stroke.highlight {
            format!("/{STATE_KEY} gs ")
        } else {
            String::new()
        };
        let (x, y) = frame.place(*first);
        write!(
            content,
            "q {state}{r:.3} {g:.3} {b:.3} RG {width:.2} w 1 J 1 j {x:.2} {y:.2} m"
        )
        .map_err(|_| PdfError::Damaged)?;
        let rest = if stroke.points.len() == 1 {
            &stroke.points[..]
        } else {
            &stroke.points[1..]
        };
        for point in rest {
            let (x, y) = frame.place(*point);
            write!(content, " {x:.2} {y:.2} l").map_err(|_| PdfError::Damaged)?;
        }
        content.push_str(" S Q\n");
    }
    if content.is_empty() {
        return Ok(Vec::new());
    }
    Ok(format!("Q\n{content}").into_bytes())
}

fn draw(
    document: &mut Document,
    page_id: ObjectId,
    open: ObjectId,
    state: ObjectId,
    content: Vec<u8>,
) -> Result<(), PdfError> {
    let page = document.get_dictionary(page_id).map_err(|_| PdfError::Damaged)?;
    let mut resources = resolved_dictionary(document, page.get(b"Resources").ok())?;
    let mut states = resolved_dictionary(document, resources.get(b"ExtGState").ok())?;
    states.set(STATE_KEY, Object::Reference(state));
    resources.set("ExtGState", Object::Dictionary(states));
    let marks = document.add_object(Stream::new(Dictionary::new(), content));
    let page = document.get_dictionary_mut(page_id).map_err(|_| PdfError::Damaged)?;
    let mut contents = vec![Object::Reference(open)];
    match page.get(b"Contents") {
        Ok(Object::Array(items)) => contents.extend(items.iter().cloned()),
        Ok(other) => contents.push(other.clone()),
        Err(_) => {}
    }
    contents.push(Object::Reference(marks));
    page.set("Contents", Object::Array(contents));
    page.set("Resources", Object::Dictionary(resources));
    Ok(())
}

fn text_string(text: &str) -> Object {
    let mut bytes = vec![0xFE, 0xFF];
    for unit in text.encode_utf16() {
        bytes.extend(unit.to_be_bytes());
    }
    Object::String(bytes, StringFormat::Hexadecimal)
}

fn annotate(document: &mut Document, page_id: ObjectId, frame: &Frame, notes: &[MarkNote]) -> Result<(), PdfError> {
    let page = document.get_dictionary(page_id).map_err(|_| PdfError::Damaged)?;
    let mut annotations = match page.get(b"Annots") {
        Ok(object) => document
            .dereference(object)
            .and_then(|(_, object)| object.as_array())
            .cloned()
            .map_err(|_| PdfError::Damaged)?,
        Err(_) => Vec::new(),
    };
    for note in notes {
        if !(note.x.is_finite() && note.y.is_finite()) {
            continue;
        }
        let (x, y) = frame.place((note.x, note.y));
        let mut annotation = Dictionary::new();
        annotation.set("Type", Object::Name(b"Annot".to_vec()));
        annotation.set("Subtype", Object::Name(b"Text".to_vec()));
        annotation.set("Name", Object::Name(b"Note".to_vec()));
        annotation.set("F", Object::Integer(28));
        annotation.set("P", Object::Reference(page_id));
        annotation.set(
            "Rect",
            Object::Array(
                [x, y - NOTE_SIDE, x + NOTE_SIDE, y]
                    .iter()
                    .map(|n| Object::Real(*n))
                    .collect(),
            ),
        );
        annotation.set(
            "C",
            Object::Array(note.rgb.iter().map(|c| Object::Real(c.clamp(0.0, 1.0))).collect()),
        );
        annotation.set("Contents", text_string(&note.text));
        let id = document.add_object(annotation);
        annotations.push(Object::Reference(id));
    }
    let page = document.get_dictionary_mut(page_id).map_err(|_| PdfError::Damaged)?;
    page.set("Annots", Object::Array(annotations));
    Ok(())
}
