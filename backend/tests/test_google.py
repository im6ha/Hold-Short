import os
import tempfile
import unittest

from cryptography.hazmat.primitives.asymmetric import rsa

from hold_short_api.google import GoogleTokenError, GoogleUnavailableError, GoogleVerifier, JwksCache
from tests.helpers import CLIENT_ID, ApiTestCase, FakeGoogle, make_app


class GoogleSignInTest(ApiTestCase, unittest.TestCase):
    def test_first_sign_in_creates_an_account(self):
        response = self.google_sign_in(self.google.token())
        self.assertEqual(response.status_code, 201)
        body = response.get_json()
        self.assertTrue(body["created"])
        self.assertEqual(body["user"]["email"], "ann@gmail.com")
        self.assertEqual(body["user"]["nickname"], "Ann")
        self.assertEqual(body["user"]["providers"], ["google"])
        self.assertTrue(body["access_token"] and body["refresh_token"])

        user = self.db_rows("SELECT * FROM users")[0]
        self.assertIsNone(user["password_hash"])
        identity = self.db_rows("SELECT * FROM identities")[0]
        self.assertEqual((identity["provider"], identity["subject"]), ("google", "110000000000000000001"))

    def test_tokens_from_google_sign_in_work_everywhere(self):
        session = self.google_sign_in(self.google.token()).get_json()
        self.assertEqual(self.me(session["access_token"]).status_code, 200)
        self.assertEqual(self.refresh(session["refresh_token"]).status_code, 200)

    def test_second_sign_in_logs_into_the_same_account(self):
        first = self.google_sign_in(self.google.token()).get_json()
        response = self.google_sign_in(self.google.token())
        self.assertEqual(response.status_code, 200)
        self.assertFalse(response.get_json()["created"])
        self.assertEqual(response.get_json()["user"]["id"], first["user"]["id"])
        self.assertEqual(len(self.db_rows("SELECT id FROM users")), 1)

    def test_account_is_matched_by_google_subject_not_by_email(self):
        first = self.google_sign_in(self.google.token()).get_json()
        # Same Google account, different e-mail address (user renamed it).
        again = self.google_sign_in(self.google.token(email="ann.new@gmail.com")).get_json()
        self.assertEqual(again["user"]["id"], first["user"]["id"])

    def test_two_google_users_may_share_a_nickname(self):
        self.google_sign_in(self.google.token(sub="1", email="a@gmail.com", given_name="Sam"))
        response = self.google_sign_in(self.google.token(sub="2", email="b@gmail.com", given_name="Sam"))
        self.assertEqual(response.status_code, 201)
        self.assertEqual(len(self.db_rows("SELECT id FROM users WHERE nickname = 'Sam'")), 2)

    def test_nickname_falls_back_to_name_then_email_then_default(self):
        cases = [
            (dict(given_name=None, name="Ann Pilot"), "Ann Pilot"),
            (dict(given_name=None, name=None, email="captain.jack@gmail.com"), "captain.jack"),
            (dict(given_name="X", email="x@gmail.com"), "Pilot"),
            (dict(given_name="N" * 50, email="long@gmail.com"), "N" * 30),
        ]
        for index, (claims, expected) in enumerate(cases):
            body = self.google_sign_in(self.google.token(sub=f"user-{index}", **{"email": f"u{index}@gmail.com", **claims})).get_json()
            self.assertEqual(body["user"]["nickname"], expected)

    def test_google_only_account_cannot_log_in_with_a_password(self):
        self.google_sign_in(self.google.token())
        response = self.login(email="ann@gmail.com", password="anything at all")
        self.assertEqual(response.status_code, 401)
        self.assertEqual(response.get_json()["error"]["code"], "invalid_credentials")

    def test_existing_password_account_is_not_taken_over(self):
        self.register(email="ann@gmail.com", password="the real password")
        response = self.google_sign_in(self.google.token())
        self.assertEqual(response.status_code, 409)
        self.assertEqual(response.get_json()["error"]["code"], "email_in_use")
        self.assertEqual(len(self.db_rows("SELECT id FROM users")), 1)
        self.assertEqual(len(self.db_rows("SELECT id FROM identities")), 0)
        # The password account keeps working untouched.
        self.assertEqual(self.login(email="ann@gmail.com", password="the real password").status_code, 200)

    def test_password_registration_for_a_google_email_is_refused(self):
        self.google_sign_in(self.google.token())
        response = self.register(email="ann@gmail.com")
        self.assertEqual(response.status_code, 409)

    def test_missing_id_token(self):
        for body in ({}, {"id_token": ""}, {"id_token": 5}):
            response = self.client.post("/api/auth/google", json=body)
            self.assertEqual(response.status_code, 422, body)

    def test_disabled_when_no_client_id_is_configured(self):
        with tempfile.TemporaryDirectory() as tmp:
            app = make_app(tmp, GOOGLE_CLIENT_IDS=[])
            app.extensions["google_verifier"] = GoogleVerifier([])
            response = app.test_client().post("/api/auth/google", json={"id_token": "x"})
            self.assertEqual(response.status_code, 503)
            self.assertEqual(response.get_json()["error"]["code"], "google_not_configured")


