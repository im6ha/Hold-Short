import sqlite3
from functools import wraps

import jwt
from flask import Blueprint, current_app, g, jsonify, request

from .db import get_db
from .errors import ApiError
from .google import GoogleIdentity, GoogleTokenError, GoogleUnavailableError
from .rate_limit import rate_limit
from .security import decode_access_token, hash_password, verify_password
from .tokens import IssuedTokens, issue_tokens, revoke_session, rotate_refresh_token
from .validation import NICKNAME_MAX, NICKNAME_MIN, validate_login, validate_registration

bp = Blueprint("auth", __name__, url_prefix="/api/auth")

_USER_COLUMNS = "id, email, nickname, created_at, password_hash, role"


# ---- helpers -------------------------------------------------------------
def _fetch_user(user_id: int):
    return get_db().execute(
        f"SELECT {_USER_COLUMNS} FROM users WHERE id = ?", (user_id,)
    ).fetchone()


def _user_json(row) -> dict:
    """Public representation of a user. Never includes the password hash."""
    providers = (["password"] if row["password_hash"] else []) + [
        identity["provider"]
        for identity in get_db().execute(
            "SELECT provider FROM identities WHERE user_id = ? ORDER BY provider", (row["id"],)
        )
    ]
    return {
        "id": row["id"],
        "email": row["email"],
        "nickname": row["nickname"],
        "role": row["role"],
        "created_at": row["created_at"],
        "providers": providers,
    }


def _session_json(user_row, tokens: IssuedTokens, **extra) -> dict:
    return {
        "access_token": tokens.access_token,
        "refresh_token": tokens.refresh_token,
        "token_type": "Bearer",
        "expires_in": tokens.expires_in,
        "user": _user_json(user_row),
        **extra,
    }


def _json_body() -> dict:
    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        raise ApiError(400, "invalid_json", "Request body must be a JSON object.")
    return data


def _required_string(data: dict, field: str) -> str:
    value = data.get(field)
    if not isinstance(value, str) or not value.strip():
        raise ApiError(
            422, "validation_error", "Please correct the highlighted fields.",
            {field: f"{field} is required."},
        )
    return value.strip()


def admin_required(view):
    """Allows only users whose server-side role is admin."""
    @wraps(view)
    def wrapper(*args, **kwargs):
        user = getattr(g, "current_user", None)
        if user is None:
            raise ApiError(401, "missing_token", "Authentication required.")
        if user["role"] != "admin":
            raise ApiError(403, "admin_required", "Administrator access is required.")
        return view(*args, **kwargs)
    return wrapper


def token_required(view):
    """Requires `Authorization: Bearer <access token>`; sets g.current_user."""

    @wraps(view)
    def wrapper(*args, **kwargs):
        scheme, _, token = request.headers.get("Authorization", "").partition(" ")
        if scheme.lower() != "bearer" or not token.strip():
            raise ApiError(401, "missing_token", "Authentication required.")
        config = current_app.config
        try:
            claims = decode_access_token(
                token.strip(),
                secret=config["SECRET_KEY"],
                issuer=config["JWT_ISSUER"],
                audience=config["JWT_AUDIENCE"],
            )
            user_id = int(claims["sub"])
        except jwt.ExpiredSignatureError:
            # The app reacts to this code by using its refresh token.
            raise ApiError(401, "token_expired", "Your access token has expired.")
        except (jwt.PyJWTError, ValueError):
            raise ApiError(401, "invalid_token", "Invalid authentication token.")

        row = _fetch_user(user_id)
        if row is None:
            raise ApiError(401, "invalid_token", "Invalid authentication token.")
        g.current_user = row
        return view(*args, **kwargs)

    return wrapper


def token_optional(view):
    """Accepts anonymous requests, but validates any supplied bearer token."""
    authenticated_view = token_required(view)

    @wraps(view)
    def wrapper(*args, **kwargs):
        if not request.headers.get("Authorization", "").strip():
            g.current_user = None
            return view(*args, **kwargs)
        return authenticated_view(*args, **kwargs)

    return wrapper


# ---- e-mail + password ---------------------------------------------------
@bp.post("/register")
@rate_limit("REGISTER_ATTEMPTS_PER_MINUTE", "register")
def register():
    clean, errors = validate_registration(_json_body())
    if errors:
        raise ApiError(422, "validation_error", "Please correct the highlighted fields.", errors)

    db = get_db()
    try:
        cursor = db.execute(
            "INSERT INTO users (email, password_hash, nickname) VALUES (?, ?, ?)",
            (clean["email"], hash_password(clean["password"]), clean["nickname"]),
        )
    except sqlite3.IntegrityError:
        # The UNIQUE constraint on email is the single source of truth, which
        # also makes concurrent duplicate registrations safe.
        db.rollback()
        raise ApiError(
            409,
            "email_taken",
            "An account with this email already exists.",
            {"email": "An account with this email already exists."},
        )

    db.execute("INSERT OR IGNORE INTO user_learning_state (user_id) VALUES (?)", (cursor.lastrowid,))
    tokens = issue_tokens(db, cursor.lastrowid)
    db.commit()
    return jsonify(_session_json(_fetch_user(cursor.lastrowid), tokens)), 201


