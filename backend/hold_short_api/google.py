"""Verification of Google OpenID Connect ID tokens.

The mobile app signs the user in with Google and sends the resulting ID token
(a JWT signed by Google with RS256) to `POST /api/auth/google`. We never trust
the app: the token is verified here against Google's published public keys.
"""
import json
import threading
import time
import urllib.error
import urllib.request
from dataclasses import dataclass

import jwt

GOOGLE_JWKS_URL = "https://www.googleapis.com/oauth2/v3/certs"
GOOGLE_ISSUERS = ("https://accounts.google.com", "accounts.google.com")
_MAX_TOKEN_LENGTH = 4096


class GoogleTokenError(Exception):
    """The ID token is invalid, expired, for another app, or unverified."""


class GoogleUnavailableError(Exception):
    """Google's signing keys could not be fetched (network problem)."""


@dataclass(frozen=True)
class GoogleIdentity:
    subject: str  # stable, unique Google account id (the `sub` claim)
    email: str  # lower-cased, always verified by Google
    name: str | None
    given_name: str | None


def fetch_google_jwks() -> dict:
    """Downloads Google's current signing keys (JWK Set)."""
    try:
        with urllib.request.urlopen(GOOGLE_JWKS_URL, timeout=5) as response:  # noqa: S310
            if response.status != 200:
                raise GoogleUnavailableError(f"JWKS HTTP {response.status}")
            return json.loads(response.read().decode("utf-8"))
    except (urllib.error.URLError, TimeoutError, ValueError, OSError) as error:
        raise GoogleUnavailableError(str(error)) from error


class JwksCache:
    """Caches Google's public keys by `kid`.

    * refreshed after `ttl` seconds
    * refreshed early (at most every `min_refresh_interval` seconds) when a
      token names an unknown `kid`, which is what a key rotation looks like
    * if a refresh fails, the keys we already have keep being used
    """

    def __init__(self, fetch=fetch_google_jwks, ttl=3600.0, min_refresh_interval=30.0, clock=time.monotonic):
        self._fetch = fetch
        self._ttl = ttl
        self._min_refresh_interval = min_refresh_interval
        self._clock = clock
        self._keys: dict | None = None
        self._fetched_at = 0.0
        self._lock = threading.Lock()

    def get_key(self, kid: str):
        with self._lock:
            now = self._clock()
            expired = self._keys is None or now - self._fetched_at > self._ttl
            unknown = self._keys is not None and kid not in self._keys
            if expired or (unknown and now - self._fetched_at >= self._min_refresh_interval):
                try:
                    self._refresh(now)
                except GoogleUnavailableError:
                    if self._keys is None or kid not in self._keys:
                        raise
            key = (self._keys or {}).get(kid)
        if key is None:
            raise GoogleTokenError("Unknown signing key")
        return key

    def _refresh(self, now: float) -> None:
        keys = {}
        for jwk in self._fetch().get("keys", []):
            try:
                keys[jwk["kid"]] = jwt.PyJWK(jwk).key
            except (KeyError, jwt.PyJWTError):
                continue  # unsupported key type: ignore
        self._keys = keys
        self._fetched_at = now


class GoogleVerifier:
    def __init__(self, client_ids: list[str], jwks: JwksCache | None = None, leeway: int = 10):
        self._client_ids = list(client_ids)
        self._jwks = jwks or JwksCache()
        self._leeway = leeway

    @property
    def enabled(self) -> bool:
        return bool(self._client_ids)

    def verify(self, id_token: str) -> GoogleIdentity:
        """Returns the verified identity or raises GoogleTokenError /
        GoogleUnavailableError."""
        if not isinstance(id_token, str) or not id_token or len(id_token) > _MAX_TOKEN_LENGTH:
            raise GoogleTokenError("Malformed token")

        try:
            header = jwt.get_unverified_header(id_token)
        except jwt.PyJWTError as error:
            raise GoogleTokenError("Malformed token") from error
        # Pin the algorithm (blocks "alg: none" and HS256-with-public-key tricks).
        if header.get("alg") != "RS256" or not header.get("kid"):
            raise GoogleTokenError("Unexpected token header")

        key = self._jwks.get_key(header["kid"])
        try:
            claims = jwt.decode(
                id_token,
                key,
                algorithms=["RS256"],
                audience=self._client_ids,  # must be one of OUR client ids
                leeway=self._leeway,
                options={"require": ["iss", "aud", "sub", "iat", "exp"]},
            )
        except jwt.PyJWTError as error:
            raise GoogleTokenError(str(error)) from error

        if claims["iss"] not in GOOGLE_ISSUERS:
            raise GoogleTokenError("Wrong issuer")

        email = claims.get("email")
        if not isinstance(email, str) or not email.strip():
            raise GoogleTokenError("No email in token")
        if claims.get("email_verified") not in (True, "true"):
            raise GoogleTokenError("Email is not verified by Google")

        return GoogleIdentity(
            subject=str(claims["sub"]),
            email=email.strip().lower(),
            name=claims.get("name") if isinstance(claims.get("name"), str) else None,
            given_name=claims.get("given_name") if isinstance(claims.get("given_name"), str) else None,
        )
