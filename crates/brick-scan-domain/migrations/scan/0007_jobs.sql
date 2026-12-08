CREATE TABLE scan_jobs (
    id TEXT PRIMARY KEY NOT NULL,
    kind TEXT NOT NULL,
    target_id TEXT NOT NULL,
    state TEXT NOT NULL CHECK (state IN ('queued', 'running', 'done', 'cancelled', 'failed')),
    finished_units INTEGER NOT NULL DEFAULT 0 CHECK (finished_units >= 0),
    total_units INTEGER NOT NULL CHECK (total_units >= 0),
    created_at INTEGER NOT NULL,
    changed_at INTEGER NOT NULL,
    CHECK (finished_units <= total_units)
) STRICT;

CREATE UNIQUE INDEX scan_jobs_one_running_per_target ON scan_jobs (kind, target_id) WHERE state IN ('queued', 'running');
