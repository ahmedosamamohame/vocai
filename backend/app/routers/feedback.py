from typing import Optional

from fastapi import APIRouter, BackgroundTasks, Depends, HTTPException, Query
from sqlalchemy.orm import Session

from app import models
from app.config import settings
from app.database import get_db
from app.deps import get_tenant
from app.limits import ai_budget, rate_limit
from app.schemas import FeedbackIn, FeedbackUpdate
from app.serializers import feedback_to_dict
from app.services.account import delete_feedback
from app.services.analysis import retry_pending, run_analysis
from app.services.feedback import find_entity, find_recent_duplicate, ingest_feedback
from app.services.stats import build_stats

router = APIRouter(tags=["feedback"])


def _get_owned(db: Session, tenant: models.Tenant, fid: int) -> models.Feedback:
    fb = db.query(models.Feedback).filter_by(id=fid, tenant_id=tenant.id).first()
    if not fb:
        raise HTTPException(status_code=404, detail="not found")
    return fb


@router.post(
    "/feedback",
    dependencies=[Depends(rate_limit("feedback_create", 120, 60, "client"))],
)
def add_feedback(
    item: FeedbackIn,
    background: BackgroundTasks,
    tenant: models.Tenant = Depends(get_tenant),
    db: Session = Depends(get_db),
):
    duplicate = find_recent_duplicate(db, tenant, item.text)
    if duplicate:
        return feedback_to_dict(duplicate)
    fb = ingest_feedback(
        db,
        tenant,
        background,
        text=item.text,
        ftype=item.type,
        channel=item.channel,
        wait=settings.API_ANALYSIS_WAIT_SECONDS,
        product_ref=item.product_ref,
        entity=find_entity(db, tenant, item.entity),
        rating=item.rating,
    )
    return feedback_to_dict(fb)


@router.get("/feedback")
def list_feedback(
    status: Optional[str] = None,
    priority: Optional[str] = None,
    category: Optional[str] = None,
    sentiment: Optional[str] = None,
    entity_id: Optional[int] = None,
    limit: int = Query(50, ge=1, le=200),
    offset: int = Query(0, ge=0),
    tenant: models.Tenant = Depends(get_tenant),
    db: Session = Depends(get_db),
):
    q = (
        db.query(models.Feedback)
        .outerjoin(models.Analysis, models.Analysis.feedback_id == models.Feedback.id)
        .filter(models.Feedback.tenant_id == tenant.id)
    )
    if status:
        q = q.filter(models.Feedback.status == status)
    if priority:
        q = q.filter(models.Analysis.priority == priority)
    if category:
        q = q.filter(models.Analysis.category == category)
    if sentiment:
        q = q.filter(models.Analysis.sentiment == sentiment)
    if entity_id:
        q = q.filter(models.Feedback.entity_id == entity_id)
    rows = q.order_by(models.Feedback.id.desc()).offset(offset).limit(limit).all()
    return [feedback_to_dict(r) for r in rows]


@router.get("/stats")
def stats(tenant: models.Tenant = Depends(get_tenant), db: Session = Depends(get_db)):
    return build_stats(db, tenant.id)


@router.post(
    "/feedback/reanalyze-pending",
    dependencies=[
        Depends(rate_limit("reanalyze_pending", 3, 60, "client")),
        Depends(ai_budget(5)),
    ],
)
def reanalyze_pending(
    background: BackgroundTasks,
    tenant: models.Tenant = Depends(get_tenant),
    db: Session = Depends(get_db),
):
    """بيعيد تحليل الآراء المعلّقة في الخلفية (لحد 20 رأي في المرة)."""
    pending = (
        db.query(models.Feedback)
        .outerjoin(models.Analysis, models.Analysis.feedback_id == models.Feedback.id)
        .filter(
            models.Feedback.tenant_id == tenant.id,
            (models.Analysis.id.is_(None)) | (models.Analysis.status != "done"),
        )
        .count()
    )
    if pending:
        background.add_task(retry_pending, tenant.id, 20, None)
    return {"pending": pending, "queued": min(pending, 20)}


@router.post(
    "/feedback/{fid}/reanalyze",
    dependencies=[
        Depends(rate_limit("reanalyze", 20, 60, "client")),
        Depends(ai_budget()),
    ],
)
def reanalyze(
    fid: int,
    tenant: models.Tenant = Depends(get_tenant),
    db: Session = Depends(get_db),
):
    fb = _get_owned(db, tenant, fid)
    if not run_analysis(db, fb, tenant, max_wait=settings.API_ANALYSIS_WAIT_SECONDS):
        raise HTTPException(status_code=503, detail="analysis failed, try again")
    return feedback_to_dict(fb)


@router.patch("/feedback/{fid}")
def update_feedback(
    fid: int,
    item: FeedbackUpdate,
    tenant: models.Tenant = Depends(get_tenant),
    db: Session = Depends(get_db),
):
    fb = _get_owned(db, tenant, fid)
    if item.status is not None and item.status != fb.status:
        db.add(
            models.TicketEvent(
                feedback_id=fb.id,
                kind="status",
                old_value=fb.status,
                new_value=item.status,
                author="owner",
            )
        )
        fb.status = item.status
    if item.assigned_to is not None and item.assigned_to != (fb.assigned_to or ""):
        db.add(
            models.TicketEvent(
                feedback_id=fb.id,
                kind="assign",
                old_value=fb.assigned_to,
                new_value=item.assigned_to,
                author="owner",
            )
        )
        fb.assigned_to = item.assigned_to
    db.commit()
    db.refresh(fb)
    return feedback_to_dict(fb)


@router.delete("/feedback/{fid}")
def remove_feedback(
    fid: int,
    tenant: models.Tenant = Depends(get_tenant),
    db: Session = Depends(get_db),
):
    fb = _get_owned(db, tenant, fid)
    delete_feedback(db, fb)
    return {"deleted": fid}
