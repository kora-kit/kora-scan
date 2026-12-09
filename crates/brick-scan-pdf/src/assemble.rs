use std::collections::BTreeMap;

use lopdf::{Dictionary, Document, Object, ObjectId};

use crate::PdfError;

const INHERITED: [&[u8]; 4] = [b"Resources", b"MediaBox", b"CropBox", b"Rotate"];
const MAX_DEPTH: usize = 64;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct PickedPage {
    pub source: usize,
    pub index: usize,
    pub quarter_turns: u8,
}

pub fn assemble(sources: &[&[u8]], picks: &[PickedPage]) -> Result<Vec<u8>, PdfError> {
    if picks.is_empty() {
        return Err(PdfError::NoPages);
    }
    let mut out = Document::with_version("1.7");
    let mut objects = BTreeMap::new();
    let mut chosen: Vec<Option<ObjectId>> = vec![None; picks.len()];
    for (source_index, bytes) in sources.iter().enumerate() {
        if !picks.iter().any(|pick| pick.source == source_index) {
            continue;
        }
        let mut document = Document::load_mem(bytes).map_err(|_| PdfError::Damaged)?;
        if document.is_encrypted() {
            return Err(PdfError::Protected);
        }
        document.renumber_objects_with(out.max_id + 1);
        out.max_id = document.max_id;
        let pages = document.get_pages();
        for (slot, pick) in picks.iter().enumerate() {
            if pick.source != source_index {
                continue;
            }
            let number = u32::try_from(pick.index + 1).map_err(|_| PdfError::PageMissing { index: pick.index })?;
            let id = *pages.get(&number).ok_or(PdfError::PageMissing { index: pick.index })?;
            if chosen.contains(&Some(id)) {
                return Err(PdfError::Damaged);
            }
            flatten(&mut document, id, pick.quarter_turns)?;
            chosen[slot] = Some(id);
        }
        objects.extend(document.objects);
    }
    out.objects = objects;
    let kids = chosen
        .into_iter()
        .collect::<Option<Vec<_>>>()
        .ok_or(PdfError::Damaged)?;
    let tree = out.new_object_id();
    for kid in &kids {
        let page = out.get_dictionary_mut(*kid).map_err(|_| PdfError::Damaged)?;
        page.set("Parent", Object::Reference(tree));
    }
    let count = i64::try_from(kids.len()).map_err(|_| PdfError::Damaged)?;
    let mut pages = Dictionary::new();
    pages.set("Type", Object::Name(b"Pages".to_vec()));
    pages.set("Kids", Object::Array(kids.into_iter().map(Object::Reference).collect()));
    pages.set("Count", Object::Integer(count));
    out.objects.insert(tree, Object::Dictionary(pages));
    let mut catalog = Dictionary::new();
    catalog.set("Type", Object::Name(b"Catalog".to_vec()));
    catalog.set("Pages", Object::Reference(tree));
    let root = out.add_object(catalog);
    out.trailer.set("Root", Object::Reference(root));
    out.prune_objects();
    out.compress();
    let mut bytes = Vec::new();
    out.save_to(&mut bytes).map_err(|_| PdfError::Damaged)?;
    Ok(bytes)
}

pub(crate) fn flatten(document: &mut Document, page_id: ObjectId, quarter_turns: u8) -> Result<(), PdfError> {
    let mut inherited = Dictionary::new();
    let mut parent = parent_of(document.get_dictionary(page_id).map_err(|_| PdfError::Damaged)?);
    let mut depth = 0;
    while let Some(id) = parent {
        depth += 1;
        if depth > MAX_DEPTH {
            return Err(PdfError::Damaged);
        }
        let node = document.get_dictionary(id).map_err(|_| PdfError::Damaged)?;
        for key in INHERITED {
            if !inherited.has(key)
                && let Ok(value) = node.get(key)
            {
                inherited.set(key, value.clone());
            }
        }
        parent = parent_of(node);
    }
    let page = document.get_dictionary_mut(page_id).map_err(|_| PdfError::Damaged)?;
    for (key, value) in inherited.iter() {
        if !page.has(key) {
            page.set(key.clone(), value.clone());
        }
    }
    let rotation = page.get(b"Rotate").and_then(Object::as_i64).unwrap_or(0);
    let turned = (rotation + 90 * i64::from(quarter_turns % 4)).rem_euclid(360);
    page.set("Rotate", Object::Integer(turned));
    Ok(())
}

fn parent_of(node: &Dictionary) -> Option<ObjectId> {
    node.get(b"Parent").and_then(Object::as_reference).ok()
}
