# Hold Short API (Flask)

Registration and login (e-mail + password, and Google / OpenID Connect) issuing **JWT** access tokens with
rotating refresh tokens. Python 3.11+, Flask, SQLite.
Design rationale and every technical decision: [`../docs/AUTHENTICATION.md`](../docs/AUTHENTICATION.md).

```bash
cd backend
python -m venv .venv && source .venv/bin/activate      # Windows: .venv\Scripts\activate
pip install -r requirements.txt
export SECRET_KEY=$(python -c "import secrets; print(secrets.token_hex(32))")
export GOOGLE_CLIENT_IDS=<your OAuth *Web* client id>   # optional; without it /google answers 503
python run.py                                           # http://0.0.0.0:5000
```

Tests (after installing `requirements.txt`): `python -m unittest discover -s tests -t . -v`

Settings are environment variables (see `.env.example`): `SECRET_KEY` (>= 32 chars), `DATABASE_PATH`,
`ACCESS_TOKEN_TTL_SECONDS`, `REFRESH_TOKEN_TTL_SECONDS`, `JWT_ISSUER`, `JWT_AUDIENCE`, `GOOGLE_CLIENT_IDS`,
the `*_ATTEMPTS_PER_MINUTE` rate limits, and optional Firebase settings `FIREBASE_PROJECT_ID` / `FIREBASE_SERVICE_ACCOUNT_FILE`. The SQLite file is created in `backend/instance/`; older databases are upgraded automatically on start (`flask --app run init-db` does the same by hand).

### Development sample accounts

Three sample users can be added explicitly to a development database. Demo seeding is disabled by default;
set `ALLOW_DEMO_SEEDING=1` before running the command. On Windows PowerShell, use `$env:ALLOW_DEMO_SEEDING="1"`
before the same command:

```bash
ALLOW_DEMO_SEEDING=1 flask --app run seed-demo-users
```

| Role | Email | Password |
|---|---|---|
| Admin | `admin@holdshort.local` | `AdminDemo123!` |
| Pro | `pro@holdshort.local` | `ProDemo123!` |
| Regular | `pilot@holdshort.local` | `PilotDemo123!` |

The command is idempotent and does not change existing accounts. These fixed credentials are for local testing only;
never enable demo seeding or use these accounts on a public/production server. Public registration and Google sign-in
always create `regular` accounts. Only trusted server-side operations can assign `admin` or `pro` roles. The public incident catalogue filters Pro-only content for anonymous and regular users; Pro/admin bearer tokens receive the full catalogue.

To change an existing account's role in a local development database, use trusted SQLite access (run from `backend/`):

```bash
sqlite3 instance/hold_short.sqlite3 "UPDATE users SET role = 'pro' WHERE email = 'someone@example.com';"
```

Use `admin` instead of `pro` only for an account you intend to trust with incident-management access.

## Table scheme (schema version 4, `hold_short_api/schema.sql`)

