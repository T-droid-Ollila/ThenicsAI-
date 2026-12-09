"""Smoke and authorization tests, independent of external Supabase credentials."""
from fastapi.testclient import TestClient
from app.main import app
from app.auth import current_user_id


def test_public_catalog():
    with TestClient(app) as client:
        response = client.get("/health")
        assert response.status_code == 200
        data = client.get("/v1/exercises").json()
        assert len(data["items"]) >= 2
        assert "illustrative" in data["data_status"]


def test_auth_required():
    with TestClient(app) as client:
        assert client.get("/v1/profile").status_code == 401
        assert client.post("/v1/sessions", json={"exercise_id": "pushup", "reps": 2, "duration_seconds": 10}).status_code == 401


def test_user_isolation():
    with TestClient(app) as client:
        app.dependency_overrides[current_user_id] = lambda: "user-alpha"
        try:
            r = client.put("/v1/profile", json={"display_name": "A", "goal": "Build strength", "level": "Beginner", "equipment": "None"})
            assert r.status_code == 200
            assert client.post("/v1/sessions", json={"exercise_id": "pushup", "reps": 8, "duration_seconds": 60}).status_code == 201
            assert len(client.get("/v1/sessions").json()["items"]) >= 1
        finally:
            app.dependency_overrides.clear()
        app.dependency_overrides[current_user_id] = lambda: "user-beta"
        try:
            assert client.get("/v1/sessions").json()["items"] == []
        finally:
            app.dependency_overrides.clear()
