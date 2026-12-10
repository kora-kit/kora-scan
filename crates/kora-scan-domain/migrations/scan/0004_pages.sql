CREATE TABLE scan_pages (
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
    look TEXT NOT NULL DEFAULT 'original' CHECK (look IN ('original', 'clean_colour', 'greyscale', 'black_white')),
    quarter_turns INTEGER NOT NULL DEFAULT 0 CHECK (quarter_turns BETWEEN 0 AND 3),
    rendered_file_id TEXT REFERENCES scan_files (id) ON DELETE SET NULL,
    thumbnail_file_id TEXT REFERENCES scan_files (id) ON DELETE SET NULL,
    CHECK ((original_file_id IS NULL) <> (source_page_index IS NULL)),
    CHECK (
        (top_left_x IS NULL AND top_left_y IS NULL AND top_right_x IS NULL AND top_right_y IS NULL
            AND bottom_right_x IS NULL AND bottom_right_y IS NULL AND bottom_left_x IS NULL AND bottom_left_y IS NULL)
        OR
        (top_left_x IS NOT NULL AND top_left_y IS NOT NULL AND top_right_x IS NOT NULL AND top_right_y IS NOT NULL
            AND bottom_right_x IS NOT NULL AND bottom_right_y IS NOT NULL AND bottom_left_x IS NOT NULL AND bottom_left_y IS NOT NULL)
    )
) STRICT;

CREATE UNIQUE INDEX scan_pages_position ON scan_pages (document_id, position);
