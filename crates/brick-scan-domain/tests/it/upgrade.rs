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

const BEFORE_WHITEBOARD: usize = 13;
const EARLIER_LOOKS: [&str; 5] = ["original", "shadow_free", "clean_colour", "greyscale", "black_white"];

fn text_of(engine: &Engine, sql: &str) -> String {
    engine
        .store()
        .with(|store| Ok(store.connection().query_row(sql, [], |row| row.get(0)).unwrap()))
        .unwrap()
}

const EVERYTHING_ON_PAGES: [&str; 7] = [
    "SELECT group_concat(id || ':' || position || ':' || look || ':' || quarter_turns || ':' || brightness || ':' \
     || contrast || ':' || ifnull(page_size, '-') || ':' || ifnull(top_right_x, '-') || ':' || width || 'x' || height, \
     '|' ORDER BY position) FROM scan_pages;",
    "SELECT group_concat(page_id || ':' || language || ':' || state || ':' || recogniser_version, '|' ORDER BY page_id) \
     FROM scan_page_text;",
    "SELECT group_concat(page_id || ':' || line_index || ':' || text || ':' || confidence || ':' || box_width, \
     '|' ORDER BY line_index) FROM scan_text_lines;",
    "SELECT group_concat(id || ':' || page_id || ':' || kind || ':' || colour || ':' || ifnull(points, '-') || ':' \
     || ifnull(note, '-') || ':' || drawn_order, '|' ORDER BY id) FROM scan_markings;",
    "SELECT group_concat(page_id || ':' || x || ':' || y || ':' || width || ':' || height, '|') FROM scan_page_trims;",
    "SELECT group_concat(page_id || ':' || ifnull(erase_strokes, '-') || ':' || flatten, '|') FROM scan_page_retouch;",
    "SELECT group_concat(page_id || ':' || paper || ':' || ifnull(back_file_id, '-'), '|') FROM scan_card_sheets;",
];

#[test]
fn upgrading_to_the_whiteboard_look_keeps_every_page_with_its_marks_trims_and_text() {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("scan.db");
    let before: Vec<String> = {
        let old = engine_at(&path, BEFORE_WHITEBOARD);
        old.store()
            .with(|store| {
                let c = store.connection();
                c.execute(
                    "INSERT INTO scan_files VALUES ('f1', 'original_image', 3, ?1, ?2, 'complete', 1);",
                    params![vec![1_u8; 32], "a".repeat(64)],
                )
                .unwrap();
                c.execute(
                    "INSERT INTO scan_documents (id, title, kind, page_count, created_at, changed_at) \
                     VALUES ('d1', 'Lease', 'scanned', 5, 1, 1);",
                    [],
                )
                .unwrap();
                for (position, look) in EARLIER_LOOKS.iter().enumerate() {
                    c.execute(
                        "INSERT INTO scan_pages (id, document_id, position, original_file_id, width, height, look, \
                         quarter_turns, brightness, contrast, page_size) \
                         VALUES (?1, 'd1', ?2, 'f1', 40, 60, ?3, ?4, ?5, ?6, 'a4');",
                        params![
                            format!("p{position}"),
                            position as i64,
                            look,
                            (position % 4) as i64,
                            position as i64 * 10 - 20,
                            15 - position as i64 * 5
                        ],
                    )
                    .unwrap();
                }
                c.execute_batch(
                    "UPDATE scan_pages SET top_left_x = 0.1, top_left_y = 0.1, top_right_x = 0.9, top_right_y = 0.1, \
                         bottom_right_x = 0.9, bottom_right_y = 0.8, bottom_left_x = 0.1, bottom_left_y = 0.8 \
                         WHERE id = 'p1';
                     INSERT INTO scan_page_text VALUES ('p0', 'en', 'done', 'v1', 1);
                     INSERT INTO scan_page_text VALUES ('p3', 'en', 'queued', NULL, 2);
                     INSERT INTO scan_text_lines VALUES ('p0', 0, 'Rent', 0.9, 0.1, 0.1, 0.2, 0.05);
                     INSERT INTO scan_text_lines VALUES ('p0', 1, 'Deposit', 0.8, 0.1, 0.2, 0.3, 0.05);
                     INSERT INTO scan_markings VALUES ('m1', 'p1', 'pen', 'ink', 0.01, '[[0.1,0.2],[0.3,0.4]]', \
                         NULL, NULL, NULL, 0, 1, 1);
                     INSERT INTO scan_markings VALUES ('m2', 'p1', 'note', 'ink', NULL, NULL, 0.5, 0.5, 'Ask', 1, 1, 1);
                     INSERT INTO scan_markings VALUES ('m3', 'p4', 'highlight', 'yellow', 0.03, '[[0.2,0.2]]', \
                         NULL, NULL, NULL, 0, 2, 2);
                     INSERT INTO scan_page_trims VALUES ('p2', 0.1, 0.2, 0.5, 0.6);
                     INSERT INTO scan_page_retouch VALUES ('p3', '[]', 1, NULL, NULL);
                     INSERT INTO scan_card_sheets (page_id, paper) VALUES ('p4', 'letter');",
                )
                .unwrap();
                Ok(())
            })
            .unwrap();
        EVERYTHING_ON_PAGES.iter().map(|sql| text_of(&old, sql)).collect()
    };
    assert!(
        before[0].contains("p4:4:black_white:0:20:-5:a4:-:40x60"),
        "{}",
        before[0]
    );
    let upgraded = engine_at(&path, SCAN_SCHEMA.migrations.len());
    let after: Vec<String> = EVERYTHING_ON_PAGES.iter().map(|sql| text_of(&upgraded, sql)).collect();
    assert_eq!(after, before);
    assert_eq!(count(&upgraded, "SELECT count(*) FROM pragma_foreign_key_check;"), 0);
    assert_eq!(
        count(
            &upgraded,
            "SELECT count(*) FROM sqlite_master WHERE name LIKE '%_kept' OR name LIKE '%_next';"
        ),
        0
    );
    upgraded
        .store()
        .with(|store| {
            let c = store.connection();
            assert_eq!(
                c.execute("UPDATE scan_pages SET look = 'whiteboard' WHERE id = 'p2';", [])
                    .unwrap(),
                1
            );
            assert!(
                c.execute("UPDATE scan_pages SET look = 'sepia' WHERE id = 'p3';", [])
                    .is_err()
            );
            assert_eq!(c.execute("DELETE FROM scan_pages WHERE id = 'p1';", []).unwrap(), 1);
            Ok(())
        })
        .unwrap();
    assert_eq!(count(&upgraded, "SELECT count(*) FROM scan_markings;"), 1);
    assert_eq!(
        text_of(&upgraded, "SELECT look FROM scan_pages WHERE id = 'p2';"),
        "whiteboard"
    );
}
