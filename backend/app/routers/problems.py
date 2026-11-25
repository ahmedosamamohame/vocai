import logging

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app import models
from app.database import get_db
from app.deps import get_tenant
from app.limits import ai_budget, rate_limit
from app.serializers import feedback_to_dict
from app.services.problems import list_problems, rebuild_problems

log = logging.getLogger(__name__)
router = APIRouter(prefix="/problems", tags=["problems"])


@router.get("")
def get_problems(
    tenant: models.Tenant = Depends(get_tenant), db: Session = Depends(get_db)
):
    return list_problems(db, tenant.id)


@router.post(
    "/rebuild",
    dependencies=[
        Depends(rate_limit("problems", 5, 60, "client")),
        Depends(ai_budget(2)),
    ],
)
def rebuild(tenant: models.Tenant = Depends(get_tenant), db: Session = Depends(get_db)):
    try:
        rebuild_problems(db, tenant)
    except HTTPException:
        raise
    except Exception as e:
        db.rollback()
        log.warning("rebuild problems failed: %s", e)
        raise HTTPException(status_code=503, detail="could not group problems")
    return list_problems(db, tenant.id)


@router.get("/{problem_id}/feedback")
def problem_feedback(
    problem_id: int,
    tenant: models.Tenant = Depends(get_tenant),
    db: Session = Depends(get_db),
):
    """كل آراء المشكلة (مش بس آخر 200 اتحمّلوا في التطبيق)."""
    problem = (
        db.query(models.Problem).filter_by(id=problem_id, tenant_id=tenant.id).first()
    )
    if not problem:
        raise HTTPException(status_code=404, detail="not found")
    ids = [
        r[0]
        for r in db.query(models.ProblemLink.feedback_id).filter_by(
            problem_id=problem.id
        )
    ]
    if not ids:
        return []
    rows = (
        db.query(models.Feedback)
        .filter(models.Feedback.tenant_id == tenant.id, models.Feedback.id.in_(ids))
        .order_by(models.Feedback.id.desc())
        .all()
    )
    return [feedback_to_dict(r) for r in rows]
