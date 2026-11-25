import secrets

from fastapi import APIRouter, Depends, Header, HTTPException
from sqlalchemy.orm import Session

from app import models
from app.config import settings
from app.database import get_db
from app.deps import get_tenant
from app.limits import rate_limit
from app.services.digest import build_digest
from app.services.notify import _chat_for, _send

router = APIRouter(tags=["digest"])


def _chat_id(tenant: models.Tenant) -> str:
    return _chat_for(tenant)


@router.post("/digest/send", dependencies=[Depends(rate_limit("digest", 5, 60))])
def send_my_digest(
    tenant: models.Tenant = Depends(get_tenant), db: Session = Depends(get_db)
):
    text, _ = build_digest(db, tenant)
    chat_id = _chat_id(tenant)
    if not chat_id or not settings.TELEGRAM_BOT_TOKEN:
        return {"sent": False, "reason": "telegram_not_configured", "text": text}
    return {"sent": _send(chat_id, text), "text": text}


@router.post("/cron/weekly-digest")
def weekly_digest(x_cron_key: str = Header(...), db: Session = Depends(get_db)):
    if not settings.CRON_KEY or not secrets.compare_digest(x_cron_key, settings.CRON_KEY):
        raise HTTPException(status_code=401, detail="invalid cron key")
    sent = skipped = 0
    for tenant in db.query(models.Tenant).filter_by(is_active=True).all():
        chat_id = _chat_id(tenant)
        if not chat_id:
            skipped += 1
            continue
        text, total = build_digest(db, tenant)
        if total == 0:
            skipped += 1
            continue
        if _send(chat_id, text):
            sent += 1
        else:
            skipped += 1
    return {"sent": sent, "skipped": skipped}