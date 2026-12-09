use brick_scan_domain::api::engine::ScanEngine;

use crate::documents::{failure_code, import};
use crate::open;

fn one_page(engine: &ScanEngine, dir: &std::path::Path) -> String {
    let document = engine
        .create_document(None, "Notes".into(), vec![import(engine, dir, "a")])
        .unwrap();
    engine.get_document(document.id).unwrap().pages[0].id.clone()
}

fn close(a: f64, b: f64) -> bool {
    (a - b).abs() < 1e-9
}

#[test]
fn markings_list_in_drawing_order_and_survive_reopening() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = one_page(&engine, dir.path());
    let stroke = engine
        .add_stroke(
            page.clone(),
            "highlight".into(),
            "yellow".into(),
            0.03,
            vec![0.1, 0.2, 0.6, 0.2],
        )
        .unwrap();
    let note = engine
        .add_note(page.clone(), "ink".into(), 0.5, 0.75, "  Ask about the deposit ".into())
        .unwrap();
    assert_eq!(note.note.as_deref(), Some("Ask about the deposit"));
    drop(engine);
    let listed = open(&dir, 1).unwrap().list_markings(page).unwrap();
    let ids: Vec<&str> = listed.iter().map(|m| m.id.as_str()).collect();
    assert_eq!(ids, [stroke.id.as_str(), note.id.as_str()]);
    assert_eq!(listed[0].points, [0.1, 0.2, 0.6, 0.2]);
    assert_eq!((listed[1].x, listed[1].y), (Some(0.5), Some(0.75)));
}

#[test]
fn a_marking_stays_on_the_same_spot_of_the_paper_through_rotation() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = one_page(&engine, dir.path());
    engine
        .add_stroke(page.clone(), "pen".into(), "red".into(), 0.01, vec![0.1, 0.2, 0.3, 0.4])
        .unwrap();
    engine.rotate_page(page.clone(), 1).unwrap();
    let turned = engine.list_markings(page.clone()).unwrap().remove(0).points;
    let expected = [0.8, 0.1, 0.6, 0.3];
    assert!(turned.iter().zip(expected).all(|(a, b)| close(*a, b)), "{turned:?}");
    let added_turned = engine
        .add_note(page.clone(), "blue".into(), 0.8, 0.1, "Corner".into())
        .unwrap();
    for _ in 0..3 {
        engine.rotate_page(page.clone(), 1).unwrap();
    }
    let back = engine.list_markings(page).unwrap();
    assert!(
        back[0]
            .points
            .iter()
            .zip([0.1, 0.2, 0.3, 0.4])
            .all(|(a, b)| close(*a, b))
    );
    let at = back.iter().find(|m| m.id == added_turned.id).unwrap();
    assert!(
        close(at.x.unwrap(), 0.1) && close(at.y.unwrap(), 0.2),
        "{:?} {:?}",
        at.x,
        at.y
    );
}

#[test]
fn moving_keeps_a_marking_whole_and_inside_the_page() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = one_page(&engine, dir.path());
    let stroke = engine
        .add_stroke(page.clone(), "pen".into(), "ink".into(), 0.01, vec![0.1, 0.1, 0.3, 0.2])
        .unwrap();
    let moved = engine
        .update_marking(stroke.id.clone(), Some(0.9), Some(0.05), None, None, None)
        .unwrap();
    assert!(
        moved
            .points
            .iter()
            .zip([0.8, 0.15, 1.0, 0.25])
            .all(|(a, b)| close(*a, b)),
        "{:?}",
        moved.points
    );
    let recoloured = engine
        .update_marking(stroke.id.clone(), None, None, Some("green".into()), Some(0.02), None)
        .unwrap();
    assert_eq!((recoloured.colour.as_str(), recoloured.width), ("green", Some(0.02)));
    assert_eq!(recoloured.points, moved.points);
    engine.delete_marking(stroke.id.clone()).unwrap();
    assert!(engine.list_markings(page).unwrap().is_empty());
    assert_eq!(failure_code(engine.delete_marking(stroke.id)), "scan.markup.not_found");
}

#[test]
fn markings_outside_the_rules_are_refused_and_nothing_is_stored() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = one_page(&engine, dir.path());
    let invalid = "scan.markup.invalid";
    let stroke = |kind: &str, colour: &str, width: f64, points: Vec<f64>| {
        failure_code(engine.add_stroke(page.clone(), kind.into(), colour.into(), width, points))
    };
    assert_eq!(stroke("pen", "yellow", 0.01, vec![0.1, 0.1]), invalid);
    assert_eq!(stroke("pen", "ink", 0.0, vec![0.1, 0.1]), invalid);
    assert_eq!(stroke("pen", "ink", 0.01, vec![]), invalid);
    assert_eq!(stroke("pen", "ink", 0.01, vec![0.1, 1.2]), invalid);
    assert_eq!(stroke("pen", "ink", 0.01, vec![f64::NAN, 0.2]), invalid);
    assert_eq!(stroke("circle", "ink", 0.01, vec![0.1, 0.1]), invalid);
    assert_eq!(
        failure_code(engine.add_note(page.clone(), "ink".into(), 0.5, 0.5, "x".repeat(2001))),
        "scan.markup.note_too_long"
    );
    assert_eq!(
        failure_code(engine.add_note(page.clone(), "ink".into(), 0.5, 0.5, "  ".into())),
        invalid
    );
    assert_eq!(
        failure_code(engine.add_note("missing".into(), "ink".into(), 0.5, 0.5, "Hi".into())),
        "scan.page.not_found"
    );
    assert!(engine.list_markings(page.clone()).unwrap().is_empty());
    let note = engine
        .add_note(page.clone(), "ink".into(), 0.5, 0.5, "Hi".into())
        .unwrap();
    assert_eq!(
        failure_code(engine.update_marking(note.id, None, None, None, None, Some("y".repeat(2001)))),
        "scan.markup.note_too_long"
    );
    assert_eq!(engine.list_markings(page).unwrap()[0].note.as_deref(), Some("Hi"));
}

#[test]
fn a_page_holds_five_hundred_markings_and_refuses_the_next() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = one_page(&engine, dir.path());
    for _ in 0..500 {
        engine
            .add_stroke(page.clone(), "pen".into(), "ink".into(), 0.01, vec![0.5, 0.5])
            .unwrap();
    }
    assert_eq!(
        failure_code(engine.add_stroke(page.clone(), "pen".into(), "ink".into(), 0.01, vec![0.5, 0.5])),
        "scan.markup.too_many"
    );
    assert_eq!(engine.list_markings(page).unwrap().len(), 500);
}

#[test]
fn deleting_a_page_removes_its_markings_and_leaves_the_other_pages() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let pages = vec![import(&engine, dir.path(), "a"), import(&engine, dir.path(), "b")];
    let document = engine.create_document(None, "Two".into(), pages).unwrap();
    let ids: Vec<String> = engine
        .get_document(document.id.clone())
        .unwrap()
        .pages
        .into_iter()
        .map(|p| p.id)
        .collect();
    for id in &ids {
        engine
            .add_note(id.clone(), "ink".into(), 0.5, 0.5, "Here".into())
            .unwrap();
    }
    engine.delete_page(document.id, ids[0].clone()).unwrap();
    assert_eq!(
        failure_code(engine.list_markings(ids[0].clone())),
        "scan.page.not_found"
    );
    assert_eq!(engine.list_markings(ids[1].clone()).unwrap().len(), 1);
}
