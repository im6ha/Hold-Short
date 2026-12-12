"""Authenticated device registration and cross-device learning progress API."""

import json
import re

from flask import Blueprint, g, jsonify, request

from .auth import token_required
from .db import get_db
from .errors import ApiError

bp = Blueprint("progress", __name__, url_prefix="/api")
_ID_RE = re.compile(r"^[a-z0-9][a-z0-9_-]{1,49}$")


def _body() -> dict:
    value = request.get_json(silent=True)
    if not isinstance(value, dict):
        raise ApiError(400, "invalid_json", "Request body must be a JSON object.")
    return value


@bp.post("/devices")
@token_required
def register_device():
    data = _body()
    token = data.get("token")
    platform = data.get("platform", "unknown")
    if not isinstance(token, str) or not 20 <= len(token) <= 4096:
        raise ApiError(422, "validation_error", "A valid FCM token is required.", {"token": "Invalid FCM token."})
    if not isinstance(platform, str) or platform not in {"android", "ios", "web", "unknown"}:
        raise ApiError(422, "validation_error", "Choose a supported platform.", {"platform": "Unsupported platform."})

    db = get_db()
    db.execute(
        "INSERT INTO devices (fcm_token, user_id, platform) VALUES (?, ?, ?) "
        "ON CONFLICT(fcm_token) DO UPDATE SET user_id = excluded.user_id, "
        "platform = excluded.platform, updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now')",
        (token, g.current_user["id"], platform),
    )
    db.commit()
    return jsonify(status="registered")


@bp.post("/devices/unregister")
@token_required
def unregister_device():
    token = _body().get("token")
    if not isinstance(token, str) or not token:
        raise ApiError(422, "validation_error", "An FCM token is required.", {"token": "Token is required."})
    get_db().execute(
        "DELETE FROM devices WHERE fcm_token = ? AND user_id = ?",
        (token, g.current_user["id"]),
    )
    get_db().commit()
    return jsonify(status="unregistered")


@bp.post("/notifications/preferences")
@token_required
def update_notification_preferences():
    enabled = _body().get("enabled")
    if not isinstance(enabled, bool):
        raise ApiError(422, "validation_error", "Choose whether notifications are enabled.", {"enabled": "A boolean is required."})
    db = get_db()
    db.execute(
        "INSERT INTO user_learning_state (user_id, notifications_enabled) VALUES (?, ?) "
        "ON CONFLICT(user_id) DO UPDATE SET notifications_enabled = excluded.notifications_enabled",
        (g.current_user["id"], 1 if enabled else 0),
    )
    db.commit()
    return jsonify(enabled=enabled)


@bp.post("/progress/catalogue")
@token_required
def sync_catalogue_manifest():
    """Register bundled incident metadata so reminders know the learner's scope."""
    data = _body()
    incidents = data.get("incidents")
    removed_ids = data.get("removed_ids", [])
    if (
        not isinstance(incidents, list)
        or len(incidents) > 150
        or not isinstance(removed_ids, list)
        or len(removed_ids) > 150
    ):
        raise ApiError(422, "validation_error", "Invalid incident catalogue.", {"incidents": "Supply up to 150 incidents."})

    db = get_db()
    for item in incidents:
        if not isinstance(item, dict):
            raise ApiError(422, "validation_error", "Invalid incident catalogue item.")
        incident_id, is_free = item.get("id"), item.get("is_free")
        if not isinstance(incident_id, str) or not _ID_RE.fullmatch(incident_id) or not isinstance(is_free, bool):
            raise ApiError(422, "validation_error", "Invalid incident catalogue item.")

        # Server-managed/admin-authored records always win over client metadata.
        db.execute(
            "INSERT INTO incident_catalogue (incident_id, is_free, is_active, source) "
            "VALUES (?, ?, 1, 'client') "
            "ON CONFLICT(incident_id) DO UPDATE SET is_free = excluded.is_free, "
            "is_active = 1, updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now') "
            "WHERE incident_catalogue.source = 'client'",
            (incident_id, 1 if is_free else 0),
        )

    for incident_id in removed_ids:
        if isinstance(incident_id, str) and _ID_RE.fullmatch(incident_id):
            db.execute(
                "UPDATE incident_catalogue SET is_active = 0, "
                "updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now') "
                "WHERE incident_id = ? AND source = 'client'",
                (incident_id,),
            )
    db.commit()
    return jsonify(status="synced", count=len(incidents))


@bp.get("/progress")
@token_required
def get_progress():
    rows = get_db().execute(
        "SELECT incident_id, chosen_option_ids, is_completed, debrief_viewed, updated_at "
        "FROM incident_progress WHERE user_id = ? ORDER BY updated_at ASC",
        (g.current_user["id"],),
    ).fetchall()
    return jsonify(progress=[
        {
            "incident_id": row["incident_id"],
            "chosen_option_ids": json.loads(row["chosen_option_ids"]),
            "is_completed": bool(row["is_completed"]),
            "debrief_viewed": bool(row["debrief_viewed"]),
            "updated_at": row["updated_at"],
        }
        for row in rows
    ])


@bp.put("/progress/<incident_id>")
@token_required
def put_progress(incident_id):
    if not _ID_RE.fullmatch(incident_id):
        raise ApiError(404, "incident_not_found", "This incident could not be found.")

    data = _body()
    chosen = data.get("chosen_option_ids", [])
    completed = data.get("is_completed", False)
    debrief_viewed = data.get("debrief_viewed", False)
    if (
        not isinstance(chosen, list)
        or len(chosen) > 100
        or any(not isinstance(value, str) or not value or len(value) > 60 for value in chosen)
        or not isinstance(completed, bool)
        or not isinstance(debrief_viewed, bool)
    ):
        raise ApiError(422, "validation_error", "Invalid incident progress.", {"progress": "Check chosen options and completion flags."})

    db = get_db()
    known = db.execute(
        "SELECT 1 FROM incident_catalogue WHERE incident_id = ? AND is_active = 1",
        (incident_id,),
    ).fetchone()
    if known is None:
        raise ApiError(404, "incident_not_found", "This incident could not be found.")

    db.execute(
        "INSERT INTO incident_progress "
        "(user_id, incident_id, chosen_option_ids, is_completed, debrief_viewed) "
        "VALUES (?, ?, ?, ?, ?) "
        "ON CONFLICT(user_id, incident_id) DO UPDATE SET "
        "chosen_option_ids = excluded.chosen_option_ids, "
        "is_completed = MAX(incident_progress.is_completed, excluded.is_completed), "
        "debrief_viewed = MAX(incident_progress.debrief_viewed, excluded.debrief_viewed), "
        "updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now')",
        (g.current_user["id"], incident_id, json.dumps(chosen), int(completed), int(debrief_viewed)),
    )
    db.execute(
        "INSERT INTO user_learning_state (user_id) VALUES (?) "
        "ON CONFLICT(user_id) DO UPDATE SET last_activity_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now')",
        (g.current_user["id"],),
    )
    db.commit()
    return jsonify(status="saved")
