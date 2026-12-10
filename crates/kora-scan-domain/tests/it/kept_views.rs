use std::fs;

use crate::documents::{import, stored_files};
use crate::open;

fn kept(dir: &tempfile::TempDir) -> usize {
    fs::read_dir(dir.path().join("scan-cache")).unwrap().count()
}

fn size(jpeg: &[u8]) -> (u32, u32) {
    image::load_from_memory(jpeg).unwrap().to_rgb8().dimensions()
}

#[test]
fn a_view_shown_again_is_the_same_picture_and_survives_a_restart() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = import(&engine, dir.path(), "a");
    let document = engine.create_document(None, "Kept".into(), vec![page]).unwrap();
    let page = engine.get_document(document.id).unwrap().pages.remove(0).id;
    let small = engine.render_page(page.clone(), 96).unwrap();
    let large = engine.render_page(page.clone(), 640).unwrap();
    assert_eq!(engine.render_page(page.clone(), 96).unwrap(), small);
    assert_eq!(engine.render_page(page.clone(), 640).unwrap(), large);
    drop(engine);
    let engine = open(&dir, 1).unwrap();
    assert_eq!(engine.render_page(page.clone(), 96).unwrap(), small);
    assert_eq!(engine.render_page(page, 640).unwrap(), large);
}

#[test]
fn a_kept_view_follows_every_change_to_its_page() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = import(&engine, dir.path(), "a");
    let document = engine.create_document(None, "Kept".into(), vec![page]).unwrap();
    let page = engine.get_document(document.id).unwrap().pages.remove(0).id;
    let upright = engine.render_page(page.clone(), 96).unwrap();
    let (width, height) = size(&upright);
    assert!(height > width);
    engine.rotate_page(page.clone(), 1).unwrap();
    let turned = engine.render_page(page.clone(), 96).unwrap();
    assert_eq!(size(&turned), (height, width));
    engine
        .add_stroke(page.clone(), "pen".into(), "red".into(), 0.05, vec![0.1, 0.1, 0.9, 0.9])
        .unwrap();
    assert!(engine.render_page(page.clone(), 96).unwrap() != turned);
    engine.rotate_page(page.clone(), 3).unwrap();
    assert_eq!(size(&engine.render_page(page, 96).unwrap()), (width, height));
}

#[test]
fn kept_views_stay_apart_from_the_stored_pages_and_leave_with_them() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let page = import(&engine, dir.path(), "a");
    let document = engine.create_document(None, "Kept".into(), vec![page]).unwrap();
    let page = engine.get_document(document.id.clone()).unwrap().pages.remove(0).id;
    let stored = stored_files(&dir);
    engine.render_page(page.clone(), 96).unwrap();
    engine.render_page(page.clone(), 640).unwrap();
    engine.rotate_page(page.clone(), 1).unwrap();
    engine.render_page(page.clone(), 96).unwrap();
    engine.render_page(page, 640).unwrap();
    assert_eq!(stored_files(&dir), stored);
    assert_eq!(kept(&dir), 2);
    engine.delete_document(document.id).unwrap();
    engine.purge_deleted(None).unwrap();
    assert_eq!(kept(&dir), 0);
}
