"""Aggregated statistics for the dashboard."""

from sqlalchemy import func
from sqlalchemy.orm import Session

from app import models
from app.serializers import load_list


def _count_by(db: Session, tenant_id: int, column):
    rows = (
        db.query(column, func.count(models.Feedback.id))
        .select_from(models.Feedback)
        .outerjoin(models.Analysis, models.Analysis.feedback_id == models.Feedback.id)
        .filter(models.Feedback.tenant_id == tenant_id)
        .group_by(column)
        .all()
    )
    return {(key or "unanalyzed"): n for key, n in rows}


def _aspects_and_brands(db: Session, tenant_id: int):
    rows = (
        db.query(models.Analysis.aspects, models.Analysis.mentioned_brands)
        .join(models.Feedback, models.Feedback.id == models.Analysis.feedback_id)
        .filter(
            models.Feedback.tenant_id == tenant_id,
            models.Analysis.status == "done",
        )
        .all()
    )
    aspects, brands = {}, {}
    for raw_aspects, raw_brands in rows:
        for a in load_list(raw_aspects):
            if not isinstance(a, dict):
                continue
            name = str(a.get("name", "")).strip()
            if not name:
                continue
            entry = aspects.setdefault(
                name,
                {"name": name, "positive": 0, "neutral": 0, "negative": 0, "total": 0},
            )
            sentiment = a.get("sentiment")
            if sentiment not in ("positive", "neutral", "negative"):
                sentiment = "neutral"
            entry[sentiment] += 1
            entry["total"] += 1
        for b in load_list(raw_brands):
            name = str(b).strip()
            if name:
                brands[name] = brands.get(name, 0) + 1
    top_aspects = sorted(aspects.values(), key=lambda x: -x["total"])[:10]
    top_brands = dict(sorted(brands.items(), key=lambda x: -x[1])[:8])
    return top_aspects, top_brands


def build_stats(db: Session, tenant_id: int):
    total = db.query(models.Feedback).filter_by(tenant_id=tenant_id).count()
    avg = (
        db.query(func.avg(models.Analysis.sentiment_score))
        .join(models.Feedback, models.Feedback.id == models.Analysis.feedback_id)
        .filter(
            models.Feedback.tenant_id == tenant_id,
            models.Analysis.status == "done",
        )
        .scalar()
    )
    top_aspects, top_brands = _aspects_and_brands(db, tenant_id)
    return {
        "total": total,
        "avg_sentiment_score": round(avg, 1) if avg is not None else None,
        "by_status": _count_by(db, tenant_id, models.Feedback.status),
        "by_sentiment": _count_by(db, tenant_id, models.Analysis.sentiment),
        "by_priority": _count_by(db, tenant_id, models.Analysis.priority),
        "by_category": _count_by(db, tenant_id, models.Analysis.category),
        "top_aspects": top_aspects,
        "top_brands": top_brands,
    }
