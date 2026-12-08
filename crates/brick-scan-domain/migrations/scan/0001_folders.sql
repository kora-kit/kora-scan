CREATE TABLE scan_folders (
    id TEXT PRIMARY KEY NOT NULL,
    name TEXT NOT NULL,
    created_at INTEGER NOT NULL
) STRICT;

CREATE UNIQUE INDEX scan_folders_name ON scan_folders (name COLLATE NOCASE);
