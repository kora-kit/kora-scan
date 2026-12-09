CREATE TABLE scan_pages_next (
    id TEXT PRIMARY KEY NOT NULL,
    document_id TEXT NOT NULL REFERENCES scan_documents (id) ON DELETE CASCADE,
    position INTEGER NOT NULL,
    state TEXT NOT NULL DEFAULT 'live' CHECK (state IN ('live', 'deleted_undoable')),
    original_file_id TEXT REFERENCES scan_files (id) ON DELETE RESTRICT,
    source_page_index INTEGER CHECK (source_page_index >= 0),
    width INTEGER NOT NULL CHECK (width > 0),
    height INTEGER NOT NULL CHECK (height > 0),
    top_left_x REAL,
    top_left_y REAL,
    top_right_x REAL,
    top_right_y REAL,
    bottom_right_x REAL,
    bottom_right_y REAL,
    bottom_left_x REAL,
    bottom_left_y REAL,
    look TEXT NOT NULL DEFAULT 'original'
        CHECK (look IN ('original', 'shadow_free', 'clean_colour', 'greyscale', 'black_white')),
    quarter_turns INTEGER NOT NULL DEFAULT 0 CHECK (quarter_turns BETWEEN 0 AND 3),
    rendered_file_id TEXT REFERENCES scan_files (id) ON DELETE SET NULL,
    thumbnail_file_id TEXT REFERENCES scan_files (id) ON DELETE SET NULL,
    page_size TEXT CHECK (page_size IN ('a4', 'letter', 'id_1', 'id_3')),
    CHECK ((original_file_id IS NULL) <> (source_page_index IS NULL)),
    CHECK (page_size IS NULL OR original_file_id IS NOT NULL),
    CHECK (
        (top_left_x IS NULL AND top_left_y IS NULL AND top_right_x IS NULL AND top_right_y IS NULL
            AND bottom_right_x IS NULL AND bottom_right_y IS NULL AND bottom_left_x IS NULL AND bottom_left_y IS NULL)
        OR
        (top_left_x IS NOT NULL AND top_left_y IS NOT NULL AND top_right_x IS NOT NULL AND top_right_y IS NOT NULL
            AND bottom_right_x IS NOT NULL AND bottom_right_y IS NOT NULL AND bottom_left_x IS NOT NULL AND bottom_left_y IS NOT NULL)
    )
) STRICT;

INSERT INTO scan_pages_next (
    id, document_id, position, state, original_file_id, source_page_index, width, height,
    top_left_x, top_left_y, top_right_x, top_right_y, bottom_right_x, bottom_right_y, bottom_left_x, bottom_left_y,
    look, quarter_turns, rendered_file_id, thumbnail_file_id
)
SELECT
    id, document_id, position, state, original_file_id, source_page_index, width, height,
    top_left_x, top_left_y, top_right_x, top_right_y, bottom_right_x, bottom_right_y, bottom_left_x, bottom_left_y,
    look, quarter_turns, rendered_file_id, thumbnail_file_id
FROM scan_pages;

CREATE TABLE scan_page_text_kept AS SELECT * FROM scan_page_text;
CREATE TABLE scan_text_lines_kept AS SELECT * FROM scan_text_lines;
DROP TABLE scan_text_lines;
DROP TABLE scan_page_text;
DROP TABLE scan_pages;
ALTER TABLE scan_pages_next RENAME TO scan_pages;
CREATE UNIQUE INDEX scan_pages_position ON scan_pages (document_id, position);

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

INSERT INTO scan_page_text SELECT * FROM scan_page_text_kept;
INSERT INTO scan_text_lines SELECT * FROM scan_text_lines_kept;
DROP TABLE scan_text_lines_kept;
DROP TABLE scan_page_text_kept;
