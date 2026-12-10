CREATE TABLE scan_documents (
    id TEXT PRIMARY KEY NOT NULL,
    folder_id TEXT REFERENCES scan_folders (id) ON DELETE RESTRICT,
    title TEXT NOT NULL CHECK (length(title) BETWEEN 1 AND 320),
    kind TEXT NOT NULL CHECK (kind IN ('scanned', 'imported_pdf')),
    source_pdf_file_id TEXT REFERENCES scan_files (id) ON DELETE RESTRICT,
    page_count INTEGER NOT NULL CHECK (page_count BETWEEN 0 AND 500),
    created_at INTEGER NOT NULL,
    changed_at INTEGER NOT NULL,
    CHECK ((kind = 'imported_pdf') = (source_pdf_file_id IS NOT NULL)),
    CHECK (kind = 'imported_pdf' OR page_count <= 200)
) STRICT;

CREATE INDEX scan_documents_folder ON scan_documents (folder_id, changed_at);
