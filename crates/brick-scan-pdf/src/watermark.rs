use lopdf::{Dictionary, Document, Object, ObjectId, Stream};

use crate::PdfError;
use crate::assemble::flatten;

pub const MAX_WATERMARK_CHARS: usize = 60;
const FONT_KEY: &str = "BrickMarkFont";
const STATE_KEY: &str = "BrickMarkState";
const AVERAGE_WIDTH: f64 = 0.56;

pub fn watermark(bytes: &[u8], text: &str) -> Result<Vec<u8>, PdfError> {
    let encoded = win_ansi(text).ok_or(PdfError::UnsupportedText)?;
    let mut document = Document::load_mem(bytes).map_err(|_| PdfError::Damaged)?;
    if document.is_encrypted() {
        return Err(PdfError::Protected);
    }
    let font = document.add_object(font_dictionary());
    let state = document.add_object(state_dictionary());
    let open = document.add_object(Stream::new(Dictionary::new(), b"q\n".to_vec()));
    let pages: Vec<ObjectId> = document.get_pages().into_values().collect();
    for page_id in pages {
        flatten(&mut document, page_id, 0)?;
        let media = media_box(&document, page_id)?;
        let resources = marked_resources(&document, page_id, font, state)?;
        let mark = document.add_object(Stream::new(Dictionary::new(), mark_content(&encoded, media)));
        let page = document.get_dictionary_mut(page_id).map_err(|_| PdfError::Damaged)?;
        let mut contents = vec![Object::Reference(open)];
        match page.get(b"Contents") {
            Ok(Object::Array(items)) => contents.extend(items.iter().cloned()),
            Ok(other) => contents.push(other.clone()),
            Err(_) => {}
        }
        contents.push(Object::Reference(mark));
        page.set("Contents", Object::Array(contents));
        page.set("Resources", Object::Dictionary(resources));
    }
    document.compress();
    let mut out = Vec::new();
    document.save_to(&mut out).map_err(|_| PdfError::Damaged)?;
    Ok(out)
}

fn win_ansi(text: &str) -> Option<Vec<u8>> {
    let trimmed = text.trim();
    if trimmed.is_empty() || trimmed.chars().count() > MAX_WATERMARK_CHARS {
        return None;
    }
    trimmed
        .chars()
        .map(|c| match u32::from(c) {
            code @ (0x20..=0x7E | 0xA0..=0xFF) => u8::try_from(code).ok(),
            _ => match c {
                '€' => Some(0x80),
                '‘' => Some(0x91),
                '’' => Some(0x92),
                '“' => Some(0x93),
                '”' => Some(0x94),
                '–' => Some(0x96),
                '—' => Some(0x97),
                _ => None,
            },
        })
        .collect()
}

fn font_dictionary() -> Dictionary {
    let mut font = Dictionary::new();
    font.set("Type", Object::Name(b"Font".to_vec()));
    font.set("Subtype", Object::Name(b"Type1".to_vec()));
    font.set("BaseFont", Object::Name(b"Helvetica-Bold".to_vec()));
    font.set("Encoding", Object::Name(b"WinAnsiEncoding".to_vec()));
    font
}

fn state_dictionary() -> Dictionary {
    let mut state = Dictionary::new();
    state.set("Type", Object::Name(b"ExtGState".to_vec()));
    state.set("ca", Object::Real(0.22));
    state.set("CA", Object::Real(0.22));
    state
}

fn media_box(document: &Document, page_id: ObjectId) -> Result<[f64; 4], PdfError> {
    let page = document.get_dictionary(page_id).map_err(|_| PdfError::Damaged)?;
    let values = page
        .get(b"MediaBox")
        .and_then(|object| document.dereference(object).map(|(_, object)| object))
        .and_then(Object::as_array)
        .map_err(|_| PdfError::Damaged)?;
    let numbers: Vec<f64> = values
        .iter()
        .filter_map(|n| n.as_float().ok().map(f64::from))
        .filter(|n| n.is_finite())
        .collect();
    match numbers.as_slice() {
        [x0, y0, x1, y1] if (x1 - x0).abs() > 1.0 && (y1 - y0).abs() > 1.0 => {
            Ok([x0.min(*x1), y0.min(*y1), x0.max(*x1), y0.max(*y1)])
        }
        _ => Err(PdfError::Damaged),
    }
}

fn marked_resources(
    document: &Document,
    page_id: ObjectId,
    font: ObjectId,
    state: ObjectId,
) -> Result<Dictionary, PdfError> {
    let page = document.get_dictionary(page_id).map_err(|_| PdfError::Damaged)?;
    let mut resources = resolved_dictionary(document, page.get(b"Resources").ok())?;
    let mut fonts = resolved_dictionary(document, resources.get(b"Font").ok())?;
    fonts.set(FONT_KEY, Object::Reference(font));
    resources.set("Font", Object::Dictionary(fonts));
    let mut states = resolved_dictionary(document, resources.get(b"ExtGState").ok())?;
    states.set(STATE_KEY, Object::Reference(state));
    resources.set("ExtGState", Object::Dictionary(states));
    Ok(resources)
}

fn resolved_dictionary(document: &Document, object: Option<&Object>) -> Result<Dictionary, PdfError> {
    match object {
        None => Ok(Dictionary::new()),
        Some(object) => document
            .dereference(object)
            .and_then(|(_, object)| object.as_dict())
            .cloned()
            .map_err(|_| PdfError::Damaged),
    }
}

fn mark_content(text: &[u8], [x0, y0, x1, y1]: [f64; 4]) -> Vec<u8> {
    let (width, height) = (x1 - x0, y1 - y0);
    let diagonal = width.hypot(height);
    let length = f64::from(u32::try_from(text.len()).unwrap_or(u32::MAX));
    let size = (0.7 * diagonal / (AVERAGE_WIDTH * length)).clamp(8.0, 0.2 * width.min(height));
    let (sin, cos) = (height / diagonal, width / diagonal);
    let run = AVERAGE_WIDTH * length * size;
    let (cx, cy) = (x0 + width / 2.0, y0 + height / 2.0);
    let x = cx - cos * run / 2.0 + sin * size * 0.35;
    let y = cy - sin * run / 2.0 - cos * size * 0.35;
    let mut content = format!(
        "Q\nq /{STATE_KEY} gs 0.45 0.45 0.45 rg BT /{FONT_KEY} {size:.2} Tf {cos:.5} {sin:.5} {neg:.5} {cos:.5} {x:.2} {y:.2} Tm ",
        neg = -sin
    )
    .into_bytes();
    content.push(b'(');
    for &byte in text {
        if matches!(byte, b'(' | b')' | b'\\') {
            content.push(b'\\');
        }
        content.push(byte);
    }
    content.extend_from_slice(b") Tj ET Q\n");
    content
}
