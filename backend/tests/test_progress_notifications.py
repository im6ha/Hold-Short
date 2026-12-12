"""Tests for device registration, progress sync and FCM reminder eligibility."""

import unittest
from datetime import datetime, timedelta, timezone

from tests.helpers import ApiTestCase, VALID


SAMPLE_INCIDENT = {
    "id": "training-case",
    "name": "Training Flight",
    "year": 2020,
    "location": "Test Range",
    "category": "weather",
    "event_category": "Low visibility",
    "aircraft": "Cessna 172",
    "region": "North",
    "weather": "Overcast",
    "duration_minutes": 10,
    "difficulty": "beginner",
    "is_free": True,
    "teaser": "A visibility scenario.",
    "role": "First Officer",
    "role_task": "Support the pilot.",
    "moment_title": "Visibility drops",
    "moment_summary": "Approach · 2,000 ft",
    "situation": "Visibility is reducing.",
    "briefing_note": "Review the situation and choose a safe response.",
    "decisions": [{
        "id": "training-1",
        "time_label": "T+00",
        "situation": "Visibility is reducing.",
        "question": "What should you do?",
        "options": [
            {"id": "training-1a", "text": "Go around.", "consequence": "The aircraft climbs.", "why_it_matters": "Maintains safety margins."},
            {"id": "training-1b", "text": "Continue regardless.", "consequence": "The approach continues.", "why_it_matters": "Conditions must be assessed."},
        ],
    }],
    "debrief": {
        "outcome_title": "Safe outcome",
        "outcome_summary": "The crew maintained safe margins.",
        "source": "Training scenario",
        "factors": [{"title": "Visibility", "description": "Visibility affects approach safety."}],
        "lessons": ["Go around when required."],
    },
}


