use brick_engine::{Migration, SchemaSet};

pub const SCAN_SCHEMA: SchemaSet = SchemaSet {
    namespace: "scan",
    migrations: &[Migration {
        version: 1,
        name: "folders",
        sql: include_str!("../migrations/scan/0001_folders.sql"),
    }],
    lock: include_str!("../migrations/scan/schema.lock"),
};