```sql
users (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  email         TEXT NOT NULL COLLATE NOCASE,      -- UNIQUE, case-insensitive
  password_hash TEXT,                              -- scrypt hash; NULL for Google-only accounts
  nickname      TEXT NOT NULL,                     -- NOT unique (2-30 chars)
  created_at    TEXT NOT NULL DEFAULT (...),
  role          TEXT NOT NULL DEFAULT 'regular'    -- 'admin', 'pro' or 'regular' (added in v3)
)

identities (                                       -- links a user to an OpenID Connect provider
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  provider   TEXT NOT NULL,                        -- 'google'
  subject    TEXT NOT NULL,                        -- Google's stable user id (the `sub` claim)
  email      TEXT,
  created_at TEXT NOT NULL DEFAULT (...),
  UNIQUE (provider, subject), UNIQUE (user_id, provider)
)

incidents (                                        -- admin-managed scenarios; nested decisions/debrief in validated JSON
  id         TEXT PRIMARY KEY,
  payload    TEXT NOT NULL CHECK (json_valid(payload)),
  created_by INTEGER NOT NULL REFERENCES users(id),
  updated_by INTEGER NOT NULL REFERENCES users(id),
  created_at TEXT NOT NULL DEFAULT (...),
  updated_at TEXT NOT NULL DEFAULT (...)
)
app_metadata (key TEXT PRIMARY KEY, value TEXT NOT NULL) -- one-time bundled-incident import flag
incident_deletions (id TEXT PRIMARY KEY, deleted_by INTEGER NOT NULL REFERENCES users(id), deleted_at TEXT)

refresh_tokens (                                   -- one row per issued refresh token
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  family_id  TEXT NOT NULL,                        -- all tokens of one login session
  token_hash TEXT NOT NULL UNIQUE,                 -- SHA-256 of the token; the token itself is never stored
  created_at TEXT NOT NULL DEFAULT (...),
  expires_at TEXT NOT NULL,
  revoked_at TEXT                                  -- set when used (rotated) or the session is revoked
)
devices (fcm_token TEXT PRIMARY KEY, user_id INTEGER REFERENCES users(id), platform TEXT, created_at, updated_at)
incident_progress (user_id, incident_id, chosen_option_ids JSON, is_completed, debrief_viewed, updated_at)
user_learning_state (user_id PRIMARY KEY, last_activity_at, last_reminder_at, notifications_enabled)
incident_catalogue (incident_id PRIMARY KEY, is_free, is_active, source, updated_at)
```

* `email` uniqueness is enforced by the database (safe under concurrent registrations); `nickname` has no unique
  constraint or index, so users may share one.
* Version 1 (previous release) had only `users` with `password_hash NOT NULL`; version 2 added Google identities and
  refresh tokens; version 3 added roles and incidents; version 4 adds device registrations, incident progress, reminder
  scheduling state, and the incident catalogue used to calculate completion. Existing accounts are preserved.
* PostgreSQL equivalent: `email CITEXT UNIQUE`, `BIGINT GENERATED ALWAYS AS IDENTITY`, `TIMESTAMPTZ`.

## API

Bodies are JSON. Errors: `{"error": {"code": "...", "message": "...", "fields": {"email": "..."}}}`.
Every endpoint that signs a user in answers

```json
{"access_token": "<JWT>", "refresh_token": "<opaque>", "token_type": "Bearer", "expires_in": 900,
 "user": {"id": 1, "email": "ann@example.com", "nickname": "Maverick", "role": "regular", "created_at": "...", "providers": ["password"]}}
```

| Endpoint | Body | Success | Errors |
|---|---|---|---|
| `POST /api/auth/register` | `email`, `password` (8-128), `nickname` (2-30) | `201` token response | `422 validation_error` (per field), `409 email_taken`, `429` |
| `POST /api/auth/login` | `email`, `password` | `200` token response | `401 invalid_credentials` (same for unknown e-mail / wrong password / Google-only account), `422`, `429` |
| `POST /api/auth/google` | `id_token` (Google ID token) | `201` new account / `200` existing, token response + `"created": true/false` | `401 invalid_google_token`, `409 email_in_use`, `503 google_not_configured` / `google_unavailable`, `422`, `429` |
| `POST /api/auth/refresh` | `refresh_token` | `200` **new** token response (the old refresh token is now dead) | `401 invalid_refresh_token` / `refresh_token_expired` / `refresh_token_reused` (whole session revoked), `429` |
| `POST /api/auth/logout` | `refresh_token` | `200 {"status":"ok"}` (always, idempotent) | |
| `GET /api/auth/me` | header `Authorization: Bearer <access token>` | `200 {"user": {...}}` including role | `401 missing_token` / `token_expired` (-> call `/refresh`) / `invalid_token` |
| `GET /api/incidents` | optional bearer token | `200 {"incidents": [...], "locked_ids": [...], "removed_ids": [...]}`; anonymous/regular sees free content plus locked IDs, Pro/admin sees all | `401` for an invalid supplied token |
| `GET /api/incidents/<id>` | optional bearer token | `200 {"incident": {...}}` when entitled | `404 incident_not_found` when absent or Pro-locked |
| `GET /api/admin/dashboard` | admin bearer token | user and incident totals by role | `401` / `403 admin_required` |
| `POST /api/admin/incidents/bootstrap` | admin bearer token + `incidents` array | one-time import of bundled app scenarios | `401` / `403` / `422` |
| `GET /api/admin/incidents` | admin bearer token | all managed incidents | `401` / `403` |
| `POST /api/admin/incidents` | admin bearer token + incident JSON | `201 {"incident": {...}}` | `422 validation_error`, `409 incident_id_taken` |
| `PUT /api/admin/incidents/<id>` | admin bearer token + complete incident JSON | `200 {"incident": {...}}` | `422`, `404 incident_not_found` |
| `DELETE /api/admin/incidents/<id>` | admin bearer token | `200 {"status":"deleted"}` | `404 incident_not_found` |
| `POST /api/devices` | `token`, `platform` | `200 {"status":"registered"}` | `401`, `422` |
| `POST /api/devices/unregister` | `token` | `200 {"status":"unregistered"}` | `401`, `422` |
| `POST /api/notifications/preferences` | `enabled` | `200 {"enabled": true/false}` | `401`, `422` |
| `POST /api/progress/catalogue` | incident ID / `is_free` manifest + `removed_ids` | `200 {"status":"synced"}` | `401`, `422` |
| `GET /api/progress` | | `200 {"progress":[...]}` | `401` |
| `PUT /api/progress/<id>` | `chosen_option_ids`, `is_completed`, `debrief_viewed` | `200 {"status":"saved"}` | `401`, `404`, `422` |
| `GET /api/health` | | `200 {"status":"ok"}` | |

