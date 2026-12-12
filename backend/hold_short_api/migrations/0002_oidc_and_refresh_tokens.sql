-- Version 1 -> 2.
--  * users.password_hash becomes nullable (Google-only accounts). SQLite cannot
--    drop a NOT NULL constraint, so the table is rebuilt (the documented way).
--  * adds identities and refresh_tokens.
PRAGMA foreign_keys = OFF;
BEGIN;

CREATE TABLE users_new (
    id            INTEGER PRIMARY KEY AUTOINCREMENT,
    email         TEXT NOT NULL COLLATE NOCASE,
    password_hash TEXT,
    nickname      TEXT NOT NULL,
    created_at    TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),

    CONSTRAINT uq_users_email           UNIQUE (email),
    CONSTRAINT ck_users_email_length    CHECK (length(email) BETWEEN 3 AND 254),
    CONSTRAINT ck_users_nickname_length CHECK (length(nickname) BETWEEN 2 AND 30)
);

INSERT INTO users_new (id, email, password_hash, nickname, created_at)
SELECT id, email, password_hash, nickname, created_at FROM users;

DROP TABLE users;
ALTER TABLE users_new RENAME TO users;

CREATE TABLE identities (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id    INTEGER NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    provider   TEXT NOT NULL,
    subject    TEXT NOT NULL,
    email      TEXT,
    created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),

    CONSTRAINT uq_identities_provider_subject UNIQUE (provider, subject),
    CONSTRAINT uq_identities_user_provider    UNIQUE (user_id, provider)
);

CREATE TABLE refresh_tokens (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id    INTEGER NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    family_id  TEXT NOT NULL,
    token_hash TEXT NOT NULL,
    created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
    expires_at TEXT NOT NULL,
    revoked_at TEXT,

    CONSTRAINT uq_refresh_tokens_hash UNIQUE (token_hash)
);

CREATE INDEX ix_refresh_tokens_family ON refresh_tokens (family_id);
CREATE INDEX ix_refresh_tokens_user   ON refresh_tokens (user_id);

COMMIT;
PRAGMA foreign_keys = ON;
