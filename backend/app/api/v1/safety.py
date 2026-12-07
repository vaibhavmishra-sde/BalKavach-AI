"""Child, activity, and alert endpoints."""

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session

from app.api.v1.schemas import (
    ActivityCreate,
    ActivityResponse,
    AlertResponse,
    ChildCreate,
    ChildResponse,
)
from app.core.database import get_db
from app.models.identity import Child, User
from app.services.auth import get_current_user
from app.services.safety import add_activity, get_child_for_guardian, list_alerts

router = APIRouter(tags=["safety"])


@router.post("/children", response_model=ChildResponse, status_code=status.HTTP_201_CREATED)
def create_child(
    payload: ChildCreate,
    db: Session = Depends(get_db),
    guardian: User = Depends(get_current_user),
) -> Child:
    child = Child(guardian_id=guardian.id, name=payload.name.strip(), age=payload.age)
    db.add(child)
    db.commit()
    db.refresh(child)
    return child


@router.post("/children/{child_id}/activities", response_model=ActivityResponse, status_code=status.HTTP_201_CREATED)
def create_activity(
    child_id: int,
    payload: ActivityCreate,
    db: Session = Depends(get_db),
    guardian: User = Depends(get_current_user),
) -> object:
    child = get_child_for_guardian(db, child_id, guardian)
    if child is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Child not found")
    return add_activity(db, child, payload.kind, payload.content, payload.risk_score)


@router.get("/alerts", response_model=list[AlertResponse])
def get_alerts(
    status_filter: str | None = Query(default=None, alias="status"),
    db: Session = Depends(get_db),
    guardian: User = Depends(get_current_user),
) -> list[object]:
    return list_alerts(db, guardian, status_filter)
