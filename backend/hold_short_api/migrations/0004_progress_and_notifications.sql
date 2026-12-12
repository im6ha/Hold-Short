-- Cross-device learning progress, device registrations and reminder scheduling.
CREATE TABLE IF NOT EXISTS devices (
    fcm_token  TEXT PRIMARY KEY,
    user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    platform   TEXT NOT NULL DEFAULT 'unknown',
    created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
    updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);
CREATE INDEX IF NOT EXISTS ix_devices_user ON devices(user_id);

CREATE TABLE IF NOT EXISTS incident_progress (
    user_id           INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    incident_id       TEXT NOT NULL,
    chosen_option_ids TEXT NOT NULL DEFAULT '[]' CHECK (json_valid(chosen_option_ids)),
    is_completed      INTEGER NOT NULL DEFAULT 0 CHECK (is_completed IN (0, 1)),
    debrief_viewed    INTEGER NOT NULL DEFAULT 0 CHECK (debrief_viewed IN (0, 1)),
    updated_at        TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
    PRIMARY KEY (user_id, incident_id)
);
CREATE INDEX IF NOT EXISTS ix_incident_progress_user ON incident_progress(user_id, is_completed);

CREATE TABLE IF NOT EXISTS user_learning_state (
    user_id                INTEGER PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    last_activity_at       TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
    last_reminder_at       TEXT,
    notifications_enabled  INTEGER NOT NULL DEFAULT 1 CHECK (notifications_enabled IN (0, 1))
);
INSERT OR IGNORE INTO user_learning_state(user_id, last_activity_at)
SELECT id, created_at FROM users;

CREATE TRIGGER IF NOT EXISTS trg_users_learning_state_after_insert
AFTER INSERT ON users
BEGIN
    INSERT OR IGNORE INTO user_learning_state(user_id, last_activity_at)
    VALUES (NEW.id, NEW.created_at);
END;

-- This catalogue also contains bundled incidents whose full content is shipped
-- in the Flutter app. It is used only for progress validation and reminders.
CREATE TABLE IF NOT EXISTS incident_catalogue (
    incident_id TEXT PRIMARY KEY,
    is_free     INTEGER NOT NULL CHECK (is_free IN (0, 1)),
    is_active   INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    source      TEXT NOT NULL DEFAULT 'client' CHECK (source IN ('admin', 'client')),
    updated_at  TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);
CREATE INDEX IF NOT EXISTS ix_incident_catalogue_active ON incident_catalogue(is_active, is_free);
