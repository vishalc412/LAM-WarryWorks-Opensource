"""
Authentication API Tests
"""

import pytest
from fastapi.testclient import TestClient


class TestAuthentication:
    """Test authentication endpoints"""

    def test_login_success(self, client: TestClient):
        """Test successful login"""
        response = client.post(
            "/api/v1/auth/login",
            json={
                "username": "admin@warryworks.com",
                "password": "Admin@123"
            }
        )

        assert response.status_code == 200
        data = response.json()
        assert "access_token" in data
        assert "refresh_token" in data
        assert data["token_type"] == "bearer"

    def test_login_invalid_credentials(self, client: TestClient):
        """Test login with invalid credentials"""
        response = client.post(
            "/api/v1/auth/login",
            json={
                "username": "invalid@example.com",
                "password": "wrongpassword"
            }
        )

        assert response.status_code == 401
        data = response.json()
        assert data["success"] is False
        assert "error" in data

    def test_login_missing_fields(self, client: TestClient):
        """Test login with missing fields"""
        response = client.post(
            "/api/v1/auth/login",
            json={"username": "test@example.com"}
        )

        assert response.status_code == 422

    def test_get_current_user(self, client: TestClient, auth_headers: dict):
        """Test get current user endpoint"""
        response = client.get(
            "/api/v1/auth/me",
            headers=auth_headers
        )

        assert response.status_code == 200
        data = response.json()
        assert data["success"] is True
        assert "data" in data

    def test_get_current_user_unauthorized(self, client: TestClient):
        """Test get current user without token"""
        response = client.get("/api/v1/auth/me")

        assert response.status_code == 403  # HTTPBearer returns 403


    def test_refresh_token(self, client: TestClient):
        """Test token refresh"""
        # First login
        login_response = client.post(
            "/api/v1/auth/login",
            json={
                "username": "admin@warryworks.com",
                "password": "Admin@123"
            }
        )

        refresh_token = login_response.json()["refresh_token"]

        # Refresh
        response = client.post(
            "/api/v1/auth/refresh",
            json={"refresh_token": refresh_token}
        )

        assert response.status_code == 200
        data = response.json()
        assert "access_token" in data

    def test_logout(self, client: TestClient, auth_headers: dict):
        """Test logout"""
        response = client.post(
            "/api/v1/auth/logout",
            headers=auth_headers
        )

        assert response.status_code == 200
        data = response.json()
        assert data["success"] is True
