import unittest

from tests.helpers import ApiTestCase, VALID
from hold_short_api.seeds import seed_demo_users


SAMPLE_INCIDENT = {
    "id": "demo-case",
    "name": "Demo Flight",
    "year": 2020,
    "location": "Test Airport",
    "category": "mechanical",
    "event_category": "System failure",
    "aircraft": "A320",
    "region": "Test Region",
    "weather": "Clear",
    "duration_minutes": 12,
    "difficulty": "beginner",
    "is_free": True,
    "teaser": "A practice scenario.",
    "role": "Captain",
    "role_task": "Maintain control and assess the situation.",
    "moment_title": "System failure",
    "moment_summary": "Climb · 5,000 ft",
    "situation": "A system warning appears.",
    "briefing_note": "Choose the safest response.",
    "decisions": [{
        "id": "demo-case-1",
        "time_label": "T+00 minutes",
        "situation": "A warning appears.",
        "question": "What do you do?",
        "options": [
            {"id": "demo-case-1a", "text": "Stabilize the aircraft.", "consequence": "The aircraft remains stable.", "why_it_matters": "Control comes first."},
            {"id": "demo-case-1b", "text": "Ignore the warning.", "consequence": "The situation worsens.", "why_it_matters": "Warnings need assessment."},
        ],
    }],
    "debrief": {
        "outcome_title": "Safe outcome",
        "outcome_summary": "The crew handled the warning.",
        "source": "Training scenario",
        "factors": [{"title": "Workload", "description": "Prioritize tasks."}],
        "lessons": ["Maintain control first."],
    },
}


class UserRoleTests(ApiTestCase, unittest.TestCase):
    def test_registration_cannot_assign_privileged_role(self):
        response = self.register(role="admin")
        self.assertEqual(response.status_code, 201)
        self.assertEqual(response.get_json()["user"]["role"], "regular")
        self.assertEqual(self.db_rows("SELECT role FROM users")[0]["role"], "regular")

    def test_demo_seed_creates_three_roles_and_is_idempotent(self):
        with self.app.app_context():
            self.assertEqual(seed_demo_users(), 3)
            self.assertEqual(seed_demo_users(), 0)
        rows = self.db_rows("SELECT email, role, password_hash FROM users ORDER BY email")
        self.assertEqual(len(rows), 3)
        self.assertEqual({row["role"] for row in rows}, {"admin", "pro", "regular"})
        self.assertTrue(all(row["password_hash"] for row in rows))


class AdminApiTests(ApiTestCase, unittest.TestCase):
    def _token_for(self, role):
        email = f"{role}@example.com"
        response = self.register(email=email, nickname=role.title())
        user_id = response.get_json()["user"]["id"]
        self.db_execute("UPDATE users SET role = ? WHERE id = ?", (role, user_id))
        return self.login(email=email, password=VALID["password"]).get_json()["access_token"]

    def test_only_admin_can_read_dashboard_and_manage_incidents(self):
        regular_token = self._token_for("regular")
        pro_token = self._token_for("pro")
        admin_token = self._token_for("admin")
        for token in (regular_token, pro_token):
            headers = {"Authorization": f"Bearer {token}"}
            response = self.client.get("/api/admin/dashboard", headers=headers)
            self.assertEqual(response.status_code, 403)
            response = self.client.get("/api/admin/incidents", headers=headers)
            self.assertEqual(response.status_code, 403)
        response = self.client.get("/api/admin/dashboard", headers={"Authorization": f"Bearer {admin_token}"})
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.get_json()["users_admin"], 1)

    def test_pro_incidents_are_hidden_from_anonymous_and_regular_users(self):
        admin_token = self._token_for("admin")
        regular_token = self._token_for("regular")
        pro_token = self._token_for("pro")
        headers = {"Authorization": f"Bearer {admin_token}"}
        pro_incident = {**SAMPLE_INCIDENT, "id": "pro-case", "is_free": False}
        self.assertEqual(
            self.client.post("/api/admin/incidents", json=pro_incident, headers=headers).status_code,
            201,
        )

        anonymous_response = self.client.get("/api/incidents").get_json()
        regular_response = self.client.get(
            "/api/incidents", headers={"Authorization": f"Bearer {regular_token}"}
        ).get_json()
        pro_response = self.client.get(
            "/api/incidents", headers={"Authorization": f"Bearer {pro_token}"}
        ).get_json()
        anonymous = anonymous_response["incidents"]
        regular = regular_response["incidents"]
        pro = pro_response["incidents"]
        self.assertNotIn("pro-case", [item["id"] for item in anonymous])
        self.assertNotIn("pro-case", [item["id"] for item in regular])
        self.assertIn("pro-case", anonymous_response["locked_ids"])
        self.assertIn("pro-case", regular_response["locked_ids"])
        self.assertEqual(pro_response["locked_ids"], [])
        self.assertIn("pro-case", [item["id"] for item in pro])

        hidden = self.client.get(
            "/api/incidents/pro-case", headers={"Authorization": f"Bearer {regular_token}"}
        )
        visible = self.client.get(
            "/api/incidents/pro-case", headers={"Authorization": f"Bearer {pro_token}"}
        )
        self.assertEqual(hidden.status_code, 404)
        self.assertEqual(visible.status_code, 200)

    def test_admin_can_create_update_list_and_delete_incident(self):
        token = self._token_for("admin")
        headers = {"Authorization": f"Bearer {token}"}
        created = self.client.post("/api/admin/incidents", json=SAMPLE_INCIDENT, headers=headers)
        self.assertEqual(created.status_code, 201, created.get_json())
        self.assertEqual(created.get_json()["incident"]["id"], "demo-case")

        public = self.client.get("/api/incidents")
        self.assertEqual(public.status_code, 200)
        self.assertEqual(public.get_json()["incidents"][0]["name"], "Demo Flight")

        updated = {**SAMPLE_INCIDENT, "name": "Updated Demo Flight"}
        response = self.client.put("/api/admin/incidents/demo-case", json=updated, headers=headers)
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.get_json()["incident"]["name"], "Updated Demo Flight")

        response = self.client.delete("/api/admin/incidents/demo-case", headers=headers)
        self.assertEqual(response.status_code, 200)
        catalogue = self.client.get("/api/incidents").get_json()
        self.assertEqual(catalogue["incidents"], [])
        self.assertEqual(catalogue["removed_ids"], ["demo-case"])

    def test_admin_rejects_invalid_nested_decisions(self):
        token = self._token_for("admin")
        invalid = {**SAMPLE_INCIDENT, "decisions": []}
        response = self.client.post(
            "/api/admin/incidents", json=invalid,
            headers={"Authorization": f"Bearer {token}"},
        )
        self.assertEqual(response.status_code, 422)


if __name__ == "__main__":
    unittest.main()
