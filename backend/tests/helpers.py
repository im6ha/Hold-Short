import json
import os
import tempfile
import time

import jwt
from cryptography.hazmat.primitives.asymmetric import rsa
from jwt.algorithms import RSAAlgorithm

from hold_short_api import create_app
from hold_short_api.google import GoogleUnavailableError, GoogleVerifier, JwksCache

SECRET = "test-secret-key-that-is-long-enough-123456"
CLIENT_ID = "test-client.apps.googleusercontent.com"

VALID = {"email": "pilot@example.com", "password": "correct horse", "nickname": "Maverick"}


class FakeGoogle:
    """Plays Google: signs ID tokens with its own RSA key and serves the JWKS."""

    def __init__(self, kid: str = "test-key-1"):
        self.private_key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
        self.kid = kid
        self.fetch_count = 0
        self.offline = False

    def jwks(self) -> dict:
        jwk = json.loads(RSAAlgorithm.to_jwk(self.private_key.public_key()))
        jwk.update(kid=self.kid, alg="RS256", use="sig")
        return {"keys": [jwk]}

    def fetch(self) -> dict:
        self.fetch_count += 1
        if self.offline:
            raise GoogleUnavailableError("offline")
        return self.jwks()

    def token(self, key=None, kid=None, algorithm="RS256", **overrides) -> str:
        now = int(time.time())
        claims = {
            "iss": "https://accounts.google.com",
            "aud": CLIENT_ID,
            "sub": "110000000000000000001",
            "email": "ann@gmail.com",
            "email_verified": True,
            "name": "Ann Pilot",
            "given_name": "Ann",
            "iat": now,
            "exp": now + 3600,
        }
        claims.update(overrides)
        claims = {k: v for k, v in claims.items() if v is not None}
        return jwt.encode(
            claims,
            key or self.private_key,
            algorithm=algorithm,
            headers={"kid": kid or self.kid},
        )


def make_app(directory: str, google: FakeGoogle | None = None, **config):
    app = create_app(
        {
            "TESTING": True,
            "SECRET_KEY": SECRET,
            "DATABASE": os.path.join(directory, "test.sqlite3"),
            "RATELIMIT_ENABLED": False,
            "GOOGLE_CLIENT_IDS": [CLIENT_ID],
            **config,
        }
    )
    if google is not None:
        app.extensions["google_verifier"] = GoogleVerifier(
            [CLIENT_ID], JwksCache(fetch=google.fetch, min_refresh_interval=0)
        )
    return app


class ApiTestCase:
    """Mixin: creates an app + client per test and offers small helpers."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.google = FakeGoogle()
        self.app = make_app(self.tmp.name, self.google)
        self.client = self.app.test_client()
        self.db_path = self.app.config["DATABASE"]

    def tearDown(self):
        self.tmp.cleanup()

    def register(self, **overrides):
        return self.client.post("/api/auth/register", json={**VALID, **overrides})

    def login(self, email=VALID["email"], password=VALID["password"]):
        return self.client.post("/api/auth/login", json={"email": email, "password": password})

    def refresh(self, refresh_token):
        return self.client.post("/api/auth/refresh", json={"refresh_token": refresh_token})

    def me(self, access_token):
        return self.client.get("/api/auth/me", headers={"Authorization": f"Bearer {access_token}"})

    def google_sign_in(self, id_token):
        return self.client.post("/api/auth/google", json={"id_token": id_token})

    def db_rows(self, sql, params=()):
        import sqlite3

        connection = sqlite3.connect(self.db_path)
        connection.row_factory = sqlite3.Row
        try:
            return connection.execute(sql, params).fetchall()
        finally:
            connection.close()

    def db_execute(self, sql, params=()):
        import sqlite3

        connection = sqlite3.connect(self.db_path)
        try:
            connection.execute(sql, params)
            connection.commit()
        finally:
            connection.close()
