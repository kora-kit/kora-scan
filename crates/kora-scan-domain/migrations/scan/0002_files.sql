CREATE TABLE scan_files (
    id TEXT PRIMARY KEY NOT NULL,
    kind TEXT NOT NULL CHECK (kind IN ('original_image', 'rendered_image', 'thumbnail', 'pdf', 'signature_drawing')),
    byte_size INTEGER NOT NULL CHECK (byte_size >= 0),
    file_key BLOB NOT NULL CHECK (length(file_key) = 32),
    ciphertext_sha256 TEXT NOT NULL CHECK (length(ciphertext_sha256) = 64),
    state TEXT NOT NULL CHECK (state IN ('writing', 'complete', 'orphaned')),
    created_at INTEGER NOT NULL
) STRICT;

CREATE INDEX scan_files_state ON scan_files (state) WHERE state <> 'complete';
