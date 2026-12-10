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
        CHECK (look IN ('original', 'shadow_free', 'clean_colour', 'greyscale', 'black_white', 'whiteboard')),
    quarter_turns INTEGER NOT NULL DEFAULT 0 CHECK (quarter_turns BETWEEN 0 AND 3),
    rendered_file_id TEXT REFERENCES scan_files (id) ON DELETE SET NULL,
    thumbnail_file_id TEXT REFERENCES scan_files (id) ON DELETE SET NULL,
    page_size TEXT CHECK (page_size IN ('a4', 'letter', 'id_1', 'id_3')),
    brightness INTEGER NOT NULL DEFAULT 0 CHECK (brightness BETWEEN -100 AND 100),
    contrast INTEGER NOT NULL DEFAULT 0 CHECK (contrast BETWEEN -100 AND 100),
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
    look, quarter_turns, rendered_file_id, thumbnail_file_id, page_size, brightness, contrast
)
SELECT
    id, document_id, position, state, original_file_id, source_page_index, width, height,
    top_left_x, top_left_y, top_right_x, top_right_y, bottom_right_x, bottom_right_y, bottom_left_x, bottom_left_y,
    look, quarter_turns, rendered_file_id, thumbnail_file_id, page_size, brightness, contrast
FROM scan_pages;

CREATE TABLE scan_page_text_kept AS SELECT * FROM scan_page_text;
CREATE TABLE scan_text_lines_kept AS SELECT * FROM scan_text_lines;
CREATE TABLE scan_card_sheets_kept AS SELECT * FROM scan_card_sheets;
CREATE TABLE scan_page_retouch_kept AS SELECT * FROM scan_page_retouch;
CREATE TABLE scan_markings_kept AS SELECT * FROM scan_markings;
CREATE TABLE scan_page_trims_kept AS SELECT * FROM scan_page_trims;
DROP TABLE scan_text_lines;
DROP TABLE scan_page_text;
DROP TABLE scan_card_sheets;
DROP TABLE scan_page_retouch;
DROP TABLE scan_markings;
DROP TABLE scan_page_trims;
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

CREATE TABLE scan_card_sheets (
    page_id TEXT PRIMARY KEY NOT NULL REFERENCES scan_pages (id) ON DELETE CASCADE,
    paper TEXT NOT NULL CHECK (paper IN ('a4', 'letter')),
    back_file_id TEXT REFERENCES scan_files (id) ON DELETE RESTRICT,
    back_width INTEGER CHECK (back_width > 0),
    back_height INTEGER CHECK (back_height > 0),
    back_top_left_x REAL,
    back_top_left_y REAL,
    back_top_right_x REAL,
    back_top_right_y REAL,
    back_bottom_right_x REAL,
    back_bottom_right_y REAL,
    back_bottom_left_x REAL,
    back_bottom_left_y REAL,
    CHECK ((back_file_id IS NULL) = (back_width IS NULL) AND (back_file_id IS NULL) = (back_height IS NULL)),
    CHECK (back_file_id IS NOT NULL OR back_top_left_x IS NULL),
    CHECK (
        (back_top_left_x IS NULL AND back_top_left_y IS NULL AND back_top_right_x IS NULL AND back_top_right_y IS NULL
            AND back_bottom_right_x IS NULL AND back_bottom_right_y IS NULL
            AND back_bottom_left_x IS NULL AND back_bottom_left_y IS NULL)
        OR
        (back_top_left_x IS NOT NULL AND back_top_left_y IS NOT NULL AND back_top_right_x IS NOT NULL
            AND back_top_right_y IS NOT NULL AND back_bottom_right_x IS NOT NULL AND back_bottom_right_y IS NOT NULL
            AND back_bottom_left_x IS NOT NULL AND back_bottom_left_y IS NOT NULL)
    )
) STRICT;

CREATE INDEX scan_card_sheets_back ON scan_card_sheets (back_file_id);

CREATE TABLE scan_page_retouch (
    page_id TEXT PRIMARY KEY NOT NULL REFERENCES scan_pages (id) ON DELETE CASCADE,
    erase_strokes TEXT,
    flatten INTEGER NOT NULL DEFAULT 0 CHECK (flatten IN (0, 1)),
    flatten_surface TEXT,
    flatten_engine TEXT,
    CHECK ((flatten_surface IS NULL) = (flatten_engine IS NULL))
) STRICT;

CREATE TABLE scan_markings (
    id TEXT PRIMARY KEY NOT NULL,
    page_id TEXT NOT NULL REFERENCES scan_pages (id) ON DELETE CASCADE,
    kind TEXT NOT NULL CHECK (kind IN ('pen', 'highlight', 'note')),
    colour TEXT NOT NULL,
    width REAL CHECK (width > 0.0),
    points TEXT,
    x REAL CHECK (x BETWEEN 0.0 AND 1.0),
    y REAL CHECK (y BETWEEN 0.0 AND 1.0),
    note TEXT,
    drawn_order INTEGER NOT NULL,
    created_at INTEGER NOT NULL,
    changed_at INTEGER NOT NULL,
    CHECK ((kind = 'note') = (note IS NOT NULL)),
    CHECK ((kind = 'note') = (x IS NOT NULL)),
    CHECK ((kind = 'note') = (y IS NOT NULL)),
    CHECK ((kind = 'note') = (points IS NULL)),
    CHECK ((kind = 'note') = (width IS NULL))
) STRICT;

CREATE INDEX scan_markings_page ON scan_markings (page_id, drawn_order);

CREATE TABLE scan_page_trims (
    page_id TEXT PRIMARY KEY NOT NULL REFERENCES scan_pages (id) ON DELETE CASCADE,
    x REAL NOT NULL CHECK (x BETWEEN 0.0 AND 1.0),
    y REAL NOT NULL CHECK (y BETWEEN 0.0 AND 1.0),
    width REAL NOT NULL CHECK (width > 0.0 AND width <= 1.0),
    height REAL NOT NULL CHECK (height > 0.0 AND height <= 1.0),
    CHECK (x + width <= 1.000001),
    CHECK (y + height <= 1.000001)
) STRICT;

INSERT INTO scan_page_text SELECT * FROM scan_page_text_kept;
INSERT INTO scan_text_lines SELECT * FROM scan_text_lines_kept;
INSERT INTO scan_card_sheets SELECT * FROM scan_card_sheets_kept;
INSERT INTO scan_page_retouch SELECT * FROM scan_page_retouch_kept;
INSERT INTO scan_markings SELECT * FROM scan_markings_kept;
INSERT INTO scan_page_trims SELECT * FROM scan_page_trims_kept;
DROP TABLE scan_page_trims_kept;
DROP TABLE scan_markings_kept;
DROP TABLE scan_page_retouch_kept;
DROP TABLE scan_card_sheets_kept;
DROP TABLE scan_text_lines_kept;
DROP TABLE scan_page_text_kept;
