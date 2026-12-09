use std::path::Path;

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::types::{ScanInkPoint, ScanNewPage, ScanPlacement};

use crate::documents::page_png;
use crate::open;

fn stroke(points: &[(f32, f32)]) -> Vec<ScanInkPoint> {
    points
        .iter()
        .map(|&(x, y)| ScanInkPoint { x, y, pressure: 0.5 })
        .collect()
}

pub fn scribble() -> Vec<Vec<ScanInkPoint>> {
    vec![
        stroke(&[(100.0, 50.0), (140.0, 70.0), (180.0, 40.0)]),
        stroke(&[(120.0, 80.0)]),
    ]
}

fn document(engine: &ScanEngine, dir: &Path, shades: &[u8]) -> String {
    let pages: Vec<ScanNewPage> = shades
        .iter()
        .map(|&shade| {
            let path = page_png(dir, &format!("p{shade}"), shade);
            let imported = engine.import_image(path.to_string_lossy().into_owned()).unwrap();
            ScanNewPage {
                file_id: imported.file_id,
                corners: None,
                look: "original".into(),
                quarter_turns: 0,
            }
        })
        .collect();
    engine.create_document(None, "Lease".into(), pages).unwrap().id
}

fn renders(engine: &ScanEngine, document: &str) -> Vec<Vec<u8>> {
    engine
        .get_document(document.into())
        .unwrap()
        .pages
        .into_iter()
        .map(|page| engine.render_page(page.id, 64).unwrap())
        .collect()
}

fn page_ids(engine: &ScanEngine, document: &str) -> Vec<String> {
    engine
        .get_document(document.into())
        .unwrap()
        .pages
        .into_iter()
        .map(|p| p.id)
        .collect()
}

fn place(
    engine: &ScanEngine,
    document: &str,
    page: &str,
    signature: &str,
    at: (f64, f64, f64),
) -> Result<String, String> {
    engine
        .place_signatures(
            engine.new_ticket(),
            document.into(),
            vec![ScanPlacement {
                page_id: page.into(),
                signature_id: Some(signature.into()),
                text: None,
                left: at.0,
                top: at.1,
                width: at.2,
                turn: 0.0,
            }],
            None,
            0.0,
            "Lease (signed)".into(),
        )
        .map(|d| d.id)
        .map_err(|f| f.code)
}

#[test]
fn a_saved_signature_is_ink_on_a_transparent_background_cropped_to_the_strokes() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let saved = engine.save_signature(scribble(), 6.0).unwrap();
    let ink = image::load_from_memory(&engine.render_signature(saved.id).unwrap())
        .unwrap()
        .to_rgba8();
    assert_eq!((ink.width(), ink.height()), (saved.width, saved.height));
    assert_eq!(ink.get_pixel(0, 0)[3], 0);
    assert!(ink.pixels().any(|p| p[3] == 255));
    let (drawn_w, drawn_h) = (80.0_f32 * 3.0, 40.0_f32 * 3.0);
    assert!(ink.width() as f32 >= drawn_w && (ink.width() as f32) < drawn_w * 1.3);
    assert!(ink.height() as f32 >= drawn_h && (ink.height() as f32) < drawn_h * 1.6);
}

#[test]
fn empty_or_broken_drawings_are_not_saved() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    assert_eq!(
        engine.save_signature(vec![], 6.0).unwrap_err().code,
        "scan.signature.empty"
    );
    assert_eq!(
        engine.save_signature(vec![vec![]], 6.0).unwrap_err().code,
        "scan.signature.empty"
    );
    let broken = vec![stroke(&[(f32::NAN, 1.0)])];
    assert_eq!(
        engine.save_signature(broken, 6.0).unwrap_err().code,
        "scan.signature.invalid_drawing"
    );
    assert!(engine.list_signatures().unwrap().is_empty());
}

