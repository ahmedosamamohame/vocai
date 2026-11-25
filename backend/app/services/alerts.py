"""Spike detection: flags unusual jumps in negative feedback per tenant."""

import math
from datetime import datetime, timedelta

from sqlalchemy import func
from sqlalchemy.orm import Session

from app import models
from app.config import settings


def _negative_count(db: Session, tenant_id, start, end, category=None, entity_id=None):
    q = (
        db.query(func.count(models.Feedback.id))
        .select_from(models.Feedback)
        .join(models.Analysis, models.Analysis.feedback_id == models.Feedback.id)
        .filter(
            models.Feedback.tenant_id == tenant_id,
            models.Feedback.created_at >= start,
            models.Feedback.created_at < end,
            models.Analysis.status == "done",
            models.Analysis.sentiment == "negative",
        )
    )
    if category:
        q = q.filter(models.Analysis.category == category)
    if entity_id:
        q = q.filter(models.Feedback.entity_id == entity_id)
    return q.scalar() or 0


def _crossed(db: Session, tenant_id, category=None, entity_id=None):
    """بيرجّع (العدد، المعتاد) في اللحظة اللي العدد فيها بيعدّي الحد، مرة واحدة بس."""
    now = datetime.utcnow()
    day = timedelta(days=1)
    recent = _negative_count(
        db, tenant_id, now - day, now + timedelta(minutes=1), category, entity_id
    )
    older = _negative_count(db, tenant_id, now - 8 * day, now - day, category, entity_id)
    base = older / 7
    threshold = max(settings.SPIKE_MIN_COUNT, math.ceil(settings.SPIKE_FACTOR * base))
    if recent == threshold:
        return recent, base
    return None


def _message(tenant, what, recent, base) -> str:
    if tenant.language == "ar":
        return (
            f"⚠️ {tenant.name}\n"
            f"ارتفاع في الشكاوى السلبية عن «{what}»: {recent} في آخر 24 ساعة، "
            f"والمعتاد حوالي {base:.1f} في اليوم."
        )
    return (
        f"⚠️ {tenant.name}\n"
        f"Negative feedback is rising for '{what}': {recent} in the last 24 hours, "
        f"usually about {base:.1f} per day."
    )


def check_spikes(db: Session, tenant: models.Tenant, fb: models.Feedback) -> list:
    an = fb.analysis
    if not an or an.status != "done" or an.sentiment != "negative":
        return []
    out = []
    if an.category:
        hit = _crossed(db, tenant.id, category=an.category)
        if hit:
            out.append(_message(tenant, an.category, *hit))
    if fb.entity_id and fb.entity:
        hit = _crossed(db, tenant.id, entity_id=fb.entity_id)
        if hit:
            out.append(_message(tenant, fb.entity.name, *hit))
    return out
