ALTER TABLE scan_folders ADD COLUMN parent_id TEXT REFERENCES scan_folders (id) ON DELETE RESTRICT;

DROP INDEX scan_folders_name;
CREATE UNIQUE INDEX scan_folders_name ON scan_folders (ifnull(parent_id, ''), name COLLATE NOCASE);
CREATE INDEX scan_folders_parent ON scan_folders (parent_id);

ALTER TABLE scan_documents ADD COLUMN pinned_at INTEGER;
ALTER TABLE scan_documents ADD COLUMN title_is_default INTEGER NOT NULL DEFAULT 0 CHECK (title_is_default IN (0, 1));

CREATE INDEX scan_documents_pinned ON scan_documents (pinned_at) WHERE pinned_at IS NOT NULL;

ALTER TABLE scan_pages ADD COLUMN brightness INTEGER NOT NULL DEFAULT 0 CHECK (brightness BETWEEN -100 AND 100);
ALTER TABLE scan_pages ADD COLUMN contrast INTEGER NOT NULL DEFAULT 0 CHECK (contrast BETWEEN -100 AND 100);

CREATE TABLE scan_page_trims (
    page_id TEXT PRIMARY KEY NOT NULL REFERENCES scan_pages (id) ON DELETE CASCADE,
    x REAL NOT NULL CHECK (x BETWEEN 0.0 AND 1.0),
    y REAL NOT NULL CHECK (y BETWEEN 0.0 AND 1.0),
    width REAL NOT NULL CHECK (width > 0.0 AND width <= 1.0),
    height REAL NOT NULL CHECK (height > 0.0 AND height <= 1.0),
    CHECK (x + width <= 1.000001),
    CHECK (y + height <= 1.000001)
) STRICT;

ALTER TABLE scan_pending_captures ADD COLUMN state TEXT NOT NULL DEFAULT 'live' CHECK (state IN ('live', 'deleted_undoable'));
