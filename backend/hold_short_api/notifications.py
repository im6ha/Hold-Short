"""Firebase Cloud Messaging delivery and scheduled learning reminders."""

from __future__ import annotations

from datetime import datetime, timedelta, timezone

import click
from flask import current_app

from .db import get_db

_FIREBASE_APP_NAME = "hold-short-api"


def _firebase_messaging():
    """Return the Admin SDK messaging module, or None when FCM is not configured."""
    app = current_app
    service_account_file = app.config.get("FIREBASE_SERVICE_ACCOUNT_FILE")
    project_id = app.config.get("FIREBASE_PROJECT_ID")
    if not project_id:
        app.logger.info("FCM is not configured (FIREBASE_PROJECT_ID is missing); push delivery skipped.")
        return None

    try:
        import firebase_admin
        from firebase_admin import credentials, messaging

        try:
            firebase_app = firebase_admin.get_app(_FIREBASE_APP_NAME)
        except ValueError:
            credential = (
                credentials.Certificate(service_account_file)
                if service_account_file
                else credentials.ApplicationDefault()
            )
            firebase_app = firebase_admin.initialize_app(
                credential,
                {"projectId": project_id},
                name=_FIREBASE_APP_NAME,
            )
        del firebase_app
        return messaging
    except Exception:
        app.logger.exception("Firebase Cloud Messaging is unavailable; push delivery skipped.")
        return None


def _send(tokens: list[str], *, title: str, body: str, data: dict[str, str]) -> int:
    if not tokens:
        return 0

    # Tests and local integration harnesses can inject a sender without making
    # external Firebase calls.
    injected = current_app.extensions.get("fcm_sender")
    if injected is not None:
        try:
            return int(injected(tokens, title=title, body=body, data=data))
        except Exception:
            current_app.logger.exception("Injected FCM sender failed.")
            return 0

    messaging = _firebase_messaging()
    if messaging is None:
        return 0

    successes = 0
    db = get_db()
    for start in range(0, len(tokens), 500):
        batch = tokens[start : start + 500]
        message = messaging.MulticastMessage(
            tokens=batch,
            notification=messaging.Notification(title=title, body=body),
            data={str(key): str(value) for key, value in data.items()},
            android=messaging.AndroidConfig(priority="high"),
            apns=messaging.APNSConfig(
                headers={"apns-priority": "10"},
                payload=messaging.APNSPayload(
                    aps=messaging.Aps(sound="default")
                ),
            ),
        )
        try:
            response = messaging.send_each_for_multicast(message)
        except Exception:
            current_app.logger.exception("FCM multicast send failed.")
            continue

        successes += response.success_count
        for token, send_response in zip(batch, response.responses):
            exception = send_response.exception
            code = getattr(exception, "code", None)
            if code in {
                "messaging/registration-token-not-registered",
                "messaging/invalid-registration-token",
            }:
                db.execute("DELETE FROM devices WHERE fcm_token = ?", (token,))
        db.commit()
    return successes


def notify_new_incident(incident: dict) -> int:
    """Notify users who are entitled to the newly-created incident."""
    db = get_db()
    if incident.get("is_free") is True:
        rows = db.execute(
            "SELECT d.fcm_token FROM devices d "
            "JOIN users u ON u.id = d.user_id "
            "JOIN user_learning_state s ON s.user_id = u.id "
            "WHERE s.notifications_enabled = 1"
        ).fetchall()
    else:
        rows = db.execute(
            "SELECT d.fcm_token FROM devices d "
            "JOIN users u ON u.id = d.user_id "
            "JOIN user_learning_state s ON s.user_id = u.id "
            "WHERE s.notifications_enabled = 1 AND u.role IN ('pro', 'admin')"
        ).fetchall()

    return _send(
        [row["fcm_token"] for row in rows],
        title="New incident available",
        body=(
            f"{incident['name']} is now available in Hold Short."
            if incident.get("is_free") is True
            else f"A new Pro incident, {incident['name']}, is ready to explore."
        ),
        data={"type": "new_incident", "incident_id": incident["id"]},
    )


def _parse_timestamp(value: str) -> datetime:
    parsed = datetime.fromisoformat(value.replace("Z", "+00:00"))
    return parsed.astimezone(timezone.utc)


def send_due_learning_reminders(now: datetime | None = None) -> dict[str, int]:
    """Send one reminder after each 3-day inactive interval.

    A user is skipped once all incidents currently available to their role are
    completed. A newly-published incident makes them eligible again.
    """
    db = get_db()
    instant = (now or datetime.now(timezone.utc)).astimezone(timezone.utc)
    catalogue = db.execute(
        "SELECT incident_id, is_free FROM incident_catalogue WHERE is_active = 1"
    ).fetchall()
    if not catalogue:
        return {"sent": 0, "skipped": 0, "no_tokens": 0}

    users = db.execute(
        "SELECT u.id, u.role, s.last_activity_at, s.last_reminder_at "
        "FROM users u JOIN user_learning_state s ON s.user_id = u.id "
        "WHERE u.role IN ('regular', 'pro') AND s.notifications_enabled = 1"
    ).fetchall()
    stats = {"sent": 0, "skipped": 0, "no_tokens": 0}

    for user in users:
        available_ids = [
            row["incident_id"]
            for row in catalogue
            if user["role"] != "regular" or row["is_free"] == 1
        ]
        if not available_ids:
            stats["skipped"] += 1
            continue

        placeholders = ",".join("?" for _ in available_ids)
        completed = db.execute(
            f"SELECT COUNT(*) FROM incident_progress "
            f"WHERE user_id = ? AND is_completed = 1 AND incident_id IN ({placeholders})",
            [user["id"], *available_ids],
        ).fetchone()[0]
        if completed >= len(available_ids):
            stats["skipped"] += 1
            continue

        baseline = _parse_timestamp(user["last_activity_at"])
        if user["last_reminder_at"]:
            baseline = max(baseline, _parse_timestamp(user["last_reminder_at"]))
        if instant - baseline < timedelta(days=3):
            stats["skipped"] += 1
            continue

        tokens = db.execute(
            "SELECT fcm_token FROM devices WHERE user_id = ?", (user["id"],)
        ).fetchall()
        if not tokens:
            stats["no_tokens"] += 1
            continue

        sent = _send(
            [row["fcm_token"] for row in tokens],
            title="Ready for another flight?",
            body="Continue your Hold Short training. Your next incident is waiting.",
            data={"type": "learning_reminder", "route": "/incidents"},
        )
        if sent:
            db.execute(
                "UPDATE user_learning_state SET last_reminder_at = ? WHERE user_id = ?",
                (instant.isoformat(), user["id"]),
            )
            db.commit()
            stats["sent"] += sent
        else:
            stats["no_tokens"] += 1

    return stats


@click.command("send-learning-reminders")
def send_learning_reminders_command() -> None:
    """Send due reminders. Run daily from cron / a managed scheduler."""
    result = send_due_learning_reminders()
    click.echo(
        "Learning reminders: "
        f"{result['sent']} device(s) notified, "
        f"{result['skipped']} user(s) skipped, "
        f"{result['no_tokens']} user(s) without a deliverable device."
    )
