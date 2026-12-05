import pytest
from app.api.v1.schemas import UserCreate
from app.core.security import verify_password
from app.services.user import UserEmailAlreadyExistsError, create_user

def test_user_email_is_normalized(db_session):
    user = create_user(
        db_session,
        UserCreate(email="  PERSON@Example.COM ", password="password123"),
    )

    assert user.email == "person@example.com"
    assert user.password_hash != "password123"
    assert verify_password("password123", user.password_hash)
def test_duplicate_email_is_rejected(db_session):
    payload = UserCreate(email="person@example.com", password="password123")

    create_user(db_session, payload)

    with pytest.raises(UserEmailAlreadyExistsError):
        create_user(db_session, payload)
