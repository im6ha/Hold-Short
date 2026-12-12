"""Password hashing and token primitives (no Flask, no database)."""
import hashlib
import secrets
import uuid
from datetime import datetime, timedelta, timezone

import jwt
from werkzeug.security import check_password_hash, generate_password_hash

JWT_ALGORITHM = "HS256"
ACCESS_TOKEN_TYPE = "access"

# Verified when the e-mail is unknown or the account has no password, so those
# cases take about as long as a wrong password (no timing side channel).
_DUMMY_HASH = generate_password_hash("not-a-real-password")


# ---- passwords ----------------------------------------------------------
def hash_password(password: str) -> str:
    """Salted hash (Werkzeug default: scrypt)."""
    return generate_password_hash(password)


def verify_password(password_hash: str | None, password: str) -> bool:
    matches = check_password_hash(password_hash or _DUMMY_HASH, password)
    return matches and password_hash is not None


# ---- time ---------------------------------------------------------------
def utc_now() -> datetime:
    return datetime.now(timezone.utc)


def to_iso(moment: datetime) -> str:
    """Same format as the schema defaults, so strings compare chronologically."""
    return moment.astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.") + (
        f"{moment.microsecond // 1000:03d}Z"
    )


# ---- access token (JWT) -------------------------------------------------
def create_access_token(
    user_id: int, *, secret: str, ttl_seconds: int, issuer: str, audience: str
) -> str:
    now = utc_now()
    payload = {
        "iss": issuer,
        "aud": audience,
        "sub": str(user_id),
        "iat": now,
        "exp": now + timedelta(seconds=ttl_seconds),
        "jti": uuid.uuid4().hex,
        "typ": ACCESS_TOKEN_TYPE,
    }
    return jwt.encode(payload, secret, algorithm=JWT_ALGORITHM)


def decode_access_token(token: str, *, secret: str, issuer: str, audience: str) -> dict:
    """Validates signature, algorithm, issuer, audience, expiry and token type.

    Raises jwt.ExpiredSignatureError (expired) or another jwt.PyJWTError.
    """
    claims = jwt.decode(
        token,
        secret,
        algorithms=[JWT_ALGORITHM],  # pinned: never trust the header's `alg`
        issuer=issuer,
        audience=audience,
        options={"require": ["iss", "aud", "sub", "iat", "exp", "jti"]},
    )
    if claims.get("typ") != ACCESS_TOKEN_TYPE:
        raise jwt.InvalidTokenError("Not an access token")
    return claims


# ---- refresh token (opaque) ---------------------------------------------
def new_refresh_token() -> str:
    """384 bits of randomness. Only its hash is stored server side."""
    return secrets.token_urlsafe(48)


def hash_refresh_token(token: str) -> str:
    # A fast hash is fine: the input is high-entropy random, not a password.
    return hashlib.sha256(token.encode("utf-8")).hexdigest()