@bp.post("/login")
@rate_limit("LOGIN_ATTEMPTS_PER_MINUTE", "login")
def login():
    clean, errors = validate_login(_json_body())
    if errors:
        raise ApiError(422, "validation_error", "Please correct the highlighted fields.", errors)

    db = get_db()
    row = db.execute(
        f"SELECT {_USER_COLUMNS} FROM users WHERE email = ?", (clean["email"],)
    ).fetchone()

    # Same answer (and similar timing) for "unknown e-mail", "wrong password"
    # and "this account only uses Google".
    password_hash = row["password_hash"] if row is not None else None
    if not verify_password(password_hash, clean["password"]):
        raise ApiError(401, "invalid_credentials", "Incorrect email or password.")

    db.execute("INSERT OR IGNORE INTO user_learning_state (user_id) VALUES (?)", (row["id"],))
    tokens = issue_tokens(db, row["id"])
    db.commit()
    return jsonify(_session_json(row, tokens))


# ---- token refresh / sign-out -------------------------------------------
@bp.post("/refresh")
@rate_limit("REFRESH_ATTEMPTS_PER_MINUTE", "refresh")
def refresh():
    raw_token = _required_string(_json_body(), "refresh_token")
    db = get_db()
    user_id, tokens = rotate_refresh_token(db, raw_token)

    row = _fetch_user(user_id)
    if row is None:  # user deleted while the token was still valid
        raise ApiError(401, "invalid_refresh_token", "Your session is no longer valid. Please sign in again.")
    return jsonify(_session_json(row, tokens))


@bp.post("/logout")
def logout():
    """Revokes the session of the given refresh token. Always answers 200, so
    it cannot be used to probe which tokens exist."""
    raw_token = _json_body().get("refresh_token")
    if isinstance(raw_token, str) and raw_token:
        revoke_session(get_db(), raw_token)
    return jsonify(status="ok")


@bp.get("/me")
@token_required
def me():
    return jsonify(user=_user_json(g.current_user))


# ---- Sign in / register with Google (OpenID Connect) ---------------------
def _nickname_from_google(identity: GoogleIdentity) -> str:
    candidate = (identity.given_name or identity.name or identity.email.split("@")[0]).strip()
    candidate = "".join(ch for ch in candidate if ch.isprintable())[:NICKNAME_MAX].strip()
    return candidate if len(candidate) >= NICKNAME_MIN else "Pilot"


@bp.post("/google")
@rate_limit("GOOGLE_ATTEMPTS_PER_MINUTE", "google")
def google_sign_in():
    """Login *and* registration in one call (find-or-create).

    Body: {"id_token": "<Google ID token>"}.
    Returns 201 for a newly created account, 200 for an existing one.
    """
    verifier = current_app.extensions["google_verifier"]
    if not verifier.enabled:
        raise ApiError(503, "google_not_configured", "Google sign-in is not available on this server.")

    id_token = _required_string(_json_body(), "id_token")
    try:
        identity = verifier.verify(id_token)
    except GoogleTokenError:
        raise ApiError(401, "invalid_google_token", "Google sign-in failed. Please try again.")
    except GoogleUnavailableError:
        raise ApiError(503, "google_unavailable", "Could not reach Google to verify your sign-in. Please try again.")

    db = get_db()
    row = db.execute(
        f"SELECT u.id, u.email, u.nickname, u.created_at, u.password_hash, u.role FROM identities i"
        f" JOIN users u ON u.id = i.user_id WHERE i.provider = 'google' AND i.subject = ?",
        (identity.subject,),
    ).fetchone()

    created = False
    if row is None:
        # Deliberately NOT linked automatically: local e-mails are not verified,
        # so linking by e-mail would let someone who pre-registered a victim's
        # address keep access after the victim signs in with Google.
        if db.execute("SELECT 1 FROM users WHERE email = ?", (identity.email,)).fetchone():
            raise ApiError(
                409,
                "email_in_use",
                "An account with this email already exists. Please sign in with your email and password.",
            )
        try:
            cursor = db.execute(
                "INSERT INTO users (email, password_hash, nickname) VALUES (?, NULL, ?)",
                (identity.email, _nickname_from_google(identity)),
            )
            db.execute(
                "INSERT INTO identities (user_id, provider, subject, email) VALUES (?, 'google', ?, ?)",
                (cursor.lastrowid, identity.subject, identity.email),
            )
        except sqlite3.IntegrityError:
            db.rollback()  # lost a race with a concurrent registration
            raise ApiError(409, "email_in_use", "An account with this email already exists.")
        row = _fetch_user(cursor.lastrowid)
        created = True

    db.execute("INSERT OR IGNORE INTO user_learning_state (user_id) VALUES (?)", (row["id"],))
    tokens = issue_tokens(db, row["id"])
    db.commit()
    return jsonify(_session_json(row, tokens, created=created)), 201 if created else 200
