from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.api.v1.schemas import UserCreate
from app.core.security import hash_password
from app.models.identity import User


class UserEmailAlreadyExistsError(Exception):
    """Raised when a user email is already registered."""


def create_user(session: Session, payload: UserCreate) -> User:
    email = str(payload.email).strip().lower()

    existing = session.scalar(select(User).where(User.email == email))
    if existing is not None:
        raise UserEmailAlreadyExistsError(email)

    user = User(
        email=email,
        password_hash=hash_password(payload.password),
    )
    session.add(user)

    try:
        session.commit()
    except IntegrityError as exc:
        session.rollback()
        raise UserEmailAlreadyExistsError(email) from exc

    session.refresh(user)
    return user