use std::io::Read;
use std::path::{Path, PathBuf};

use brick_scan_domain::api::engine::ScanEngine;
use brick_scan_domain::api::types::{ScanInkPoint, ScanNewPage};
use serde_json::Value;

use crate::documents::page_png;
use crate::open;

struct Library {
    filed: String,
    loose: String,
    folder: String,
    first_png: PathBuf,
}

fn library(engine: &ScanEngine, dir: &Path) -> Library {
    let folder = engine.create_folder("Taxes".into()).unwrap().id;
    let first_png = page_png(dir, "a", 10);
    let page = |path: &Path| {
        let imported = engine.import_image(path.to_string_lossy().into_owned()).unwrap();
        ScanNewPage {
            file_id: imported.file_id,
            corners: imported.detected,
            look: "greyscale".into(),
            quarter_turns: 1,
        }
    };
    let filed = engine
        .create_document(
            Some(folder.clone()),
            "Return 2026".into(),
            vec![page(&first_png), page(&page_png(dir, "b", 20))],
        )
        .unwrap()
        .id;
    let loose = engine
        .create_document(None, "Receipt".into(), vec![page(&page_png(dir, "c", 30))])
        .unwrap()
        .id;
    engine
        .save_signature(
            vec![vec![
                ScanInkPoint {
                    x: 0.0,
                    y: 0.0,
                    pressure: 0.5,
                },
                ScanInkPoint {
                    x: 50.0,
                    y: 10.0,
                    pressure: 0.5,
                },
            ]],
            4.0,
        )
        .unwrap();
    Library {
        filed,
        loose,
        folder,
        first_png,
    }
}

fn entries(path: &Path) -> Vec<(String, Vec<u8>)> {
    let mut zip = zip::ZipArchive::new(std::fs::File::open(path).unwrap()).unwrap();
    (0..zip.len())
        .map(|i| {
            let mut entry = zip.by_index(i).unwrap();
            let mut bytes = Vec::new();
            entry.read_to_end(&mut bytes).unwrap();
            (entry.name().unwrap().into_owned(), bytes)
        })
        .collect()
}

fn json(entries: &[(String, Vec<u8>)], name: &str) -> Value {
    let (_, bytes) = entries.iter().find(|(n, _)| n == name).unwrap();
    serde_json::from_slice(bytes).unwrap()
}

#[test]
fn an_archive_of_everything_is_open_files_with_a_manifest_first() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let lib = library(&engine, dir.path());
    let out = dir.path().join("all.brickscan.zip");
    let summary = engine
        .export_archive(engine.new_ticket(), None, true, out.to_string_lossy().into_owned())
        .unwrap();
    assert_eq!(
        (summary.folders, summary.documents, summary.pages, summary.signatures),
        (1, 2, 3, 1)
    );
    let entries = entries(&out);
    assert_eq!(entries[0].0, "manifest.json");
    let manifest = json(&entries, "manifest.json");
    assert_eq!(manifest["format"], "brick-scan-archive");
    assert_eq!(manifest["version"], 1);
    assert_eq!(manifest["folders"][0]["name"], "Taxes");
    let document = json(&entries, &format!("documents/{}/document.json", lib.filed));
    assert_eq!(document["title"], "Return 2026");
    assert_eq!(document["folder_id"], lib.folder.as_str());
    assert_eq!(document["pages"].as_array().unwrap().len(), 2);
    assert_eq!(document["pages"][0]["look"], "greyscale");
    assert_eq!(document["pages"][0]["quarter_turns"], 1);
    let first = document["pages"][0]["file"].as_str().unwrap();
    let (_, original) = entries
        .iter()
        .find(|(n, _)| *n == format!("documents/{}/{first}", lib.filed))
        .unwrap();
    assert_eq!(original, &std::fs::read(&lib.first_png).unwrap());
    let (_, pdf) = entries
        .iter()
        .find(|(n, _)| *n == format!("documents/{}/export.pdf", lib.loose))
        .unwrap();
    assert_eq!(lopdf::Document::load_mem(pdf).unwrap().get_pages().len(), 1);
    assert!(
        entries
            .iter()
            .any(|(n, _)| n.starts_with("signatures/") && n.ends_with(".png"))
    );
    assert!(entries.iter().all(|(n, _)| !n.contains("..") && !n.starts_with('/')));
}

