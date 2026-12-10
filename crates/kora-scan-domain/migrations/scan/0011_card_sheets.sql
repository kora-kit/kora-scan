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
