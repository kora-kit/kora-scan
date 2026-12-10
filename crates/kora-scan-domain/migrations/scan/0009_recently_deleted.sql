ALTER TABLE scan_documents ADD COLUMN deleted_at INTEGER;
ALTER TABLE scan_documents ADD COLUMN deleted_from_folder_id TEXT;

CREATE INDEX scan_documents_deleted ON scan_documents (deleted_at) WHERE deleted_at IS NOT NULL;
