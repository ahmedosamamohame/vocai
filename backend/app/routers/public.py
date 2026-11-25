from typing import Optional

from fastapi import APIRouter, BackgroundTasks, Depends
from sqlalchemy.orm import Session

from app import models
from app.config import settings
from app.database import get_db
from app.deps import get_public_tenant
from app.limits import rate_limit
from app.schemas import PublicFeedbackIn
from app.serializers import split_categories
from app.services.feedback import find_entity, find_recent_duplicate, ingest_feedback

router = APIRouter(prefix="/public", tags=["public"])


def _fallback_reply(lang: str) -> str:
    if lang == "ar":
        return "شكراً لتواصلك معنا. وصلتنا رسالتك، وسيراجعها فريقنا ويتواصل معك قريباً."
    return "Thank you for contacting us. We received your message and our team will review it and get back to you soon."


def _response(fb: Optional[models.Feedback], tenant: models.Tenant) -> dict:
    an = fb.analysis if fb else None
    reply = an.customer_reply if an and an.status == "done" else None
    return {
        "status": "received",
        "reply": reply or _fallback_reply(tenant.language),
        "track_code": fb.track_code if fb else None,
    }


@router.get("/tenant-info")
def tenant_info(
    e: Optional[str] = None,
    tenant: models.Tenant = Depends(get_public_tenant),
    db: Session = Depends(get_db),
):
    entity = find_entity(db, tenant, e)
    return {
        "name": tenant.name,
        "industry": tenant.industry,
        "language": tenant.language,
        "categories": split_categories(tenant.categories),
        "entity": None if not entity else {"name": entity.name, "type": entity.type},
    }


@router.post(
    "/feedback",
    dependencies=[
        Depends(rate_limit("public_feedback_min", settings.PUBLIC_RATE_PER_MIN, 60, "client")),
        Depends(rate_limit("public_feedback_hour", settings.PUBLIC_RATE_PER_HOUR, 3600, "client")),
    ],
)
def submit_feedback(
    item: PublicFeedbackIn,
    background: BackgroundTasks,
    tenant: models.Tenant = Depends(get_public_tenant),
    db: Session = Depends(get_db),
):
    if item.website:  # honeypot: البوتات بتملا الحقل المخفي
        return _response(None, tenant)
    duplicate = find_recent_duplicate(db, tenant, item.text)
    if duplicate:
        return _response(duplicate, tenant)
    fb = ingest_feedback(
        db,
        tenant,
        background,
        text=item.text,
        ftype=item.type,
        channel="public_form",
        wait=settings.PUBLIC_ANALYSIS_WAIT_SECONDS,
        customer_name=item.customer_name,
        customer_phone=item.customer_phone,
        product_ref=item.product_ref,
        entity=find_entity(db, tenant, item.entity),
        rating=item.rating,
    )
    return _response(fb, tenant)
