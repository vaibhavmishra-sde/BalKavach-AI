from collections.abc import Generator

import pytest
from fastapi.testclient import TestClient
from jose import jwt
from sqlalchemy import create_engine
from sqlalchemy.orm import Session
from sqlalchemy.pool import StaticPool

from app.core.config import settings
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


def test_register_and_login_issue_access_token(client: TestClient) -> None:
    registration = client.post(
        "/api/v1/auth/register",
        json={"email": " GUARDIAN@Example.COM ", "password": "password123"},
    )

    assert registration.status_code == 201
    assert registration.json()["email"] == "guardian@example.com"
    assert "password_hash" not in registration.json()

    login = client.post(
        "/api/v1/auth/login",
        json={"email": "guardian@example.com", "password": "password123"},
    )

    assert login.status_code == 200
    body = login.json()
    assert body["token_type"] == "bearer"
    claims = jwt.decode(body["access_token"], settings.jwt_secret, algorithms=[settings.jwt_algorithm])
    assert claims["type"] == "access"


def test_duplicate_registration_and_invalid_login_are_rejected(client: TestClient) -> None:
    payload = {"email": "guardian@example.com", "password": "password123"}
    assert client.post("/api/v1/auth/register", json=payload).status_code == 201
    assert client.post("/api/v1/auth/register", json=payload).status_code == 409

    invalid_login = client.post(
        "/api/v1/auth/login",
        json={"email": payload["email"], "password": "wrong-password"},
    )
    assert invalid_login.status_code == 401
