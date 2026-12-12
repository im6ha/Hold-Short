import time
import unittest
from datetime import datetime, timedelta, timezone

import jwt

from tests.helpers import SECRET, ApiTestCase


def forge(claims_override=None, secret=SECRET, algorithm="HS256", drop=()):
    now = datetime.now(timezone.utc)
    claims = {
        "iss": "hold-short-api",
        "aud": "hold-short-app",
        "sub": "1",
        "iat": now,
        "exp": now + timedelta(minutes=5),
        "jti": "forged",
        "typ": "access",
    }
    claims.update(claims_override or {})
    for key in drop:
        claims.pop(key, None)
    return jwt.encode(claims, secret, algorithm=algorithm)


class AccessTokenTest(ApiTestCase, unittest.TestCase):
    def setUp(self):
        super().setUp()
        self.session = self.register().get_json()

    def test_access_token_has_the_expected_claims(self):
        claims = jwt.decode(
            self.session["access_token"],
            SECRET,
            algorithms=["HS256"],
            audience="hold-short-app",
            issuer="hold-short-api",
        )
        self.assertEqual(claims["typ"], "access")
        self.assertEqual(claims["sub"], str(self.session["user"]["id"]))
        self.assertEqual(claims["exp"] - claims["iat"], 900)
        self.assertTrue(claims["jti"])

    def test_access_token_is_accepted(self):
        response = self.me(self.session["access_token"])
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.get_json()["user"]["email"], "pilot@example.com")

    def test_missing_or_malformed_authorization_header(self):
        self.assertEqual(self.client.get("/api/auth/me").get_json()["error"]["code"], "missing_token")
        response = self.client.get("/api/auth/me", headers={"Authorization": "Token abc"})
        self.assertEqual(response.get_json()["error"]["code"], "missing_token")

    def test_expired_access_token_has_its_own_error_code(self):
        self.app.config["ACCESS_TOKEN_TTL_SECONDS"] = -1
        expired = self.login().get_json()["access_token"]
        response = self.me(expired)
        self.assertEqual(response.status_code, 401)
        self.assertEqual(response.get_json()["error"]["code"], "token_expired")

    def test_forged_and_wrong_tokens_are_rejected(self):
        cases = {
            "signed with another secret": forge(secret="x" * 40),
            "wrong issuer": forge({"iss": "someone-else"}),
            "wrong audience": forge({"aud": "another-app"}),
            "missing typ": forge(drop=("typ",)),
            "wrong typ": forge({"typ": "refresh"}),
            "missing jti": forge(drop=("jti",)),
            "other HMAC algorithm": forge(algorithm="HS512"),
            "tampered": self.session["access_token"] + "x",
            "garbage": "not-a-jwt",
            "alg none": jwt.encode({"sub": "1", "typ": "access"}, None, algorithm="none"),
        }
        for name, token in cases.items():
            response = self.me(token)
            self.assertEqual(response.status_code, 401, name)
            self.assertEqual(response.get_json()["error"]["code"], "invalid_token", name)

    def test_valid_forgery_check_works(self):
        # Sanity check of the helper: a correctly built token IS accepted.
        self.assertEqual(self.me(forge({"sub": str(self.session["user"]["id"])})).status_code, 200)

    def test_token_for_deleted_user_is_rejected(self):
        self.db_execute("DELETE FROM users")
        self.assertEqual(self.me(self.session["access_token"]).status_code, 401)


