"""Opt-in development demo accounts. Never call this in production."""

import click
from flask import current_app

from .db import get_db
from .security import hash_password

DEMO_USERS = (
    ("admin@holdshort.local", "Admin Demo", "AdminDemo123!", "admin"),
    ("pro@holdshort.local", "Pro Demo", "ProDemo123!", "pro"),
    ("pilot@holdshort.local", "Pilot Demo", "PilotDemo123!", "regular"),
)


def seed_demo_users() -> int:
    db = get_db()
    created = 0
    for email, nickname, password, role in DEMO_USERS:
        cursor = db.execute(
            "INSERT OR IGNORE INTO users (email, password_hash, nickname, role) VALUES (?, ?, ?, ?)",
            (email, hash_password(password), nickname, role),
        )
        created += cursor.rowcount
        user = db.execute("SELECT id FROM users WHERE email = ?", (email,)).fetchone()
        if user is not None:
            db.execute(
                "INSERT OR IGNORE INTO user_learning_state (user_id) VALUES (?)",
                (user["id"],),
            )
    db.commit()
    return created


@click.command("seed-demo-users")
def seed_demo_users_command():
    """Create three known development accounts (do not use in production)."""
    if not current_app.config.get("ALLOW_DEMO_SEEDING", False):
        raise click.ClickException("Demo account seeding is disabled by configuration.")
    created = seed_demo_users()
    click.echo(f"Demo users ready ({created} newly created; existing accounts were not changed).")
