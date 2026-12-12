"""Public incident catalogue and admin-only incident management endpoints."""

import json
import re
import sqlite3

from flask import Blueprint, g, jsonify, request

from .auth import admin_required, token_optional, token_required
from .db import get_db
from .errors import ApiError

bp = Blueprint("incidents", __name__, url_prefix="/api")

_ID_RE = re.compile(r"^[a-z0-9][a-z0-9_-]{1,49}$")
_CATEGORIES = {"runwaySafety", "weather", "mechanical", "fuel"}
_DIFFICULTIES = {"beginner", "intermediate", "advanced"}
_TEXT_LIMITS = {
    "name": 100, "location": 120, "event_category": 100, "aircraft": 100,
    "region": 120, "weather": 160, "teaser": 1000, "role": 80,
    "role_task": 500, "moment_title": 100, "moment_summary": 160,
    "situation": 2000, "briefing_note": 2000,
}


def _string(data, key, *, maximum=2000):
    value = data.get(key)
    if not isinstance(value, str) or not value.strip():
        raise ApiError(422, "validation_error", "Please correct the incident fields.", {key: f"{key} is required."})
    value = value.strip()
    if len(value) > maximum:
        raise ApiError(422, "validation_error", "Please correct the incident fields.", {key: f"{key} must be at most {maximum} characters."})
    return value


def _validate_incident(data):
    if not isinstance(data, dict):
        raise ApiError(400, "invalid_json", "Request body must be a JSON object.")

    incident_id = _string(data, "id", maximum=50)
    if not _ID_RE.fullmatch(incident_id):
        raise ApiError(422, "validation_error", "Please correct the incident fields.", {"id": "Use 2-50 lowercase letters, numbers, hyphens or underscores."})

    clean = {"id": incident_id}
    for key, maximum in _TEXT_LIMITS.items():
        clean[key] = _string(data, key, maximum=maximum)

    year = data.get("year")
    if isinstance(year, bool) or not isinstance(year, int) or not 1900 <= year <= 2100:
        raise ApiError(422, "validation_error", "Please correct the incident fields.", {"year": "Enter a year between 1900 and 2100."})
    clean["year"] = year

    duration = data.get("duration_minutes")
    if isinstance(duration, bool) or not isinstance(duration, int) or not 1 <= duration <= 180:
        raise ApiError(422, "validation_error", "Please correct the incident fields.", {"duration_minutes": "Duration must be between 1 and 180 minutes."})
    clean["duration_minutes"] = duration

    category = data.get("category")
    if not isinstance(category, str) or category not in _CATEGORIES:
        raise ApiError(422, "validation_error", "Please correct the incident fields.", {"category": "Choose a valid incident category."})
    clean["category"] = category

    difficulty = data.get("difficulty")
    if not isinstance(difficulty, str) or difficulty not in _DIFFICULTIES:
        raise ApiError(422, "validation_error", "Please correct the incident fields.", {"difficulty": "Choose a valid difficulty."})
    clean["difficulty"] = difficulty

    is_free = data.get("is_free")
    if not isinstance(is_free, bool):
        raise ApiError(422, "validation_error", "Please correct the incident fields.", {"is_free": "Choose whether the incident is free."})
    clean["is_free"] = is_free

    decisions = data.get("decisions")
    if not isinstance(decisions, list) or not decisions:
        raise ApiError(422, "validation_error", "Add at least one decision.", {"decisions": "At least one decision is required."})
    clean_decisions = []
    for i, decision in enumerate(decisions):
        prefix = f"decisions[{i}]"
        if not isinstance(decision, dict):
            raise ApiError(422, "validation_error", "A decision is invalid.", {"decisions": "Each decision must be an object."})
        options = decision.get("options")
        if not isinstance(options, list) or len(options) < 2:
            raise ApiError(422, "validation_error", "Each decision needs at least two options.", {"decisions": "Each decision needs at least two options."})
        clean_decision = {
            "id": _string(decision, "id", maximum=60),
            "time_label": _string(decision, "time_label", maximum=80),
            "situation": _string(decision, "situation", maximum=2000),
            "question": _string(decision, "question", maximum=500),
            "options": [],
        }
        for option in options:
            if not isinstance(option, dict):
                raise ApiError(422, "validation_error", "A decision option is invalid.")
            clean_decision["options"].append({
                "id": _string(option, "id", maximum=60),
                "text": _string(option, "text", maximum=1000),
                "consequence": _string(option, "consequence", maximum=2000),
                "why_it_matters": _string(option, "why_it_matters", maximum=2000),
            })
        clean_decisions.append(clean_decision)
    clean["decisions"] = clean_decisions

    debrief = data.get("debrief")
    if not isinstance(debrief, dict):
        raise ApiError(422, "validation_error", "A debrief is required.", {"debrief": "A debrief is required."})
    factors = debrief.get("factors")
    lessons = debrief.get("lessons")
    if not isinstance(factors, list) or not isinstance(lessons, list) or not lessons:
        raise ApiError(422, "validation_error", "Complete the debrief content.", {"debrief": "Factors and at least one lesson are required."})
    clean["debrief"] = {
        "outcome_title": _string(debrief, "outcome_title", maximum=160),
        "outcome_summary": _string(debrief, "outcome_summary", maximum=3000),
        "source": _string(debrief, "source", maximum=500),
        "factors": [
            {"title": _string(item, "title", maximum=160), "description": _string(item, "description", maximum=1000)}
            for item in factors if isinstance(item, dict)
        ],
        "lessons": [lesson.strip() for lesson in lessons if isinstance(lesson, str) and lesson.strip()],
    }
    if len(clean["debrief"]["factors"]) != len(factors) or len(clean["debrief"]["lessons"]) != len(lessons):
        raise ApiError(422, "validation_error", "Complete the debrief content.", {"debrief": "Each factor and lesson must contain text."})
    return clean


