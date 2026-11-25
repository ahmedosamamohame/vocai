import logging
import re

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app import models
from app.database import get_db
from app.deps import get_tenant
from app.limits import ai_budget, rate_limit
from app.schemas import SuggestIn, TenantUpdate
from app.security import new_api_key, new_public_key
from app.serializers import tenant_to_dict
from app.services.categories import suggest_categories

log = logging.getLogger(__name__)
router = APIRouter(prefix="/tenant", tags=["tenant"])

# رقم شات (موجب للأفراد، سالب للجروبات) أو @اسم_قناة
CHAT_ID = re.compile(r"^(-?\d{5,20}|@[A-Za-z0-9_]{4,64})$")


@router.get("")
def get_my_tenant(tenant: models.Tenant = Depends(get_tenant)):
    return tenant_to_dict(tenant)


@router.patch("")
def update_my_tenant(
    item: TenantUpdate,
    tenant: models.Tenant = Depends(get_tenant),
    db: Session = Depends(get_db),
):
    data = item.model_dump(exclude_unset=True)
    for field in ("name", "industry", "categories"):
        value = data.get(field)
        if value is not None:
            value = value.strip()
            if field == "name" and not value:
                raise HTTPException(status_code=400, detail="name is empty")
            setattr(tenant, field, value)
    if data.get("language") is not None:
        tenant.language = data["language"]
    # telegram_chat_id: القيمة الفاضية أو null بتفصل الربط
    if "telegram_chat_id" in data:
        chat = (data["telegram_chat_id"] or "").strip()
        if chat and not CHAT_ID.match(chat):
            raise HTTPException(status_code=400, detail="invalid telegram chat id")
        tenant.telegram_chat_id = chat or None
    db.commit()
    db.refresh(tenant)
    return tenant_to_dict(tenant)


@router.post(
    "/suggest-categories",
    dependencies=[
        Depends(rate_limit("suggest", 10, 60, "client")),
        Depends(ai_budget()),
    ],
)
def suggest(item: SuggestIn, tenant: models.Tenant = Depends(get_tenant)):
    industry = (item.industry or tenant.industry or "").strip()
    if not industry:
        raise HTTPException(status_code=400, detail="industry is empty")
    try:
        cats = suggest_categories(
            tenant.name, industry, item.language or tenant.language
        )
    except Exception as e:
        log.warning("suggest categories failed: %s", e)
        raise HTTPException(status_code=503, detail="could not suggest categories")
    return {"categories": cats}


@router.post("/rotate-public-key")
def rotate_public_key(
    tenant: models.Tenant = Depends(get_tenant), db: Session = Depends(get_db)
):
    tenant.public_key = new_public_key()
    db.commit()
    db.refresh(tenant)
    return tenant_to_dict(tenant)


@router.post(
    "/rotate-api-key", dependencies=[Depends(rate_limit("rotate_api", 5, 600, "client"))]
)
def rotate_api_key(
    tenant: models.Tenant = Depends(get_tenant), db: Session = Depends(get_db)
):
    """بيطلّع api_key جديد والقديم يبطل فورًا (استخدمه لو المفتاح اتسرّب)."""
    tenant.api_key = new_api_key()
    db.commit()
    db.refresh(tenant)
    return tenant_to_dict(tenant)
