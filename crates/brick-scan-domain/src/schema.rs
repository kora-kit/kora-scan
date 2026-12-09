use brick_engine::{Migration, SchemaSet};

pub const SCAN_SCHEMA: SchemaSet = SchemaSet {
    namespace: "scan",
    migrations: &[
        Migration {
            version: 1,
            name: "folders",
            sql: include_str!("../migrations/scan/0001_folders.sql"),
        },
        Migration {
            version: 2,
            name: "files",
            sql: include_str!("../migrations/scan/0002_files.sql"),
        },
        Migration {
            version: 3,
            name: "documents",
            sql: include_str!("../migrations/scan/0003_documents.sql"),
        },
        Migration {
            version: 4,
            name: "pages",
            sql: include_str!("../migrations/scan/0004_pages.sql"),
        },
        Migration {
            version: 5,
            name: "text",
            sql: include_str!("../migrations/scan/0005_text.sql"),
        },
        Migration {
            version: 6,
            name: "signatures",
            sql: include_str!("../migrations/scan/0006_signatures.sql"),
        },
        Migration {
            version: 7,
            name: "jobs",
            sql: include_str!("../migrations/scan/0007_jobs.sql"),
        },
        Migration {
            version: 8,
            name: "pending_captures",
            sql: include_str!("../migrations/scan/0008_pending_captures.sql"),
        },
        Migration {
            version: 9,
            name: "recently_deleted",
            sql: include_str!("../migrations/scan/0009_recently_deleted.sql"),
        },
        Migration {
            version: 10,
            name: "page_looks_and_sizes",
            sql: include_str!("../migrations/scan/0010_page_looks_and_sizes.sql"),
        },
        Migration {
            version: 11,
            name: "card_sheets",
            sql: include_str!("../migrations/scan/0011_card_sheets.sql"),
        },
        Migration {
            version: 12,
            name: "retouch_and_markings",
            sql: include_str!("../migrations/scan/0012_retouch_and_markings.sql"),
        },
        Migration {
            version: 13,
            name: "nesting_pins_and_adjustments",
            sql: include_str!("../migrations/scan/0013_nesting_pins_and_adjustments.sql"),
        },
        Migration {
            version: 14,
            name: "whiteboard_look",
            sql: include_str!("../migrations/scan/0014_whiteboard_look.sql"),
        },
    ],
    lock: include_str!("../migrations/scan/schema.lock"),
};
