import os
import sqlite3
import tempfile
import unittest

from tests.helpers import make_app

# The exact schema created by version 1 of the API (before Google / refresh tokens).
SCHEMA_V1 = """
CREATE TABLE users (
    id            INTEGER PRIMARY KEY AUTOINCREMENT,
    email         TEXT NOT NULL COLLATE NOCASE,
    password_hash TEXT NOT NULL,
    nickname      TEXT NOT NULL,
    created_at    TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
    CONSTRAINT uq_users_email           UNIQUE (email),
    CONSTRAINT ck_users_email_length    CHECK (length(email) BETWEEN 3 AND 254),
    CONSTRAINT ck_users_nickname_length CHECK (length(nickname) BETWEEN 2 AND 30)
);
"""


def table_shapes(path):
    connection = sqlite3.connect(path)
    try:
        tables = [
            r[0]
            for r in connection.execute(
                "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name"
            )
        ]
        return {
            table: [tuple(row) for row in connection.execute(f"PRAGMA table_info({table})")]
            for table in tables
        }
    finally:
        connection.close()


class MigrationTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()

    def tearDown(self):
        self.tmp.cleanup()

    def test_version_1_database_is_upgraded_and_keeps_its_users(self):
        from werkzeug.security import generate_password_hash

        path = os.path.join(self.tmp.name, "old.sqlite3")
        connection = sqlite3.connect(path)
        connection.executescript(SCHEMA_V1)
        connection.execute(
            "INSERT INTO users (email, password_hash, nickname) VALUES (?, ?, ?)",
            ("old@example.com", generate_password_hash("old password"), "Veteran"),
        )
        connection.commit()
        connection.close()

        app = make_app(self.tmp.name, DATABASE=path)
        client = app.test_client()

        connection = sqlite3.connect(path)
        self.assertEqual(connection.execute("PRAGMA user_version").fetchone()[0], 4)
        self.assertEqual(connection.execute("SELECT role FROM users WHERE email = 'old@example.com'").fetchone()[0], "regular")
        connection.close()

        # The old account still signs in, and now gets a token pair.
        response = client.post(
            "/api/auth/login", json={"email": "old@example.com", "password": "old password"}
        )
        self.assertEqual(response.status_code, 200)
        body = response.get_json()
        self.assertEqual(body["user"]["nickname"], "Veteran")
        self.assertEqual(client.post("/api/auth/refresh", json={"refresh_token": body["refresh_token"]}).status_code, 200)

        # password_hash may now be NULL (Google-only accounts).
        connection = sqlite3.connect(path)
        connection.execute("INSERT INTO users (email, password_hash, nickname) VALUES ('g@x.co', NULL, 'Guser')")
        connection.commit()
        connection.close()

    def test_migrated_schema_equals_the_fresh_schema(self):
        old_path = os.path.join(self.tmp.name, "old.sqlite3")
        connection = sqlite3.connect(old_path)
        connection.executescript(SCHEMA_V1)
        connection.commit()
        connection.close()
        make_app(self.tmp.name, DATABASE=old_path)

        fresh_path = os.path.join(self.tmp.name, "fresh.sqlite3")
        make_app(self.tmp.name, DATABASE=fresh_path)

        self.assertEqual(table_shapes(old_path), table_shapes(fresh_path))

    def test_starting_twice_is_harmless(self):
        path = os.path.join(self.tmp.name, "twice.sqlite3")
        make_app(self.tmp.name, DATABASE=path)
        connection = sqlite3.connect(path)
        connection.execute("INSERT INTO users (email, password_hash, nickname) VALUES ('a@b.co', 'x', 'Keep')")
        connection.commit()
        connection.close()
        make_app(self.tmp.name, DATABASE=path)
        connection = sqlite3.connect(path)
        self.assertEqual(connection.execute("SELECT nickname FROM users").fetchone()[0], "Keep")
        connection.close()


if __name__ == "__main__":
    unittest.main()
