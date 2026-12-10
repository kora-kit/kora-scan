CREATE TABLE scan_signatures (
    id TEXT PRIMARY KEY NOT NULL,
    drawing_file_id TEXT NOT NULL REFERENCES scan_files (id) ON DELETE RESTRICT,
    width INTEGER NOT NULL CHECK (width > 0),
    height INTEGER NOT NULL CHECK (height > 0),
    created_at INTEGER NOT NULL
) STRICT;

CREATE INDEX scan_signatures_newest ON scan_signatures (created_at DESC);
