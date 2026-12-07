from collections.abc import Generator

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import Session
from sqlalchemy.pool import StaticPool

from app.core.database import get_db
from app.main import app
from app.models.identity import Base


@pytest.fixture
def client() -> Generator[TestClient, None, None]:
    engine = create_engine(
        "sqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    Base.metadata.create_all(engine)

    def override_get_db() -> Generator[Session, None, None]:
        with Session(engine) as session:
            yield session

    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as test_client:
        yield test_client
    app.dependency_overrides.clear()
    engine.dispose()


def authenticated_client(client: TestClient) -> dict[str, str]:
    client.post(
        "/api/v1/auth/register",
        json={"email": "guardian@example.com", "password": "password123"},
    )
    response = client.post(
        "/api/v1/auth/login",
        json={"email": "guardian@example.com", "password": "password123"},
    )
    return {"Authorization": f"Bearer {response.json()['access_token']}"}


def test_guardian_can_create_child_activity_and_view_generated_alert(client: TestClient) -> None:
    headers = authenticated_client(client)
    child = client.post("/api/v1/children", headers=headers, json={"name": "Asha", "age": 12})
    assert child.status_code == 201
    child_id = child.json()["id"]

    activity = client.post(
        f"/api/v1/children/{child_id}/activities",
        headers=headers,
        json={"kind": "message", "content": "threatening message", "risk_score": 85},
    )
    assert activity.status_code == 201

    alerts = client.get("/api/v1/alerts?status=open", headers=headers)
    assert alerts.status_code == 200
    assert alerts.json()[0]["severity"] == "high"
    assert alerts.json()[0]["child_id"] == child_id


def test_child_records_require_authentication_and_guardian_ownership(client: TestClient) -> None:
    assert client.post("/api/v1/children", json={"name": "Asha", "age": 12}).status_code == 401
    headers = authenticated_client(client)
    assert client.post("/api/v1/children/999/activities", headers=headers, json={"kind": "text", "content": "x"}).status_code == 404


def test_text_analysis_records_activity_and_exposes_reasons(client: TestClient) -> None:
    headers = authenticated_client(client)
    child = client.post("/api/v1/children", headers=headers, json={"name": "Asha", "age": 12}).json()

    response = client.post(
        f"/api/v1/children/{child['id']}/analysis/text",
        headers=headers,
        json={"text": "Keep this secret and meet me alone"},
    )

    assert response.status_code == 200
    body = response.json()
    assert body["category"] == "high"
    assert body["risk_score"] == 75
    assert body["activity_id"] > 0
    assert len(body["reasons"]) == 2