def _incident_rows():
    rows = get_db().execute("SELECT payload FROM incidents ORDER BY created_at, id").fetchall()
    return [json.loads(row["payload"]) for row in rows]


def _removed_incident_ids():
    rows = get_db().execute("SELECT id FROM incident_deletions ORDER BY id").fetchall()
    return [row["id"] for row in rows]


@bp.get("/incidents")
@token_optional
def public_incidents():
    """Free catalogue for anonymous/regular users; Pro/admin accounts see all."""
    rows = _incident_rows()
    user = getattr(g, "current_user", None)
    can_view_pro = user is not None and user["role"] in {"pro", "admin"}
    locked_ids = []
    if not can_view_pro:
        locked_ids = [incident["id"] for incident in rows if incident.get("is_free") is False]
        rows = [incident for incident in rows if incident.get("is_free") is True]
    return jsonify(
        incidents=rows,
        locked_ids=locked_ids,
        removed_ids=_removed_incident_ids(),
    )


@bp.get("/incidents/<incident_id>")
@token_optional
def public_incident(incident_id):
    row = get_db().execute("SELECT payload FROM incidents WHERE id = ?", (incident_id,)).fetchone()
    if row is None:
        raise ApiError(404, "incident_not_found", "This incident could not be found.")
    incident = json.loads(row["payload"])
    user = getattr(g, "current_user", None)
    can_view_pro = user is not None and user["role"] in {"pro", "admin"}
    if incident.get("is_free") is not True and not can_view_pro:
        raise ApiError(404, "incident_not_found", "This incident could not be found.")
    return jsonify(incident=incident)


@bp.get("/admin/dashboard")
@token_required
@admin_required
def admin_dashboard():
    db = get_db()
    user_counts = {row["role"]: row["count"] for row in db.execute("SELECT role, COUNT(*) AS count FROM users GROUP BY role")}
    return jsonify({
        "users_total": sum(user_counts.values()),
        "users_admin": user_counts.get("admin", 0),
        "users_pro": user_counts.get("pro", 0),
        "users_regular": user_counts.get("regular", 0),
        "incidents_total": db.execute("SELECT COUNT(*) FROM incidents").fetchone()[0],
    })




