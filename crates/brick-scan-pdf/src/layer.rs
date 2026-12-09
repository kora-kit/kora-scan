use std::fmt::Write as _;

use lopdf::{Dictionary, Document, Object, ObjectId, Stream};

use crate::PdfError;
use crate::markfont::{MarkFont, embed};
use crate::watermark::resolved_dictionary;

const FONT_KEY: &str = "BrickTextFont";
pub const MAX_LAYER_LINES: usize = 5000;

#[derive(Debug, Clone, PartialEq)]
pub struct LayerLine {
    pub text: String,
    pub x: f64,
    pub y: f64,
    pub width: f64,
    pub height: f64,
}

pub fn text_layer(bytes: &[u8], pages: &[Vec<LayerLine>], font: &[u8]) -> Result<Vec<u8>, PdfError> {
    if pages.iter().all(Vec::is_empty) {
        return Ok(bytes.to_vec());
    }
    let mut document = Document::load_mem(bytes).map_err(|_| PdfError::Damaged)?;
    if document.is_encrypted() {
        return Err(PdfError::Protected);
    }
    let characters = pages.iter().flatten().flat_map(|line| line.text.chars());
    let font = embed(&mut document, font, characters, false)?;
    let open = document.add_object(Stream::new(Dictionary::new(), b"q\n".to_vec()));
    let page_ids: Vec<ObjectId> = document.get_pages().into_values().collect();
    for (page_id, lines) in page_ids.into_iter().zip(pages) {
        let content = layer_content(&font, lines)?;
        if content.is_empty() {
            continue;
        }
        let layer = document.add_object(Stream::new(Dictionary::new(), content));
        let page = document.get_dictionary(page_id).map_err(|_| PdfError::Damaged)?;
        let mut resources = resolved_dictionary(&document, page.get(b"Resources").ok())?;
        let mut fonts = resolved_dictionary(&document, resources.get(b"Font").ok())?;
        fonts.set(FONT_KEY, Object::Reference(font.id));
        resources.set("Font", Object::Dictionary(fonts));
        let page = document.get_dictionary_mut(page_id).map_err(|_| PdfError::Damaged)?;
        let mut contents = vec![Object::Reference(open)];
        match page.get(b"Contents") {
            Ok(Object::Array(items)) => contents.extend(items.iter().cloned()),
            Ok(other) => contents.push(other.clone()),
            Err(_) => {}
        }
        contents.push(Object::Reference(layer));
        page.set("Contents", Object::Array(contents));
        page.set("Resources", Object::Dictionary(resources));
    }
    document.compress();
    let mut out = Vec::new();
    document.save_to(&mut out).map_err(|_| PdfError::Damaged)?;
    Ok(out)
}

fn layer_content(font: &MarkFont, lines: &[LayerLine]) -> Result<Vec<u8>, PdfError> {
    let mut content = String::new();
    for line in lines.iter().take(MAX_LAYER_LINES) {
        let shown = font.shown(&line.text);
        let fits = [line.x, line.y, line.width, line.height].iter().all(|n| n.is_finite());
        if !fits || shown.run_em <= 0.0 || line.width <= 0.0 || line.height <= 0.0 {
            continue;
        }
        let size = line.height * 0.8;
        let stretch = (100.0 * line.width / (shown.run_em * size)).clamp(1.0, 1000.0);
        writeln!(
            content,
            "BT 3 Tr /{FONT_KEY} {size:.2} Tf {stretch:.2} Tz 1 0 0 1 {x:.2} {y:.2} Tm {hex} Tj ET",
            x = line.x,
            y = line.y + line.height * 0.22,
            hex = shown.hex
        )
        .map_err(|_| PdfError::Damaged)?;
    }
    if content.is_empty() {
        return Ok(Vec::new());
    }
    Ok(format!("Q\nq\n{content}Q\n").into_bytes())
}
