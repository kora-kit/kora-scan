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

CREATE TABLE scan_known_photos (
    photo_id TEXT PRIMARY KEY NOT NULL,
    state TEXT NOT NULL CHECK (state IN ('imported', 'dismissed')),
    marked_at INTEGER NOT NULL
) STRICT, WITHOUT ROWID;