```bash
curl -X POST http://127.0.0.1:5000/api/auth/register -H 'Content-Type: application/json' \
     -d '{"email":"ann@example.com","password":"supersecret1","nickname":"Maverick"}'
```

## Security notes

* Passwords: salted scrypt (Werkzeug). Unknown e-mail / no-password accounts still run a dummy hash check, so timing
  does not reveal which accounts exist.
* Access JWT: HS256 pinned; `iss`, `aud`, `exp`, `iat`, `sub`, `jti` and `typ=access` are all required.
* Refresh tokens: random, stored hashed, single use, rotated; replaying one revokes the whole session.
* Google ID tokens: RS256 only, `kid` must be a Google key, `aud` must be one of `GOOGLE_CLIENT_IDS`, issuer, expiry and
  `email_verified` are checked; keys are cached and refreshed on rotation.
* A Google login is **not** merged into an existing password account with the same e-mail (see D13 in the design doc).
* Roles are read from the database on every authenticated request. Client-supplied roles are ignored during registration;
  only admins may create, edit or delete incidents. To promote an existing account locally, update its `users.role`
  value with trusted database access; do not expose role assignment through public registration.
* Incident payloads are validated server-side (including nested decision options and debrief content); the public
  catalogue endpoint exposes published incident content without exposing author IDs or credentials.
* Rate limiting is in process memory per IP; use a shared store behind several workers/proxies.
* Use HTTPS in production (`python run.py` is the development server only).

## Firebase Cloud Messaging and reminders

Set `FIREBASE_PROJECT_ID` and `FIREBASE_SERVICE_ACCOUNT_FILE` (or use Application Default Credentials) to enable FCM. The service account key must remain on the backend and must never be bundled with the Flutter app. New incident creation sends an immediate push to users eligible for that incident's free/Pro tier. Device tokens are registered through `/api/devices` and removed on sign-out.

The `send-learning-reminders` Flask CLI command checks each regular/Pro user's completed incidents and sends a reminder after three days without learning activity / a previous reminder. Regular users are evaluated against free incidents; Pro users against all active incidents. Schedule the command daily (cron or a managed scheduler); no in-process timer is used, so it works with multiple Flask workers and restarts. See [`../docs/FIREBASE_SETUP.md`](../docs/FIREBASE_SETUP.md) for app configuration and the scheduler example.

The API now persists cross-device replay progress in `incident_progress`. The Flutter app persists its offline cache in SQLite (`cached_incidents`, `incident_progress`) and syncs local-first progress when online.
