use brick_engine::sql::params;
use brick_engine::{Engine, SchemaSet, StorageKey};
use brick_scan_domain::SCAN_SCHEMA;
use brick_scan_domain::api::engine::ScanEngine;

const BEFORE_LOOKS_AND_SIZES: usize = 9;

fn engine_at(path: &std::path::Path, migrations: usize) -> Engine {
    let lock_end = SCAN_SCHEMA
        .lock
        .match_indices('\n')
        .nth(migrations - 1)
        .map_or(SCAN_SCHEMA.lock.len(), |(at, _)| at + 1);
    let schema = SchemaSet {
        migrations: &SCAN_SCHEMA.migrations[..migrations],
        lock: &SCAN_SCHEMA.lock[..lock_end],
        ..SCAN_SCHEMA
    };
    Engine::builder()
        .schema(schema)
        .open(path, &StorageKey::from_bytes(&[7; 32]).unwrap())
        .unwrap()
}

fn count(engine: &Engine, sql: &str) -> i64 {
    engine
        .store()
        .with(|store| Ok(store.connection().query_row(sql, [], |row| row.get(0)).unwrap()))
        .unwrap()
}

#[test]
fn upgrading_keeps_every_page_and_its_recognised_text() {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("scan.db");
    {
        let old = engine_at(&path, BEFORE_LOOKS_AND_SIZES);
        old.store()
            .with(|store| {
                let c = store.connection();
                c.execute(
                    "INSERT INTO scan_files VALUES ('f1', 'original_image', 3, ?1, ?2, 'complete', 1);",
                    params![vec![1_u8; 32], "a".repeat(64)],
                ).unwrap();
                c.execute(
                    "INSERT INTO scan_documents (id, title, kind, page_count, created_at, changed_at) \
                     VALUES ('d1', 'Lease', 'scanned', 1, 1, 1);",
                    [],
                ).unwrap();
                c.execute(
                    "INSERT INTO scan_pages (id, document_id, position, original_file_id, width, height, look, quarter_turns) \
                     VALUES ('p1', 'd1', 0, 'f1', 40, 60, 'greyscale', 3);",
                    [],
                ).unwrap();
                c.execute(
                    "INSERT INTO scan_page_text VALUES ('p1', 'en', 'done', 'v1', 1);",
                    [],
                ).unwrap();
                c.execute(
                    "INSERT INTO scan_text_lines VALUES ('p1', 0, 'Rent', 0.9, 0.1, 0.1, 0.2, 0.05);",
                    [],
                ).unwrap();
                Ok(())
            })
            .unwrap();
    }
    {
        let engine = ScanEngine::open(path.to_string_lossy().into_owned(), vec![7; 32]).unwrap();
        let page = engine.get_document("d1".into()).unwrap().pages.remove(0);
        assert_eq!(
            (page.look.as_str(), page.quarter_turns, page.width),
            ("greyscale", 3, 40)
        );
    }
    let upgraded = engine_at(&path, SCAN_SCHEMA.migrations.len());
    assert_eq!(
        count(&upgraded, "SELECT count(*) FROM scan_text_lines WHERE page_id = 'p1';"),
        1
    );
    assert_eq!(
        count(&upgraded, "SELECT count(*) FROM scan_page_text WHERE state = 'done';"),
        1
    );
    assert_eq!(count(&upgraded, "SELECT count(*) FROM pragma_foreign_key_check;"), 0);
}
