"""Telegram notifications for new feedback, alerts and digests."""

import json
import logging
import urllib.request

from app import models
from app.config import settings
from app.database import SessionLocal
from app.services.alerts import check_spikes

log = logging.getLogger(__name__)

LABELS = {
    "ar": {
        "new": "رسالة جديدة",
        "customer": "العميل",
        "product": "المنتج",
        "entity": "الكيان",
        "priority": "الأولوية",
        "sentiment": "الانطباع",
        "category": "التصنيف",
        "summary": "الملخص",
        "action": "الإجراء المقترح",
        "text": "نص العميل",
        "pending": "التحليل لسه مش جاهز، راجع التطبيق.",
        "types": {"complaint": "شكوى", "praise": "إشادة", "suggestion": "اقتراح"},
        "vals": {
            "urgent": "عاجل",
            "high": "عالية",
            "medium": "متوسطة",
            "low": "منخفضة",
            "positive": "إيجابي",
            "neutral": "محايد",
            "negative": "سلبي",
        },
    },
    "en": {
        "new": "New message",
        "customer": "Customer",
        "product": "Product",
        "entity": "Entity",
        "priority": "Priority",
        "sentiment": "Sentiment",
        "category": "Category",
        "summary": "Summary",
        "action": "Suggested action",
        "text": "Customer text",
        "pending": "Analysis is not ready yet, check the app.",
        "types": {"complaint": "Complaint", "praise": "Praise", "suggestion": "Suggestion"},
        "vals": {},
    },
}


def _build(fb: models.Feedback, tenant: models.Tenant) -> str:
    lang = "ar" if tenant.language == "ar" else "en"
    L = LABELS[lang]
    an = fb.analysis
    done = bool(an and an.status == "done")
    urgent = done and an.priority in ("urgent", "high")
    lines = [
        f"{'🚨' if urgent else '🔔'} {tenant.name}",
        f"{L['new']} - {L['types'].get(fb.type, fb.type)}",
    ]
    contact = " | ".join(x for x in (fb.customer_name, fb.customer_phone) if x)
    if contact:
        lines.append(f"{L['customer']}: {contact}")
    if fb.product_ref:
        lines.append(f"{L['product']}: {fb.product_ref}")
    if fb.entity:
        lines.append(f"{L['entity']}: {fb.entity.name}")
    if fb.rating:
        lines.append("⭐" * fb.rating)
    if done:
        v = L["vals"]
        lines.append(
            f"{L['priority']}: {v.get(an.priority, an.priority)}"
            f" | {L['sentiment']}: {v.get(an.sentiment, an.sentiment)}"
        )
        if an.category:
            lines.append(f"{L['category']}: {an.category}")
        if an.summary:
            lines.append(f"{L['summary']}: {an.summary}")
        if an.suggested_action:
            lines.append(f"{L['action']}: {an.suggested_action}")
    else:
        lines.append(L["pending"])
    lines.append(f"{L['text']}: {fb.text[:600]}")
    return "\n".join(lines)


def _send(chat_id: str, text: str) -> bool:
    token = settings.TELEGRAM_BOT_TOKEN
    if not token or not chat_id:
        return False
    req = urllib.request.Request(
        f"https://api.telegram.org/bot{token}/sendMessage",
        data=json.dumps({"chat_id": chat_id, "text": text[:4000]}).encode(),
        headers={"Content-Type": "application/json"},
    )
    try:
        urllib.request.urlopen(req, timeout=10)
        return True
    except Exception as e:
        log.warning("telegram send failed: %s", e)
        return False


def _chat_for(tenant: models.Tenant) -> str:
    """كل نشاط بيستلم على شات Telegram بتاعه هو بس. الـfallback للمطوّر اختياري."""
    chat = (tenant.telegram_chat_id or "").strip()
    if chat:
        return chat
    if settings.TELEGRAM_FALLBACK_TO_OWNER:
        return (settings.TELEGRAM_CHAT_ID or "").strip()
    return ""


def notify_reception(feedback_id: int) -> None:
    db = SessionLocal()
    try:
        fb = db.get(models.Feedback, feedback_id)
        if not fb:
            return
        tenant = fb.tenant
        chat_id = _chat_for(tenant)
        if chat_id:
            _send(chat_id, _build(fb, tenant))
            try:
                for message in check_spikes(db, tenant, fb):
                    _send(chat_id, message)
            except Exception:
                log.exception("spike check failed")
    finally:
        db.close()