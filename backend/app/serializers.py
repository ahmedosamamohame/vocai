import json

from app import models


def iso(dt):
    """تاريخ UTC بصيغة ISO مع Z عشان العميل يعرف إنه UTC ويحوّله لتوقيته."""
    if dt is None:
        return None
    return dt.isoformat() + ("" if dt.tzinfo else "Z")


def split_categories(text: str):
    cleaned = (text or "").replace("،", ",")
    return [c.strip() for c in cleaned.split(",") if c.strip()]


def load_list(text):
    try:
        value = json.loads(text) if text else []
    except (TypeError, ValueError):
        return []
    return value if isinstance(value, list) else []


def tenant_to_dict(t: models.Tenant):
    return {
        "id": t.id,
        "name": t.name,
        "industry": t.industry,
        "categories": t.categories,
        "categories_list": split_categories(t.categories),
        "language": t.language,
        "public_key": t.public_key,
        "api_key": t.api_key,
        "telegram_chat_id": t.telegram_chat_id,
    }


def feedback_to_dict(fb: models.Feedback):
    an = fb.analysis
    return {
        "id": fb.id,
        "text": fb.text,
        "type": fb.type,
        "channel": fb.channel,
        "status": fb.status,
        "assigned_to": fb.assigned_to,
        "customer_name": fb.customer_name,
        "customer_phone": fb.customer_phone,
                "entity_id": fb.entity_id,
                "entity_name": fb.entity.name if fb.entity else None,
                "entity_type": fb.entity.type if fb.entity else None,
                "rating": fb.rating,
                "track_code": fb.track_code,
        "created_at": iso(fb.created_at),
        "analysis": None
        if not an
        else {
            "status": an.status,
            "category": an.category,
            "sentiment": an.sentiment,
            "sentiment_score": an.sentiment_score,
            "priority": an.priority,
            "summary": an.summary,
            "suggested_action": an.suggested_action,
            "suggested_reply": an.suggested_reply,
            "customer_reply": an.customer_reply,
            "aspects": load_list(an.aspects),
            "mentioned_brands": load_list(an.mentioned_brands),
            "error": "analysis_failed" if (an.error and an.status != "done") else None,
        },
    }