class ProgressAndDeviceApiTests(ApiTestCase, unittest.TestCase):
    def _token_for_role(self, role):
        email = f"{role}-notify@example.com"
        self.register(email=email, nickname=role.title())
        self.db_execute("UPDATE users SET role = ? WHERE email = ?", (role, email))
        return self.login(email=email, password=VALID["password"]).get_json()["access_token"]

    def test_device_tokens_can_be_registered_and_unregistered(self):
        token = self._token_for_role("regular")
        headers = {"Authorization": f"Bearer {token}"}
        fcm_token = "fcm-device-token-for-testing-0123456789"

        response = self.client.post(
            "/api/devices", headers=headers,
            json={"token": fcm_token, "platform": "android"},
        )
        self.assertEqual(response.status_code, 200, response.get_json())
        self.assertEqual(self.db_rows("SELECT platform FROM devices WHERE fcm_token = ?", (fcm_token,))[0]["platform"], "android")

        response = self.client.post(
            "/api/devices/unregister", headers=headers, json={"token": fcm_token}
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(self.db_rows("SELECT * FROM devices WHERE fcm_token = ?", (fcm_token,)), [])

    def test_progress_catalogue_and_progress_round_trip(self):
        token = self._token_for_role("regular")
        headers = {"Authorization": f"Bearer {token}"}
        manifest = self.client.post(
            "/api/progress/catalogue",
            headers=headers,
            json={"incidents": [{"id": "training-case", "is_free": True}], "removed_ids": []},
        )
        self.assertEqual(manifest.status_code, 200, manifest.get_json())

        saved = self.client.put(
            "/api/progress/training-case",
            headers=headers,
            json={
                "chosen_option_ids": ["training-1a"],
                "is_completed": False,
                "debrief_viewed": False,
            },
        )
        self.assertEqual(saved.status_code, 200, saved.get_json())
        response = self.client.get("/api/progress", headers=headers)
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.get_json()["progress"][0]["chosen_option_ids"], ["training-1a"])

    def test_invalid_or_unknown_progress_is_rejected(self):
        token = self._token_for_role("regular")
        headers = {"Authorization": f"Bearer {token}"}
        response = self.client.put(
            "/api/progress/not-known",
            headers=headers,
            json={"chosen_option_ids": [], "is_completed": True},
        )
        self.assertEqual(response.status_code, 404)

    def test_new_pro_incident_push_only_targets_pro_and_admin_devices(self):
        regular = self._token_for_role("regular")
        pro = self._token_for_role("pro")
        admin = self._token_for_role("admin")
        for bearer, fcm_token in [
            (regular, "regular-fcm-token-0123456789012345"),
            (pro, "pro-fcm-token-012345678901234567890"),
            (admin, "admin-fcm-token-01234567890123456"),
        ]:
            self.client.post(
                "/api/devices",
                headers={"Authorization": f"Bearer {bearer}"},
                json={"token": fcm_token, "platform": "android"},
            )

        sent = []
        self.app.extensions["fcm_sender"] = lambda tokens, **kwargs: sent.extend(tokens) or len(tokens)
        admin_headers = {"Authorization": f"Bearer {admin}"}
        pro_incident = {**SAMPLE_INCIDENT, "id": "pro-training", "is_free": False}
        response = self.client.post("/api/admin/incidents", headers=admin_headers, json=pro_incident)
        self.assertEqual(response.status_code, 201, response.get_json())
        self.assertEqual(set(sent), {"pro-fcm-token-012345678901234567890", "admin-fcm-token-01234567890123456"})
        self.assertNotIn("regular-fcm-token-0123456789012345", sent)

    def test_reminders_repeat_after_three_days_and_stop_when_all_available_incidents_are_done(self):
        regular_token = self._token_for_role("regular")
        pro_token = self._token_for_role("pro")
        regular_id = self.db_rows("SELECT id FROM users WHERE email = 'regular-notify@example.com'")[0]["id"]
        pro_id = self.db_rows("SELECT id FROM users WHERE email = 'pro-notify@example.com'")[0]["id"]

        self.db_execute(
            "INSERT INTO incident_catalogue (incident_id, is_free, source) VALUES ('free-one', 1, 'client')"
        )
        self.db_execute(
            "INSERT INTO incident_catalogue (incident_id, is_free, source) VALUES ('pro-one', 0, 'client')"
        )
        self.db_execute(
            "INSERT INTO devices (fcm_token, user_id, platform) VALUES (?, ?, 'android')",
            ("regular-reminder-token-1234567890", regular_id),
        )
        self.db_execute(
            "INSERT INTO devices (fcm_token, user_id, platform) VALUES (?, ?, 'android')",
            ("pro-reminder-token-123456789012", pro_id),
        )
        old_activity = "2026-12-01T09:00:00+00:00"
        self.db_execute(
            "UPDATE user_learning_state SET last_activity_at = ? WHERE user_id IN (?, ?)",
            (old_activity, regular_id, pro_id),
        )
        # Regular has completed every free incident, but Pro still has one left.
        self.db_execute(
            "INSERT INTO incident_progress (user_id, incident_id, is_completed) VALUES (?, 'free-one', 1)",
            (regular_id,),
        )
        self.db_execute(
            "INSERT INTO incident_progress (user_id, incident_id, is_completed) VALUES (?, 'free-one', 1)",
            (pro_id,),
        )

        sent = []
        self.app.extensions["fcm_sender"] = lambda tokens, **kwargs: sent.extend(tokens) or len(tokens)
        from hold_short_api.notifications import send_due_learning_reminders

        now = datetime(2026, 12, 12, 9, 0, tzinfo=timezone.utc)
        first = send_due_learning_reminders(now)
        self.assertEqual(first["sent"], 1)
        self.assertEqual(sent, ["pro-reminder-token-123456789012"])

        # Same cycle is idempotent; the sent timestamp prevents duplicate pushes.
        second = send_due_learning_reminders(now)
        self.assertEqual(second["sent"], 0)

        # An unfinished learner gets another reminder after the next 3-day interval.
        third = send_due_learning_reminders(now + timedelta(days=3))
        self.assertEqual(third["sent"], 1)
        self.assertEqual(sent.count("pro-reminder-token-123456789012"), 2)

        # Pro completes the last available incident: no more reminders.
        self.db_execute(
            "INSERT INTO incident_progress (user_id, incident_id, is_completed) VALUES (?, 'pro-one', 1)",
            (pro_id,),
        )
        later = send_due_learning_reminders(now + timedelta(days=6))
        self.assertEqual(later["sent"], 0)

    def test_new_free_incident_push_targets_all_notification_enabled_roles(self):
        regular = self._token_for_role("regular")
        pro = self._token_for_role("pro")
        admin = self._token_for_role("admin")
        tokens = {
            regular: "regular-free-fcm-token-0123456789",
            pro: "pro-free-fcm-token-01234567890123",
            admin: "admin-free-fcm-token-012345678901",
        }
        for bearer, fcm_token in tokens.items():
            self.client.post(
                "/api/devices",
                headers={"Authorization": f"Bearer {bearer}"},
                json={"token": fcm_token, "platform": "android"},
            )

        sent = []
        self.app.extensions["fcm_sender"] = lambda batch, **kwargs: sent.extend(batch) or len(batch)
        response = self.client.post(
            "/api/admin/incidents",
            headers={"Authorization": f"Bearer {admin}"},
            json={**SAMPLE_INCIDENT, "id": "free-training", "is_free": True},
        )
        self.assertEqual(response.status_code, 201, response.get_json())
        self.assertEqual(set(sent), set(tokens.values()))

    def test_notification_preferences_can_disable_delivery(self):
        token = self._token_for_role("regular")
        response = self.client.post(
            "/api/notifications/preferences",
            headers={"Authorization": f"Bearer {token}"},
            json={"enabled": False},
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.get_json(), {"enabled": False})
        user_id = self.db_rows("SELECT id FROM users WHERE email = 'regular-notify@example.com'")[0]["id"]
        enabled = self.db_rows(
            "SELECT notifications_enabled FROM user_learning_state WHERE user_id = ?", (user_id,)
        )[0]["notifications_enabled"]
        self.assertEqual(enabled, 0)


if __name__ == "__main__":
    unittest.main()
