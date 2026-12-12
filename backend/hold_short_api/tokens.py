"""Sessions: issuing, rotating and revoking token pairs."""
import sqlite3
import uuid
from dataclasses import dataclass
from datetime import timedelta

from flask import current_app

from .errors import ApiError
from .security import (
    create_access_token,
    hash_refresh_token,
    new_refresh_token,
    to_iso,
    utc_now,
)


@dataclass(frozen=True)
class IssuedTokens:
    access_token: str
    refresh_token: str
    expires_in: int


def issue_tokens(db: sqlite3.Connection, user_id: int, family_id: str | None = None) -> IssuedTokens:
    """New access token + new refresh token (a new session unless `family_id` is given).

    The caller commits the transaction.
    """
    config = current_app.config
    now = utc_now()
    refresh_token = new_refresh_token()

    db.execute(
        "INSERT INTO refresh_tokens (user_id, family_id, token_hash, created_at, expires_at)"
        " VALUES (?, ?, ?, ?, ?)",
        (
            user_id,
            family_id or uuid.uuid4().hex,
            hash_refresh_token(refresh_token),
            to_iso(now),
            to_iso(now + timedelta(seconds=config["REFRESH_TOKEN_TTL_SECONDS"])),
        ),
    )
    # Housekeeping: forget this user's tokens that expired more than a day ago.
    db.execute(
        "DELETE FROM refresh_tokens WHERE user_id = ? AND expires_at < ?",
        (user_id, to_iso(now - timedelta(days=1))),
    )

    access_token = create_access_token(
        user_id,
        secret=config["SECRET_KEY"],
        ttl_seconds=config["ACCESS_TOKEN_TTL_SECONDS"],
        issuer=config["JWT_ISSUER"],
        audience=config["JWT_AUDIENCE"],
    )
    return IssuedTokens(access_token, refresh_token, config["ACCESS_TOKEN_TTL_SECONDS"])


def revoke_family(db: sqlite3.Connection, family_id: str) -> None:
    db.execute(
        "UPDATE refresh_tokens SET revoked_at = COALESCE(revoked_at, ?) WHERE family_id = ?",
        (to_iso(utc_now()), family_id),
    )


def rotate_refresh_token(db: sqlite3.Connection, raw_token: str) -> tuple[int, IssuedTokens]:
    """Exchanges a refresh token for a new pair. Returns (user_id, tokens).

    Each refresh token works exactly once. Presenting an already-used token
    means it was probably stolen (or the client replayed it), so the whole
    session (token family) is revoked and the user has to sign in again.
    """
    row = db.execute(
        "SELECT id, user_id, family_id, expires_at, revoked_at FROM refresh_tokens"
        " WHERE token_hash = ?",
        (hash_refresh_token(raw_token),),
    ).fetchone()
    if row is None:
        raise ApiError(401, "invalid_refresh_token", "Your session is no longer valid. Please sign in again.")

    now = to_iso(utc_now())

    if row["revoked_at"] is not None:
        return _reuse_detected(db, row["family_id"])

    if row["expires_at"] <= now:
        raise ApiError(401, "refresh_token_expired", "Your session has expired. Please sign in again.")

    # Atomic compare-and-set: of two concurrent requests with the same token
    # only one can win; the other is treated as a replay.
    cursor = db.execute(
        "UPDATE refresh_tokens SET revoked_at = ? WHERE id = ? AND revoked_at IS NULL",
        (now, row["id"]),
    )
    if cursor.rowcount != 1:
        return _reuse_detected(db, row["family_id"])

    tokens = issue_tokens(db, row["user_id"], family_id=row["family_id"])
    db.commit()
    return row["user_id"], tokens


def _reuse_detected(db: sqlite3.Connection, family_id: str):
    revoke_family(db, family_id)
    db.commit()
    raise ApiError(
        401,
        "refresh_token_reused",
        "Your session is no longer valid. Please sign in again.",
    )


def revoke_session(db: sqlite3.Connection, raw_token: str) -> None:
    """Sign-out: revokes the whole session the token belongs to. Idempotent."""
    row = db.execute(
        "SELECT family_id FROM refresh_tokens WHERE token_hash = ?",
        (hash_refresh_token(raw_token),),
    ).fetchone()
    if row is not None:
        revoke_family(db, row["family_id"])
        db.commit()
