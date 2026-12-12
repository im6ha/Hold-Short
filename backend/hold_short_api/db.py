import os
import sqlite3

import click
from flask import current_app, g

LATEST_SCHEMA_VERSION = 4


def _database_path() -> str:
    path = current_app.config["DATABASE"]
    if path == ":memory:" or os.path.isabs(path):
        return path
    return os.path.join(current_app.instance_path, path)


def get_db() -> sqlite3.Connection:
    """One SQLite connection per request."""
    if "db" not in g:
        connection = sqlite3.connect(_database_path())
        connection.row_factory = sqlite3.Row
        connection.execute("PRAGMA foreign_keys = ON")
        g.db = connection
    return g.db


def close_db(_error=None) -> None:
    connection = g.pop("db", None)
    if connection is not None:
        connection.close()


def _run_script(connection: sqlite3.Connection, resource: str) -> None:
    with current_app.open_resource(resource) as script:
        connection.executescript(script.read().decode("utf-8"))


def init_db() -> None:
    """Create the schema, or upgrade an older database in place.

    The schema version is kept in SQLite's `PRAGMA user_version`. Databases
    created by the first release have tables but no version stamp (0) and are
    treated as version 1.
    """
    connection = get_db()
    version = connection.execute("PRAGMA user_version").fetchone()[0]
    has_users = (
        connection.execute(
            "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'users'"
        ).fetchone()
        is not None
    )

    if not has_users:
        _run_script(connection, "schema.sql")
    else:
        if version < 2:
            _run_script(connection, "migrations/0002_oidc_and_refresh_tokens.sql")
            version = 2
        if version < 3:
            _run_script(connection, "migrations/0003_roles_and_incidents.sql")
            version = 3
        if version < 4:
            _run_script(connection, "migrations/0004_progress_and_notifications.sql")

    # PRAGMA cannot take bound parameters; the value is a module constant.
    connection.execute(f"PRAGMA user_version = {LATEST_SCHEMA_VERSION}")
    connection.commit()


@click.command("init-db")
def init_db_command() -> None:
    """flask --app run init-db   (creates or upgrades the database)"""
    init_db()
    click.echo("Database ready.")


def init_app(app) -> None:
    app.teardown_appcontext(close_db)
    app.cli.add_command(init_db_command)
