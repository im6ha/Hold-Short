-- Version 2 -> 3: add server-authoritative user roles and admin-managed incidents.
BEGIN;

ALTER TABLE users ADD COLUMN role TEXT NOT NULL DEFAULT 'regular'
    CHECK (role IN ('admin', 'pro', 'regular'));

CREATE TABLE IF NOT EXISTS incidents (
    id         TEXT PRIMARY KEY,
    payload    TEXT NOT NULL CHECK (json_valid(payload)),
    created_by INTEGER NOT NULL REFERENCES users (id),
    updated_by INTEGER NOT NULL REFERENCES users (id),
    created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
    updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

CREATE INDEX IF NOT EXISTS ix_incidents_updated_at ON incidents (updated_at DESC);

CREATE TABLE IF NOT EXISTS app_metadata (
    key   TEXT PRIMARY KEY,
    value TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS incident_deletions (
    id         TEXT PRIMARY KEY,
    deleted_by INTEGER NOT NULL REFERENCES users (id),
    deleted_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

COMMIT;
