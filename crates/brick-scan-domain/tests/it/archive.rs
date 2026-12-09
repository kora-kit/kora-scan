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
