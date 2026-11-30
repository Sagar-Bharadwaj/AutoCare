import unittest
from unittest.mock import patch

from app import create_app
from werkzeug.security import generate_password_hash


class AuthenticationRouteTests(unittest.TestCase):
    def setUp(self):
        app = create_app()
        app.config.update(TESTING=True, SECRET_KEY="test-secret")
        self.client = app.test_client()

    @staticmethod
    def user_record(is_active=True):
        return {
            "user_id": 7,
            "username": "testuser",
            "password_hash": generate_password_hash("correct-password"),
            "role": "customer",
            "is_active": is_active,
        }

    def test_login_success_stores_user_in_session(self):
        with patch("routes.auth.fetch_one", return_value=self.user_record()):
            response = self.client.post(
                "/login",
                data={"username": "testuser", "password": "correct-password"},
            )

        self.assertEqual(response.status_code, 302)
        self.assertEqual(response.headers["Location"], "/")
        with self.client.session_transaction() as session:
            self.assertEqual(session["user_id"], 7)
            self.assertEqual(session["username"], "testuser")
            self.assertEqual(session["role"], "customer")

    def test_login_rejects_incorrect_password(self):
        with patch("routes.auth.fetch_one", return_value=self.user_record()):
            response = self.client.post(
                "/login",
                data={"username": "testuser", "password": "wrong-password"},
            )

        self.assertEqual(response.status_code, 200)
        self.assertIn(b"Invalid username or password", response.data)
        self.assertEqual(self.client.get("/api/session").status_code, 401)

    def test_login_rejects_inactive_user(self):
        with patch("routes.auth.fetch_one", return_value=self.user_record(is_active=False)):
            response = self.client.post(
                "/login",
                data={"username": "testuser", "password": "correct-password"},
            )

        self.assertEqual(response.status_code, 200)
        self.assertIn(b"Invalid username or password", response.data)

    def test_dashboard_redirects_unauthenticated_user_to_login(self):
        response = self.client.get("/")

        self.assertEqual(response.status_code, 302)
        self.assertEqual(response.headers["Location"], "/login")

    def test_session_endpoint_returns_authenticated_user(self):
        with self.client.session_transaction() as session:
            session["user_id"] = 7
            session["username"] = "testuser"
            session["role"] = "customer"

        response = self.client.get("/api/session")

        self.assertEqual(response.status_code, 200)
        self.assertEqual(
            response.get_json(),
            {"user_id": 7, "username": "testuser", "role": "customer"},
        )

    def test_logout_clears_session(self):
        with self.client.session_transaction() as session:
            session["user_id"] = 7
            session["username"] = "testuser"
            session["role"] = "customer"

        response = self.client.get("/logout")

        self.assertEqual(response.status_code, 302)
        self.assertEqual(response.headers["Location"], "/login")
        self.assertEqual(self.client.get("/api/session").status_code, 401)


if __name__ == "__main__":
    unittest.main()
