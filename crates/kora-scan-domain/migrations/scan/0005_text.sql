CREATE TABLE scan_page_text (
    page_id TEXT PRIMARY KEY NOT NULL REFERENCES scan_pages (id) ON DELETE CASCADE,
    language TEXT NOT NULL,
    state TEXT NOT NULL CHECK (state IN ('queued', 'running', 'done', 'cancelled', 'failed')),
    recogniser_version TEXT,
    changed_at INTEGER NOT NULL
) STRICT;

CREATE INDEX scan_page_text_unfinished ON scan_page_text (state) WHERE state IN ('queued', 'running');

CREATE TABLE scan_text_lines (
    page_id TEXT NOT NULL REFERENCES scan_page_text (page_id) ON DELETE CASCADE,
    line_index INTEGER NOT NULL CHECK (line_index >= 0),
    text TEXT NOT NULL,
    confidence REAL NOT NULL CHECK (confidence BETWEEN 0.0 AND 1.0),
    box_x REAL NOT NULL,
    box_y REAL NOT NULL,
    box_width REAL NOT NULL CHECK (box_width >= 0.0),
    box_height REAL NOT NULL CHECK (box_height >= 0.0),
    PRIMARY KEY (page_id, line_index)
) STRICT, WITHOUT ROWID;

CREATE VIRTUAL TABLE scan_search USING fts5 (
    document_id UNINDEXED,
    page_id UNINDEXED,
    source UNINDEXED,
    normalised_text,
    tokenize = 'unicode61 remove_diacritics 2'
);
