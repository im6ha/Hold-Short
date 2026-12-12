-- Hold Short database, schema version 4.
-- Users have a server-authoritative role. Incident content managed by admins is
-- stored as validated JSON so decision trees and debriefs remain versionable.

CREATE TABLE IF NOT EXISTS users (
    id            INTEGER PRIMARY KEY AUTOINCREMENT,
    email         TEXT NOT NULL COLLATE NOCASE,
    password_hash TEXT,
    nickname      TEXT NOT NULL,
    created_at    TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
    role          TEXT NOT NULL DEFAULT 'regular'
                  CHECK (role IN ('admin', 'pro', 'regular')),

    CONSTRAINT uq_users_email           UNIQUE (email),
    CONSTRAINT ck_users_email_length    CHECK (length(email) BETWEEN 3 AND 254),
    CONSTRAINT ck_users_nickname_length CHECK (length(nickname) BETWEEN 2 AND 30)
);

CREATE TABLE IF NOT EXISTS identities (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id    INTEGER NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    provider   TEXT NOT NULL,
    subject    TEXT NOT NULL,
    email      TEXT,
    created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),

    CONSTRAINT uq_identities_provider_subject UNIQUE (provider, subject),
    CONSTRAINT uq_identities_user_provider    UNIQUE (user_id, provider)
);

CREATE TABLE IF NOT EXISTS refresh_tokens (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id    INTEGER NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    family_id  TEXT NOT NULL,
    token_hash TEXT NOT NULL,
    created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
    expires_at TEXT NOT NULL,
    revoked_at TEXT,

    CONSTRAINT uq_refresh_tokens_hash UNIQUE (token_hash)
);

CREATE INDEX IF NOT EXISTS ix_refresh_tokens_family ON refresh_tokens (family_id);
CREATE INDEX IF NOT EXISTS ix_refresh_tokens_user   ON refresh_tokens (user_id);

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


-- Schema version 4: push devices, cross-device learning progress and reminder state.
CREATE TABLE IF NOT EXISTS devices (
    fcm_token  TEXT PRIMARY KEY,
    user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    platform   TEXT NOT NULL DEFAULT 'unknown',
    created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
    updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);
CREATE INDEX IF NOT EXISTS ix_devices_user ON devices(user_id);

CREATE TABLE IF NOT EXISTS incident_progress (
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    incident_id TEXT NOT NULL,
    chosen_option_ids TEXT NOT NULL DEFAULT '[]' CHECK (json_valid(chosen_option_ids)),
    is_completed INTEGER NOT NULL DEFAULT 0 CHECK (is_completed IN (0, 1)),
    debrief_viewed INTEGER NOT NULL DEFAULT 0 CHECK (debrief_viewed IN (0, 1)),
    updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
    PRIMARY KEY (user_id, incident_id)
);
CREATE INDEX IF NOT EXISTS ix_incident_progress_user ON incident_progress(user_id, is_completed);

CREATE TABLE IF NOT EXISTS user_learning_state (
    user_id INTEGER PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    last_activity_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
    last_reminder_at TEXT,
    notifications_enabled INTEGER NOT NULL DEFAULT 1 CHECK (notifications_enabled IN (0, 1))
);
INSERT OR IGNORE INTO user_learning_state(user_id, last_activity_at)
SELECT id, created_at FROM users;

CREATE TRIGGER IF NOT EXISTS trg_users_learning_state_after_insert
AFTER INSERT ON users
BEGIN
    INSERT OR IGNORE INTO user_learning_state(user_id, last_activity_at)
    VALUES (NEW.id, NEW.created_at);
END;

CREATE TABLE IF NOT EXISTS incident_catalogue (
    incident_id TEXT PRIMARY KEY,
    is_free INTEGER NOT NULL CHECK (is_free IN (0, 1)),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    source TEXT NOT NULL DEFAULT 'client' CHECK (source IN ('admin', 'client')),
    updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);
CREATE INDEX IF NOT EXISTS ix_incident_catalogue_active ON incident_catalogue(is_active, is_free);
