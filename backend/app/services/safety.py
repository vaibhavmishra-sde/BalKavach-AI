"""Services enforcing guardian ownership over safety records."""

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models.identity import Activity, Alert, Child, User


def get_child_for_guardian(session: Session, child_id: int, guardian: User) -> Child | None:
    return session.scalar(select(Child).where(Child.id == child_id, Child.guardian_id == guardian.id))


def list_alerts(session: Session, guardian: User, status_filter: str | None = None) -> list[Alert]:
    query = (
        select(Alert)
        .join(Child, Alert.child_id == Child.id)
        .where(Child.guardian_id == guardian.id)
        .order_by(Alert.created_at.desc())
    )
    if status_filter:
        query = query.where(Alert.status == status_filter)
    return list(session.scalars(query))


def add_activity(session: Session, child: Child, kind: str, content: str, risk_score: int) -> Activity:
    activity = Activity(child_id=child.id, kind=kind, content=content, risk_score=risk_score)
    session.add(activity)
    if risk_score >= 70:
        session.add(
            Alert(
                child_id=child.id,
                severity="high",
                title="High-risk activity detected",
                description=f"{kind} activity scored {risk_score}/100.",
            )
        )
    session.commit()
    session.refresh(activity)
    return activity