@bp.post("/admin/incidents/bootstrap")
@token_required
@admin_required
def admin_bootstrap_bundled_incidents():
    """Import the app's bundled scenarios once so admins can manage them too."""
    db = get_db()
    marker = db.execute("SELECT value FROM app_metadata WHERE key = 'bundled_incidents_bootstrapped'").fetchone()
    if marker is not None:
        return jsonify(status="already_bootstrapped", seeded=0)

    body = request.get_json(silent=True)
    supplied = body.get("incidents") if isinstance(body, dict) else None
    if not isinstance(supplied, list) or len(supplied) > 100:
        raise ApiError(422, "validation_error", "A list of bundled incidents is required.", {"incidents": "Supply up to 100 incidents."})

    seeded = 0
    for item in supplied:
        clean = _validate_incident(item)
        deleted = db.execute("SELECT 1 FROM incident_deletions WHERE id = ?", (clean["id"],)).fetchone()
        if deleted is not None:
            continue
        cursor = db.execute(
            "INSERT OR IGNORE INTO incidents (id, payload, created_by, updated_by) VALUES (?, ?, ?, ?)",
            (clean["id"], json.dumps(clean, ensure_ascii=False), g.current_user["id"], g.current_user["id"]),
        )
        db.execute(
            "INSERT INTO incident_catalogue (incident_id, is_free, is_active, source) "
            "VALUES (?, ?, 1, 'admin') ON CONFLICT(incident_id) DO UPDATE SET "
            "is_free = excluded.is_free, is_active = 1, source = 'admin', "
            "updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now')",
            (clean["id"], 1 if clean["is_free"] else 0),
        )
        seeded += cursor.rowcount
    db.execute("INSERT INTO app_metadata (key, value) VALUES ('bundled_incidents_bootstrapped', '1')")
    db.commit()
    return jsonify(status="bootstrapped", seeded=seeded)


@bp.get("/admin/incidents")
@token_required
@admin_required
def admin_list_incidents():
    return jsonify(incidents=_incident_rows())


@bp.post("/admin/incidents")
@token_required
@admin_required
def admin_create_incident():
    clean = _validate_incident(request.get_json(silent=True))
    db = get_db()
    try:
        db.execute("DELETE FROM incident_deletions WHERE id = ?", (clean["id"],))
        db.execute(
            "INSERT INTO incidents (id, payload, created_by, updated_by) VALUES (?, ?, ?, ?)",
            (clean["id"], json.dumps(clean, ensure_ascii=False), g.current_user["id"], g.current_user["id"]),
        )
        db.execute(
            "INSERT INTO incident_catalogue (incident_id, is_free, is_active, source) "
            "VALUES (?, ?, 1, 'admin') ON CONFLICT(incident_id) DO UPDATE SET "
            "is_free = excluded.is_free, is_active = 1, source = 'admin', "
            "updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now')",
            (clean["id"], 1 if clean["is_free"] else 0),
        )
        db.commit()
    except sqlite3.IntegrityError:
        db.rollback()
        raise ApiError(409, "incident_id_taken", "An incident with this ID already exists.", {"id": "Choose a different incident ID."})
    from .notifications import notify_new_incident
    notify_new_incident(clean)
    return jsonify(incident=clean), 201


@bp.put("/admin/incidents/<incident_id>")
@token_required
@admin_required
def admin_update_incident(incident_id):
    clean = _validate_incident(request.get_json(silent=True))
    if clean["id"] != incident_id:
        raise ApiError(422, "validation_error", "The incident ID cannot be changed while editing.", {"id": "The incident ID must remain unchanged."})
    db = get_db()
    cursor = db.execute(
        "UPDATE incidents SET payload = ?, updated_by = ?, updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now') WHERE id = ?",
        (json.dumps(clean, ensure_ascii=False), g.current_user["id"], incident_id),
    )
    if cursor.rowcount == 0:
        db.rollback()
        raise ApiError(404, "incident_not_found", "This incident could not be found.")
    db.execute(
        "INSERT INTO incident_catalogue (incident_id, is_free, is_active, source) "
        "VALUES (?, ?, 1, 'admin') ON CONFLICT(incident_id) DO UPDATE SET "
        "is_free = excluded.is_free, is_active = 1, source = 'admin', "
        "updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now')",
        (incident_id, 1 if clean["is_free"] else 0),
    )
    db.commit()
    return jsonify(incident=clean)


@bp.delete("/admin/incidents/<incident_id>")
@token_required
@admin_required
def admin_delete_incident(incident_id):
    db = get_db()
    cursor = db.execute("DELETE FROM incidents WHERE id = ?", (incident_id,))
    if cursor.rowcount == 0:
        raise ApiError(404, "incident_not_found", "This incident could not be found.")
    db.execute(
        "INSERT OR REPLACE INTO incident_deletions (id, deleted_by) VALUES (?, ?)",
        (incident_id, g.current_user["id"]),
    )
    db.execute(
        "UPDATE incident_catalogue SET is_active = 0, "
        "updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now') WHERE incident_id = ?",
        (incident_id,),
    )
    db.commit()
    return jsonify(status="deleted", id=incident_id)
