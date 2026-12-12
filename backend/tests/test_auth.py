import sqlite3
import unittest

from tests.helpers import VALID, ApiTestCase


class RegistrationTest(ApiTestCase, unittest.TestCase):
    def test_register_creates_user_and_returns_a_token_pair(self):
        response = self.register()
        self.assertEqual(response.status_code, 201)
        body = response.get_json()
        self.assertTrue(body["access_token"])
        self.assertTrue(body["refresh_token"])
        self.assertEqual(body["token_type"], "Bearer")
        self.assertEqual(body["expires_in"], 900)
        self.assertEqual(body["user"]["email"], "pilot@example.com")
        self.assertEqual(body["user"]["nickname"], "Maverick")
        self.assertEqual(body["user"]["providers"], ["password"])
        self.assertNotIn("password", body["user"])
        self.assertNotIn("password_hash", body["user"])

    def test_password_is_stored_hashed(self):
        self.register()
        row = self.db_rows("SELECT password_hash FROM users")[0]
        self.assertNotIn("correct horse", row["password_hash"])
        self.assertTrue(row["password_hash"].startswith(("scrypt:", "pbkdf2:")))

    def test_email_is_normalised(self):
        response = self.register(email="  Pilot@Example.COM ")
        self.assertEqual(response.get_json()["user"]["email"], "pilot@example.com")

    def test_duplicate_email_is_rejected_case_insensitively(self):
        self.assertEqual(self.register().status_code, 201)
        response = self.register(email="PILOT@example.com", nickname="Other")
        self.assertEqual(response.status_code, 409)
        error = response.get_json()["error"]
        self.assertEqual(error["code"], "email_taken")
        self.assertIn("email", error["fields"])

    def test_nickname_does_not_have_to_be_unique(self):
        self.assertEqual(self.register(email="a@example.com").status_code, 201)
        self.assertEqual(self.register(email="b@example.com").status_code, 201)
        self.assertEqual(len(self.db_rows("SELECT id FROM users WHERE nickname = 'Maverick'")), 2)

    def test_validation_errors_are_reported_per_field(self):
        response = self.register(email="not-an-email", password="short", nickname="x")
        self.assertEqual(response.status_code, 422)
        error = response.get_json()["error"]
        self.assertEqual(error["code"], "validation_error")
        self.assertEqual(set(error["fields"]), {"email", "password", "nickname"})

    def test_all_fields_are_required(self):
        response = self.client.post("/api/auth/register", json={})
        self.assertEqual(response.status_code, 422)
        self.assertEqual(set(response.get_json()["error"]["fields"]), {"email", "password", "nickname"})

    def test_non_json_body_is_a_400(self):
        response = self.client.post("/api/auth/register", data="hello", content_type="text/plain")
        self.assertEqual(response.status_code, 400)
        self.assertEqual(response.get_json()["error"]["code"], "invalid_json")

    def test_wrong_types_do_not_crash(self):
        response = self.client.post(
            "/api/auth/register", json={"email": 1, "password": ["x"], "nickname": {"a": 1}}
        )
        self.assertEqual(response.status_code, 422)


class LoginTest(ApiTestCase, unittest.TestCase):
    def test_login_succeeds_with_correct_credentials(self):
        self.register()
        response = self.login()
        self.assertEqual(response.status_code, 200)
        body = response.get_json()
        self.assertTrue(body["access_token"] and body["refresh_token"])
        self.assertEqual(body["user"]["nickname"], "Maverick")

    def test_each_login_is_its_own_session(self):
        self.register()
        first, second = self.login().get_json(), self.login().get_json()
        self.assertNotEqual(first["refresh_token"], second["refresh_token"])
        families = {r["family_id"] for r in self.db_rows("SELECT family_id FROM refresh_tokens")}
        self.assertEqual(len(families), 3)  # register + 2 logins

    def test_login_email_is_case_insensitive(self):
        self.register()
        self.assertEqual(self.login(email="PILOT@EXAMPLE.COM").status_code, 200)

    def test_wrong_password_and_unknown_email_look_identical(self):
        self.register()
        wrong_password = self.login(password="wrong password")
        unknown_email = self.login(email="nobody@example.com")
        self.assertEqual(wrong_password.status_code, 401)
        self.assertEqual(unknown_email.status_code, 401)
        self.assertEqual(wrong_password.get_json(), unknown_email.get_json())
        self.assertEqual(wrong_password.get_json()["error"]["code"], "invalid_credentials")

    def test_login_requires_both_fields(self):
        response = self.client.post("/api/auth/login", json={"email": "a@b.co"})
        self.assertEqual(response.status_code, 422)
        self.assertIn("password", response.get_json()["error"]["fields"])


class MiscTest(ApiTestCase, unittest.TestCase):
    def test_unknown_route_returns_json(self):
        response = self.client.get("/api/nope")
        self.assertEqual(response.status_code, 404)
        self.assertEqual(response.get_json()["error"]["code"], "not_found")

    def test_health(self):
        self.assertEqual(self.client.get("/api/health").get_json(), {"status": "ok"})

    def test_database_allows_duplicate_nicknames_but_not_emails(self):
        connection = sqlite3.connect(self.db_path)
        insert = "INSERT INTO users (email, password_hash, nickname) VALUES (?, 'x', ?)"
        connection.execute(insert, ("a@example.com", "Same"))
        connection.execute(insert, ("b@example.com", "Same"))
        with self.assertRaises(sqlite3.IntegrityError):
            connection.execute(insert, ("A@EXAMPLE.COM", "Other"))
        connection.close()

    def test_short_secret_key_is_refused(self):
        from hold_short_api import create_app

        with self.assertRaises(RuntimeError):
            create_app({"TESTING": True, "SECRET_KEY": "too-short", "DATABASE": self.db_path})


class RateLimitTest(unittest.TestCase):
    def test_login_is_limited_per_client(self):
        import tempfile

        from tests.helpers import make_app

        with tempfile.TemporaryDirectory() as tmp:
            app = make_app(tmp, RATELIMIT_ENABLED=True, LOGIN_ATTEMPTS_PER_MINUTE=3)
            client = app.test_client()
            body = {"email": "a@example.com", "password": "whatever1"}
            statuses = [client.post("/api/auth/login", json=body).status_code for _ in range(5)]
            self.assertEqual(statuses, [401, 401, 401, 429, 429])
            self.assertEqual(
                client.post("/api/auth/login", json=body).get_json()["error"]["code"], "rate_limited"
            )


if __name__ == "__main__":
    unittest.main()