#[test]
fn choosing_a_folder_leaves_out_documents_elsewhere() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let lib = library(&engine, dir.path());
    let out = dir.path().join("taxes.brickscan.zip");
    let summary = engine
        .export_archive(
            engine.new_ticket(),
            Some(vec![lib.folder]),
            false,
            out.to_string_lossy().into_owned(),
        )
        .unwrap();
    assert_eq!(summary.documents, 1);
    let names: Vec<String> = entries(&out).into_iter().map(|(n, _)| n).collect();
    assert!(names.iter().any(|n| n.contains(&lib.filed)));
    assert!(!names.iter().any(|n| n.contains(&lib.loose)));
}

#[test]
fn a_cancelled_or_refused_archive_leaves_no_file() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    library(&engine, dir.path());
    let out = dir.path().join("all.brickscan.zip");
    let ticket = engine.new_ticket();
    engine.cancel_ticket(ticket);
    let cancelled = engine.export_archive(ticket, None, true, out.to_string_lossy().into_owned());
    assert_eq!(cancelled.unwrap_err().code, "command.cancelled");
    let missing = engine.export_archive(
        engine.new_ticket(),
        Some(vec!["gone".into()]),
        true,
        out.to_string_lossy().into_owned(),
    );
    assert_eq!(missing.unwrap_err().code, "scan.folder.not_found");
    assert_eq!(
        std::fs::read_dir(dir.path())
            .unwrap()
            .filter(|e| { e.as_ref().unwrap().file_name().to_string_lossy().contains("brickscan") })
            .count(),
        0
    );
}

fn export_all(engine: &ScanEngine, dir: &Path) -> PathBuf {
    let out = dir.join("all.brickscan.zip");
    engine
        .export_archive(engine.new_ticket(), None, true, out.to_string_lossy().into_owned())
        .unwrap();
    out
}

type Shape = (Option<String>, String, Vec<(String, u8, bool)>);

fn shape(engine: &ScanEngine) -> Vec<Shape> {
    let folders = engine.list_folders().unwrap();
    let mut documents: Vec<Shape> = Vec::new();
    let mut scopes: Vec<Option<String>> = folders.iter().map(|f| Some(f.id.clone())).collect();
    scopes.push(None);
    for scope in scopes {
        let name = scope
            .as_ref()
            .and_then(|id| folders.iter().find(|f| &f.id == id).map(|f| f.name.clone()));
        for document in engine.list_documents(scope.clone()).unwrap() {
            if scope.is_none() && document.folder_id.is_some() {
                continue;
            }
            let detail = engine.get_document(document.id).unwrap();
            let pages = detail
                .pages
                .iter()
                .map(|p| (p.look.clone(), p.quarter_turns, p.corners.is_some()))
                .collect();
            documents.push((name.clone(), detail.document.title, pages));
        }
    }
    documents.sort();
    documents
}

#[test]
fn importing_everything_into_an_empty_app_gives_the_same_library() {
    let source_dir = tempfile::tempdir().unwrap();
    let source = open(&source_dir, 1).unwrap();
    library(&source, source_dir.path());
    let archive = export_all(&source, source_dir.path());
    let target_dir = tempfile::tempdir().unwrap();
    let target = open(&target_dir, 2).unwrap();
    let info = target.inspect_archive(archive.to_string_lossy().into_owned()).unwrap();
    assert_eq!(
        (info.version, info.documents, info.pages, info.signatures),
        (1, 2, 3, 1)
    );
    let report = target
        .import_archive(target.new_ticket(), archive.to_string_lossy().into_owned())
        .unwrap();
    assert!(report.refused.is_empty());
    assert_eq!((report.folders_created, report.documents, report.pages), (1, 2, 3));
    assert_eq!(shape(&target), shape(&source));
    assert_eq!(target.list_signatures().unwrap().len(), 1);
}