class GoogleTokenValidationTest(ApiTestCase, unittest.TestCase):
    def assert_rejected(self, token, message=""):
        response = self.google_sign_in(token)
        self.assertEqual(response.status_code, 401, message)
        self.assertEqual(response.get_json()["error"]["code"], "invalid_google_token", message)
        self.assertEqual(len(self.db_rows("SELECT id FROM users")), 0, message)

    def test_unverified_email_is_rejected(self):
        self.assert_rejected(self.google.token(email_verified=False))
        self.assert_rejected(self.google.token(email_verified=None))

    def test_token_for_another_app_is_rejected(self):
        self.assert_rejected(self.google.token(aud="someone-elses-client-id"))

    def test_wrong_issuer_is_rejected(self):
        self.assert_rejected(self.google.token(iss="https://evil.example.com"))

    def test_both_google_issuer_spellings_are_accepted(self):
        for index, issuer in enumerate(("https://accounts.google.com", "accounts.google.com")):
            response = self.google_sign_in(
                self.google.token(iss=issuer, sub=f"s{index}", email=f"u{index}@gmail.com")
            )
            self.assertEqual(response.status_code, 201)

    def test_expired_token_is_rejected(self):
        self.assert_rejected(self.google.token(exp=1_000_000_000, iat=999_999_000))

    def test_token_signed_with_a_foreign_key_is_rejected(self):
        attacker_key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
        self.assert_rejected(self.google.token(key=attacker_key), "forged signature")

    def test_unknown_key_id_is_rejected(self):
        self.assert_rejected(self.google.token(kid="not-a-google-key"))

    def test_symmetric_algorithms_are_rejected(self):
        self.assert_rejected(self.google.token(key="x" * 40, algorithm="HS256"), "HS256")

    def test_missing_email_is_rejected(self):
        self.assert_rejected(self.google.token(email=None))

    def test_garbage_is_rejected(self):
        self.assert_rejected("not.a.jwt")
        self.assert_rejected("a" * 5000)


class GoogleKeyHandlingTest(ApiTestCase, unittest.TestCase):
    def test_signing_keys_are_cached(self):
        self.google_sign_in(self.google.token(sub="1", email="a@gmail.com"))
        self.google_sign_in(self.google.token(sub="2", email="b@gmail.com"))
        self.assertEqual(self.google.fetch_count, 1)

    def test_key_rotation_is_picked_up(self):
        self.google_sign_in(self.google.token(sub="1", email="a@gmail.com"))
        self.google.kid = "rotated-key"  # Google starts signing with a new key id
        response = self.google_sign_in(self.google.token(sub="2", email="b@gmail.com"))
        self.assertEqual(response.status_code, 201)
        self.assertEqual(self.google.fetch_count, 2)

    def test_google_being_unreachable_is_a_503_not_a_401(self):
        self.google.offline = True
        response = self.google_sign_in(self.google.token())
        self.assertEqual(response.status_code, 503)
        self.assertEqual(response.get_json()["error"]["code"], "google_unavailable")

    def test_cached_keys_keep_working_when_google_goes_offline(self):
        self.google_sign_in(self.google.token(sub="1", email="a@gmail.com"))
        self.google.offline = True
        cache = JwksCache(fetch=self.google.fetch, ttl=0, min_refresh_interval=0)
        self.google.offline = False
        cache.get_key(self.google.kid)  # warm the cache
        self.google.offline = True
        # ttl=0 forces a refresh attempt, which fails, but the old key is still served
        self.assertIsNotNone(cache.get_key(self.google.kid))

    def test_verifier_direct_use(self):
        verifier = GoogleVerifier([CLIENT_ID], JwksCache(fetch=self.google.fetch))
        identity = verifier.verify(self.google.token(email="  MixedCase@Gmail.com "))
        self.assertEqual(identity.email, "mixedcase@gmail.com")
        with self.assertRaises(GoogleTokenError):
            verifier.verify("nope")
        self.google.offline = True
        verifier = GoogleVerifier([CLIENT_ID], JwksCache(fetch=self.google.fetch))
        with self.assertRaises(GoogleUnavailableError):
            verifier.verify(self.google.token())


if __name__ == "__main__":
    unittest.main()
