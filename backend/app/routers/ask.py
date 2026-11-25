import logging

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session

from app import models
from app.database import get_db
from app.deps import get_tenant
from app.limits import ai_budget, rate_limit
from app.services import rag

log = logging.getLogger(__name__)
router = APIRouter(tags=["ask"])


class AskIn(BaseModel):
    question: str = Field(min_length=1, max_length=500)


def _busy(tenant: models.Tenant, e: Exception) -> HTTPException:
    log.warning("ai request failed: %s", e)
    msg = (
        "الخدمة مشغولة دلوقتي، جرّب بعد دقيقة"
        if tenant.language == "ar"
        else "The AI service is busy, try again in a minute"
    )
    return HTTPException(status_code=503, detail=msg)


@router.get("/ask/status")
def ask_status(tenant: models.Tenant = Depends(get_tenant), db: Session = Depends(get_db)):
    return rag.counts(db, tenant.id)


@router.post(
    "/ask/index",
    dependencies=[Depends(rate_limit("ask_index", 10, 60, "client")), Depends(ai_budget())],
)
def ask_index(tenant: models.Tenant = Depends(get_tenant), db: Session = Depends(get_db)):
    try:
        done = rag.index_missing(db, tenant)
    except Exception as e:
        raise _busy(tenant, e) from e
    return {"indexed": done, **rag.counts(db, tenant.id)}


@router.post(
    "/ask",
    dependencies=[Depends(rate_limit("ask", 15, 60, "client")), Depends(ai_budget(2))],
)
def ask(
    item: AskIn,
    tenant: models.Tenant = Depends(get_tenant),
    db: Session = Depends(get_db),
):
    try:
        return rag.ask_question(db, tenant, item.question.strip())
    except Exception as e:
        raise _busy(tenant, e) from e


@router.post(
    "/faq",
    dependencies=[Depends(rate_limit("faq", 5, 60, "client")), Depends(ai_budget(2))],
)
def faq(tenant: models.Tenant = Depends(get_tenant), db: Session = Depends(get_db)):
    try:
        return rag.build_faq(db, tenant)
    except Exception as e:
        raise _busy(tenant, e) from e