#[test]
fn importing_the_same_archive_twice_adds_copies_and_keeps_what_was_there() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    library(&engine, dir.path());
    let before = shape(&engine);
    let archive = export_all(&engine, dir.path());
    for _ in 0..2 {
        engine
            .import_archive(engine.new_ticket(), archive.to_string_lossy().into_owned())
            .unwrap();
    }
    let after = shape(&engine);
    assert_eq!(after.len(), before.len() * 3);
    assert!(before.iter().all(|d| after.iter().filter(|a| *a == d).count() == 3));
    assert_eq!(engine.list_folders().unwrap().len(), 1);
}

fn handmade(dir: &Path, entries: &[(&str, &[u8])]) -> String {
    let path = dir.join("made.brickscan.zip");
    let mut zip = zip::ZipWriter::new(std::fs::File::create(&path).unwrap());
    for (name, bytes) in entries {
        zip.start_file(*name, zip::write::SimpleFileOptions::default()).unwrap();
        std::io::Write::write_all(&mut zip, bytes).unwrap();
    }
    zip.finish().unwrap();
    path.to_string_lossy().into_owned()
}

fn library_bytes(dir: &Path) -> Vec<(String, u64)> {
    let mut files: Vec<(String, u64)> = walk(dir)
        .into_iter()
        .filter(|p| !p.to_string_lossy().contains("made.brickscan"))
        .map(|p| (p.to_string_lossy().into_owned(), std::fs::metadata(&p).unwrap().len()))
        .collect();
    files.sort();
    files
}

fn walk(dir: &Path) -> Vec<PathBuf> {
    std::fs::read_dir(dir)
        .unwrap()
        .flat_map(|e| {
            let path = e.unwrap().path();
            if path.is_dir() { walk(&path) } else { vec![path] }
        })
        .collect()
}

const NEWER: &[u8] = br#"{"format":"brick-scan-archive","version":2,"writer":"Brick Scan 9.0.0"}"#;

#[test]
fn an_archive_from_a_newer_version_is_refused_before_anything_changes() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    library(&engine, dir.path());
    let before = library_bytes(dir.path());
    let path = handmade(dir.path(), &[("manifest.json", NEWER)]);
    assert_eq!(
        engine.inspect_archive(path.clone()).unwrap_err().code,
        "scan.data.newer_version"
    );
    let refused = engine.import_archive(engine.new_ticket(), path).unwrap_err();
    assert_eq!(refused.code, "scan.data.newer_version");
    assert_eq!(library_bytes(dir.path()), before);
}

#[test]
fn an_archive_with_a_path_leaving_its_root_is_refused_and_nothing_is_written() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let archive = export_all(&engine, dir.path());
    let manifest = entries(&archive).remove(0).1;
    let before = library_bytes(dir.path());
    let path = handmade(
        dir.path(),
        &[("manifest.json", &manifest), ("documents/../../escape.txt", b"x")],
    );
    let refused = engine.import_archive(engine.new_ticket(), path).unwrap_err();
    assert_eq!(refused.code, "scan.data.damaged");
    assert_eq!(library_bytes(dir.path()), before);
}

#[test]
fn a_file_that_is_not_an_archive_of_this_app_is_named_as_such() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let other = handmade(
        dir.path(),
        &[("manifest.json", br#"{"format":"something-else","version":1}"#)],
    );
    assert_eq!(
        engine.inspect_archive(other).unwrap_err().code,
        "scan.data.not_an_archive"
    );
    let text = dir.path().join("notes.txt");
    std::fs::write(&text, b"hello").unwrap();
    let plain = engine.inspect_archive(text.to_string_lossy().into_owned());
    assert_eq!(plain.unwrap_err().code, "scan.data.not_an_archive");
}

#[test]
fn a_cancelled_import_keeps_finished_documents_and_reports_it_stopped() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    library(&engine, dir.path());
    let archive = export_all(&engine, dir.path());
    let target_dir = tempfile::tempdir().unwrap();
    let target = open(&target_dir, 2).unwrap();
    let ticket = target.new_ticket();
    target.cancel_ticket(ticket);
    let report = target
        .import_archive(ticket, archive.to_string_lossy().into_owned())
        .unwrap();
    assert!(report.cancelled);
    assert_eq!(report.documents, 0);
    assert!(shape(&target).is_empty());
}

