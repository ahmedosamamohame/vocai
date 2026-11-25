"""Builds the weekly digest of feedback stats for a tenant."""

from collections import Counter
from datetime import datetime, timedelta

from sqlalchemy import func
from sqlalchemy.orm import Session

from app import models

LABELS = {
    "ar": {
        "title": "📊 التقرير الأسبوعي - {name}",
        "empty": "مفيش آراء جديدة الأسبوع ده.",
        "total": "الآراء: {n} ({diff} عن الأسبوع اللي فات)",
        "mood": "إيجابي: {pos} | سلبي: {neg}",
        "rating": "متوسط التقييم: {avg} من 5",
        "issues": "أكتر مشاكل الأسبوع:",
        "entity": "أكتر كيان فيه شكاوى: {name} ({n})",
        "open": "تذاكر مفتوحة: {n} (عاجلة: {u})",
    },
    "en": {
        "title": "📊 Weekly report - {name}",
        "empty": "No new feedback this week.",
        "total": "Feedback: {n} ({diff} vs last week)",
        "mood": "Positive: {pos} | Negative: {neg}",
        "rating": "Average rating: {avg} / 5",
        "issues": "Top issues this week:",
        "entity": "Most complaints: {name} ({n})",
        "open": "Open tickets: {n} (urgent: {u})",
    },
}

OPEN_STATUSES = ["new", "in_progress"]


def build_digest(db: Session, tenant: models.Tenant):
    """بيرجّع (نص التقرير، عدد آراء الأسبوع)."""
    L = LABELS["ar" if tenant.language == "ar" else "en"]
    now = datetime.utcnow()
    week = now - timedelta(days=7)
    rows = (
        db.query(models.Feedback, models.Analysis)
        .outerjoin(models.Analysis, models.Analysis.feedback_id == models.Feedback.id)
        .filter(models.Feedback.tenant_id == tenant.id, models.Feedback.created_at >= week)
        .all()
    )
    prev = (
        db.query(func.count(models.Feedback.id))
        .filter(
            models.Feedback.tenant_id == tenant.id,
            models.Feedback.created_at >= now - timedelta(days=14),
            models.Feedback.created_at < week,
        )
        .scalar()
        or 0
    )
    lines = [L["title"].format(name=tenant.name)]
    total = len(rows)
    if total == 0:
        lines.append(L["empty"])
        return "\n".join(lines), 0

    done = [(fb, an) for fb, an in rows if an is not None and an.status == "done"]
    positive = sum(1 for _, an in done if an.sentiment == "positive")
    negatives = [(fb, an) for fb, an in done if an.sentiment == "negative"]
    lines.append(L["total"].format(n=total, diff=f"{total - prev:+d}"))
    lines.append(L["mood"].format(pos=positive, neg=len(negatives)))

    ratings = [fb.rating for fb, _ in rows if fb.rating]
    if ratings:
        lines.append(L["rating"].format(avg=f"{sum(ratings) / len(ratings):.1f}"))

    issues = Counter(an.category for _, an in negatives if an.category).most_common(3)
    if issues:
        lines.append(L["issues"])
        lines.extend(f"- {name} ({n})" for name, n in issues)

    worst = Counter(fb.entity_id for fb, _ in negatives if fb.entity_id).most_common(1)
    if worst:
        entity = db.get(models.Entity, worst[0][0])
        if entity:
            lines.append(L["entity"].format(name=entity.name, n=worst[0][1]))

    open_count = (
        db.query(func.count(models.Feedback.id))
        .filter(
            models.Feedback.tenant_id == tenant.id,
            models.Feedback.status.in_(OPEN_STATUSES),
        )
        .scalar()
        or 0
    )
    urgent = (
        db.query(func.count(models.Feedback.id))
        .select_from(models.Feedback)
        .join(models.Analysis, models.Analysis.feedback_id == models.Feedback.id)
        .filter(
            models.Feedback.tenant_id == tenant.id,
            models.Feedback.status.in_(OPEN_STATUSES),
            models.Analysis.priority == "urgent",
        )
        .scalar()
        or 0
    )
    lines.append(L["open"].format(n=open_count, u=urgent))
    return "\n".join(lines), total