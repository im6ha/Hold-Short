import os


def _csv(name: str) -> list[str]:
    return [item.strip() for item in os.environ.get(name, "").split(",") if item.strip()]


class Config:
    """Settings read from environment variables (see .env.example)."""

    # Signs the access tokens (HS256). MUST be a long random secret (>= 32 chars).
    SECRET_KEY = os.environ.get("SECRET_KEY")

    # SQLite file. Relative paths are resolved inside the Flask instance folder.
    DATABASE = os.environ.get("DATABASE_PATH", "hold_short.sqlite3")

    # --- JWT -------------------------------------------------------------
    # Access token: short lived, stateless, sent on every API call.
    ACCESS_TOKEN_TTL_SECONDS = int(os.environ.get("ACCESS_TOKEN_TTL_SECONDS", 15 * 60))
    # Refresh token: long lived, stored (hashed) server side, rotated on use.
    REFRESH_TOKEN_TTL_SECONDS = int(os.environ.get("REFRESH_TOKEN_TTL_SECONDS", 30 * 24 * 3600))
    JWT_ISSUER = os.environ.get("JWT_ISSUER", "hold-short-api")
    JWT_AUDIENCE = os.environ.get("JWT_AUDIENCE", "hold-short-app")

    # --- Google / OpenID Connect ----------------------------------------
    # OAuth *web/server* client id(s) accepted as the `aud` of Google ID tokens.
    # Comma separated. Empty = Google sign-in disabled (503).
    GOOGLE_CLIENT_IDS = _csv("GOOGLE_CLIENT_IDS")

    # --- Brute-force protection (per client IP, per minute) --------------
    RATELIMIT_ENABLED = os.environ.get("RATELIMIT_ENABLED", "1") != "0"
    LOGIN_ATTEMPTS_PER_MINUTE = int(os.environ.get("LOGIN_ATTEMPTS_PER_MINUTE", 10))
    REGISTER_ATTEMPTS_PER_MINUTE = int(os.environ.get("REGISTER_ATTEMPTS_PER_MINUTE", 5))
    REFRESH_ATTEMPTS_PER_MINUTE = int(os.environ.get("REFRESH_ATTEMPTS_PER_MINUTE", 30))
    GOOGLE_ATTEMPTS_PER_MINUTE = int(os.environ.get("GOOGLE_ATTEMPTS_PER_MINUTE", 10))

    # Firebase Cloud Messaging (optional). Use a service-account file or ADC.
    FIREBASE_PROJECT_ID = os.environ.get("FIREBASE_PROJECT_ID", "")
    FIREBASE_SERVICE_ACCOUNT_FILE = os.environ.get("FIREBASE_SERVICE_ACCOUNT_FILE", "") or None

    # Incident authoring includes nested decision trees and debriefs.
    MAX_CONTENT_LENGTH = 256 * 1024

    # Known demo credentials are never seeded unless explicitly enabled.
    ALLOW_DEMO_SEEDING = os.environ.get("ALLOW_DEMO_SEEDING", "0") == "1"

    JSON_SORT_KEYS = False