class RefreshTokenTest(ApiTestCase, unittest.TestCase):
    def setUp(self):
        super().setUp()
        self.session = self.register().get_json()

    def test_refresh_returns_a_new_working_pair(self):
        response = self.refresh(self.session["refresh_token"])
        self.assertEqual(response.status_code, 200)
        body = response.get_json()
        self.assertNotEqual(body["refresh_token"], self.session["refresh_token"])
        self.assertNotEqual(body["access_token"], self.session["access_token"])
        self.assertEqual(self.me(body["access_token"]).status_code, 200)
        self.assertEqual(body["user"]["email"], "pilot@example.com")

    def test_refresh_tokens_are_stored_hashed_only(self):
        rows = self.db_rows("SELECT token_hash FROM refresh_tokens")
        self.assertEqual(len(rows), 1)
        self.assertNotEqual(rows[0]["token_hash"], self.session["refresh_token"])
        self.assertEqual(len(rows[0]["token_hash"]), 64)

    def test_rotation_keeps_one_family_with_one_active_token(self):
        second = self.refresh(self.session["refresh_token"]).get_json()
        self.refresh(second["refresh_token"])
        rows = self.db_rows("SELECT family_id, revoked_at FROM refresh_tokens ORDER BY id")
        self.assertEqual(len({r["family_id"] for r in rows}), 1)
        self.assertEqual([r["revoked_at"] is None for r in rows], [False, False, True])

    def test_reusing_a_refresh_token_revokes_the_whole_session(self):
        first = self.session["refresh_token"]
        second = self.refresh(first).get_json()  # legitimate rotation

        replay = self.refresh(first)  # attacker (or buggy client) replays the old token
        self.assertEqual(replay.status_code, 401)
        self.assertEqual(replay.get_json()["error"]["code"], "refresh_token_reused")

        # ...and the newest token of that session is dead too.
        victim = self.refresh(second["refresh_token"])
        self.assertEqual(victim.status_code, 401)

    def test_other_sessions_survive_a_reuse_incident(self):
        other_device = self.login().get_json()
        self.refresh(self.session["refresh_token"])
        self.refresh(self.session["refresh_token"])  # replay -> revokes session 1 only
        self.assertEqual(self.refresh(other_device["refresh_token"]).status_code, 200)

    def test_unknown_and_invalid_refresh_tokens(self):
        response = self.refresh("not-a-real-token")
        self.assertEqual(response.status_code, 401)
        self.assertEqual(response.get_json()["error"]["code"], "invalid_refresh_token")
        self.assertEqual(self.client.post("/api/auth/refresh", json={}).status_code, 422)

    def test_an_access_token_cannot_be_used_as_refresh_token(self):
        self.assertEqual(self.refresh(self.session["access_token"]).status_code, 401)

    def test_expired_refresh_token(self):
        self.db_execute("UPDATE refresh_tokens SET expires_at = '2000-01-01T00:00:00.000Z'")
        response = self.refresh(self.session["refresh_token"])
        self.assertEqual(response.status_code, 401)
        self.assertEqual(response.get_json()["error"]["code"], "refresh_token_expired")

    def test_expired_tokens_are_cleaned_up_on_new_sessions(self):
        self.db_execute("UPDATE refresh_tokens SET expires_at = '2000-01-01T00:00:00.000Z'")
        self.login()
        self.assertEqual(len(self.db_rows("SELECT id FROM refresh_tokens")), 1)

    def test_deleting_the_user_removes_the_sessions(self):
        import sqlite3

        connection = sqlite3.connect(self.db_path)
        connection.execute("PRAGMA foreign_keys = ON")
        connection.execute("DELETE FROM users")
        connection.commit()
        connection.close()
        self.assertEqual(len(self.db_rows("SELECT id FROM refresh_tokens")), 0)
        self.assertEqual(self.refresh(self.session["refresh_token"]).status_code, 401)


class LogoutTest(ApiTestCase, unittest.TestCase):
    def test_logout_revokes_the_session(self):
        session = self.register().get_json()
        response = self.client.post("/api/auth/logout", json={"refresh_token": session["refresh_token"]})
        self.assertEqual(response.status_code, 200)
        self.assertEqual(self.refresh(session["refresh_token"]).status_code, 401)

    def test_logout_only_ends_that_session(self):
        first = self.register().get_json()
        second = self.login().get_json()
        self.client.post("/api/auth/logout", json={"refresh_token": first["refresh_token"]})
        self.assertEqual(self.refresh(second["refresh_token"]).status_code, 200)

    def test_logout_is_idempotent_and_does_not_leak(self):
        for body in ({"refresh_token": "unknown"}, {}, {"refresh_token": 5}):
            self.assertEqual(self.client.post("/api/auth/logout", json=body).status_code, 200)


if __name__ == "__main__":
    unittest.main()