#[test]
fn a_page_size_preset_survives_the_archive() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let library = library(&engine, dir.path());
    let page = engine.get_document(library.loose).unwrap().pages.remove(0);
    engine.set_page_size(page.id, Some("id_3".into())).unwrap();
    let archive = export_all(&engine, dir.path());
    let other = tempfile::tempdir().unwrap();
    let target = open(&other, 2).unwrap();
    target
        .import_archive(target.new_ticket(), archive.to_string_lossy().into_owned())
        .unwrap();
    let sizes: Vec<Option<String>> = target
        .list_documents(None)
        .unwrap()
        .into_iter()
        .flat_map(|d| target.get_document(d.id).unwrap().pages)
        .map(|p| p.page_size)
        .collect();
    assert_eq!(sizes, [Some("id_3".to_owned())]);
}

fn paths(engine: &ScanEngine) -> Vec<String> {
    let folders = engine.list_folders().unwrap();
    let path_of = |id: &str| {
        let mut parts = Vec::new();
        let mut at = folders.iter().find(|f| f.id == id);
        while let Some(folder) = at {
            parts.insert(0, folder.name.clone());
            at = folder
                .parent_id
                .as_deref()
                .and_then(|p| folders.iter().find(|f| f.id == p));
        }
        parts.join("/")
    };
    let mut found: Vec<String> = folders.iter().map(|f| path_of(&f.id)).collect();
    found.sort();
    found
}

#[test]
fn the_archive_keeps_the_folder_tree_and_where_each_document_sits_in_it() {
    let source_dir = tempfile::tempdir().unwrap();
    let source = open(&source_dir, 1).unwrap();
    let lib = library(&source, source_dir.path());
    let inner = source
        .create_folder_in("Quarter one".into(), Some(lib.folder.clone()))
        .unwrap()
        .id;
    source.create_folder_in("Taxes".into(), Some(inner.clone())).unwrap();
    source.move_documents(vec![lib.filed], Some(inner)).unwrap();
    let archive = export_all(&source, source_dir.path());
    let target_dir = tempfile::tempdir().unwrap();
    let target = open(&target_dir, 2).unwrap();
    target
        .import_archive(target.new_ticket(), archive.to_string_lossy().into_owned())
        .unwrap();
    assert_eq!(paths(&target), paths(&source));
    let in_quarter = target
        .list_folders()
        .unwrap()
        .into_iter()
        .find(|f| f.name == "Quarter one")
        .unwrap();
    assert_eq!(in_quarter.document_count, 1);
}

#[test]
fn the_archive_keeps_pins_and_whether_a_title_is_still_the_default() {
    let source_dir = tempfile::tempdir().unwrap();
    let source = open(&source_dir, 1).unwrap();
    let lib = library(&source, source_dir.path());
    source.pin_documents(vec![lib.loose.clone()], true).unwrap();
    let defaulted = source
        .create_document_with_default_title(
            None,
            "Scan 9 Dec, 1 page".into(),
            vec![crate::documents::import(&source, source_dir.path(), "d")],
        )
        .unwrap();
    let archive = export_all(&source, source_dir.path());
    let target_dir = tempfile::tempdir().unwrap();
    let target = open(&target_dir, 2).unwrap();
    target
        .import_archive(target.new_ticket(), archive.to_string_lossy().into_owned())
        .unwrap();
    let marks = |engine: &ScanEngine| {
        let mut found: Vec<(String, bool, bool)> = engine
            .list_documents(None)
            .unwrap()
            .into_iter()
            .chain(
                engine
                    .list_documents(Some(engine.list_folders().unwrap()[0].id.clone()))
                    .unwrap(),
            )
            .map(|d| (d.title, d.pinned_at.is_some(), d.title_is_default))
            .collect();
        found.sort();
        found
    };
    assert_eq!(marks(&target), marks(&source));
    assert!(marks(&target).contains(&(defaulted.title, false, true)));
    assert!(marks(&target).iter().any(|(_, pinned, _)| *pinned));
}
