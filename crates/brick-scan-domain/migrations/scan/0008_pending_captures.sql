CREATE TABLE scan_pending_captures (
    file_id TEXT PRIMARY KEY NOT NULL REFERENCES scan_files (id) ON DELETE CASCADE,
    folder_id TEXT REFERENCES scan_folders (id) ON DELETE SET NULL,
    position INTEGER NOT NULL CHECK (position >= 0),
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
    captured_at INTEGER NOT NULL,
    CHECK (
        (top_left_x IS NULL AND top_left_y IS NULL AND top_right_x IS NULL AND top_right_y IS NULL
            AND bottom_right_x IS NULL AND bottom_right_y IS NULL AND bottom_left_x IS NULL AND bottom_left_y IS NULL)
        OR
        (top_left_x IS NOT NULL AND top_left_y IS NOT NULL AND top_right_x IS NOT NULL AND top_right_y IS NOT NULL
            AND bottom_right_x IS NOT NULL AND bottom_right_y IS NOT NULL AND bottom_left_x IS NOT NULL AND bottom_left_y IS NOT NULL)
    )
) STRICT;

CREATE UNIQUE INDEX scan_pending_captures_position ON scan_pending_captures (position);