#[test]
fn signatures_list_newest_first_and_can_be_deleted() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let first = engine.save_signature(scribble(), 6.0).unwrap();
    let second = engine.save_signature(scribble(), 4.0).unwrap();
    let ids = |e: &ScanEngine| {
        e.list_signatures()
            .unwrap()
            .into_iter()
            .map(|s| s.id)
            .collect::<Vec<_>>()
    };
    assert_eq!(ids(&engine), [second.id.clone(), first.id.clone()]);
    engine.delete_signature(second.id.clone()).unwrap();
    assert_eq!(ids(&engine), [first.id]);
    assert_eq!(
        engine.delete_signature(second.id).unwrap_err().code,
        "scan.signature.not_found"
    );
}

#[test]
fn signing_page_two_changes_only_page_two_and_keeps_the_source() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let source = document(&engine, dir.path(), &[10, 20, 30]);
    let before = renders(&engine, &source);
    let second = page_ids(&engine, &source).remove(1);
    let signature = engine.save_signature(scribble(), 6.0).unwrap().id;
    let signed = place(&engine, &source, &second, &signature, (0.2, 0.6, 0.6)).unwrap();
    let after = renders(&engine, &signed);
    assert_eq!(after.len(), 3);
    assert_eq!(after[0], before[0]);
    assert_ne!(after[1], before[1]);
    assert_eq!(after[2], before[2]);
    assert_eq!(renders(&engine, &source), before);
    engine.delete_signature(signature).unwrap();
    assert_eq!(renders(&engine, &signed), after);
}

#[test]
fn a_signature_past_the_page_edge_or_too_small_creates_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let source = document(&engine, dir.path(), &[10]);
    let page = page_ids(&engine, &source).remove(0);
    let signature = engine.save_signature(scribble(), 6.0).unwrap().id;
    for at in [
        (0.6, 0.1, 0.5),
        (0.1, 0.99, 0.5),
        (-0.01, 0.1, 0.5),
        (0.1, 0.1, 0.01),
        (0.1, f64::NAN, 0.5),
    ] {
        assert_eq!(
            place(&engine, &source, &page, &signature, at),
            Err("scan.signature.out_of_bounds".into())
        );
    }
    assert_eq!(engine.list_documents(None).unwrap().len(), 1);
}

#[test]
fn a_signature_drawn_for_one_use_signs_the_page_and_is_not_kept() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let source = document(&engine, dir.path(), &[10]);
    let page = page_ids(&engine, &source).remove(0);
    let before = renders(&engine, &source);
    let signed = engine
        .place_signatures(
            engine.new_ticket(),
            source.clone(),
            vec![ScanPlacement {
                page_id: page,
                signature_id: None,
                text: None,
                left: 0.2,
                top: 0.2,
                width: 0.5,
                turn: 0.0,
            }],
            Some(scribble()),
            6.0,
            "Lease (signed)".into(),
        )
        .unwrap();
    assert_ne!(renders(&engine, &signed.id), before);
    assert_eq!(renders(&engine, &source), before);
    assert!(engine.list_signatures().unwrap().is_empty());
}

#[test]
fn a_one_use_placement_without_a_drawing_is_refused() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let source = document(&engine, dir.path(), &[10]);
    let page = page_ids(&engine, &source).remove(0);
    let refused = engine.place_signatures(
        engine.new_ticket(),
        source,
        vec![ScanPlacement {
            page_id: page,
            signature_id: None,
            text: None,
            left: 0.2,
            top: 0.2,
            width: 0.5,
            turn: 0.0,
        }],
        None,
        0.0,
        "Lease (signed)".into(),
    );
    assert_eq!(refused.unwrap_err().code, "scan.signature.not_found");
}

#[test]
fn previewing_a_drawing_gives_its_ink_and_keeps_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let preview = engine.preview_drawing(scribble(), 6.0).unwrap();
    let ink = image::load_from_memory(&preview.png).unwrap();
    assert_eq!((ink.width(), ink.height()), (preview.width, preview.height));
    assert!(engine.list_signatures().unwrap().is_empty());
    assert_eq!(
        engine.preview_drawing(vec![], 6.0).unwrap_err().code,
        "scan.signature.empty"
    );
}
