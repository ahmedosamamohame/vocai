"""Ingestion pipeline for new feedback: duplicate check, entity lookup, save, analyze."""

import re
from datetime import datetime, timedelta

from fastapi import BackgroundTasks, HTTPException
from sqlalchemy.orm import Session

from app import models
from app.config import settings
from app.limits import check_daily_quota
from app.services.analysis import run_analysis
from app.services.pipeline import finalize_feedback

_LINK = re.compile(r"https?://|www\.", re.IGNORECASE)
MAX_LINKS = 2


def normalize_text(text: str) -> str:
    return " ".join((text or "").lower().split())


def find_recent_duplicate(db: Session, tenant: models.Tenant, text: str):
    """نفس النص من نفس النشاط في آخر DEDUPE_MINUTES دقيقة = تكرار (غالباً ضغطة زرار مرتين)."""
    since = datetime.utcnow() - timedelta(minutes=settings.DEDUPE_MINUTES)
    wanted = normalize_text(text)
    rows = (
        db.query(models.Feedback)
        .filter(
            models.Feedback.tenant_id == tenant.id,
            models.Feedback.created_at >= since,
        )
        .order_by(models.Feedback.id.desc())
        .limit(50)
        .all()
    )
    for fb in rows:
        if normalize_text(fb.text) == wanted:
            return fb
    return None


def find_entity(db: Session, tenant: models.Tenant, code: str | None):
    code = (code or "").strip()
    if not code:
        return None
    return (
        db.query(models.Entity)
        .filter_by(tenant_id=tenant.id, code=code, is_active=True)
        .first()
    )


def create_feedback(
    db: Session,
    tenant: models.Tenant,
    text: str,
    ftype: str,
    channel: str,
    customer_name: str | None = None,
    customer_phone: str | None = None,
    product_ref: str | None = None,
    entity: models.Entity | None = None,
    rating: int | None = None,
    strict: bool = True,
) -> models.Feedback:
    text = text.strip()
    if not text:
        raise HTTPException(status_code=400, detail="text is empty")
    if strict:
        if len(_LINK.findall(text)) > MAX_LINKS:
            raise HTTPException(status_code=400, detail="too many links")
        check_daily_quota(db, tenant)
    fb = models.Feedback(
        tenant_id=tenant.id,
        text=text,
        type=ftype,
        channel=channel,
        customer_name=(customer_name or "").strip()[:100] or None,
        customer_phone=(customer_phone or "").strip()[:50] or None,
        product_ref=(product_ref or "").strip()[:200] or None,
        entity_id=entity.id if entity else None,
        rating=rating,
    )
    db.add(fb)
    db.commit()
    db.refresh(fb)
    return fb


def ingest_feedback(
    db: Session,
    tenant: models.Tenant,
    background: BackgroundTasks,
    text: str,
    ftype: str,
    channel: str,
    wait: float | None = None,
    customer_name: str | None = None,
    customer_phone: str | None = None,
    product_ref: str | None = None,
    entity: models.Entity | None = None,
    rating: int | None = None,
) -> models.Feedback:
    """يحفظ الرأي، يحلله (بحد أقصى wait ثانية)، ويكمّل التحليل والإشعار في الخلفية."""
    fb = create_feedback(
        db,
        tenant,
        text,
        ftype,
        channel,
        customer_name=customer_name,
        customer_phone=customer_phone,
        product_ref=product_ref,
        entity=entity,
        rating=rating,
    )
    run_analysis(db, fb, tenant, max_wait=wait)
    background.add_task(finalize_feedback, fb.id)
    return fb
