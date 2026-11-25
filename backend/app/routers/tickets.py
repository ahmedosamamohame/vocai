from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app import models
from app.database import get_db
from app.deps import get_tenant
from app.schemas import NoteIn
from app.serializers import feedback_to_dict

router = APIRouter(tags=["tickets"])


def _get_owned(db: Session, tenant: models.Tenant, fid: int) -> models.Feedback:
    fb = db.query(models.Feedback).filter_by(id=fid, tenant_id=tenant.id).first()
    if not fb:
        raise HTTPException(status_code=404, detail="not found")
    return fb


def _event(ev: models.TicketEvent) -> dict:
    return {
        "id": ev.id,
        "kind": ev.kind,
        "old_value": ev.old_value,
        "new_value": ev.new_value,
        "text": ev.text,
        "is_public": ev.is_public,
        "author": ev.author,
        "created_at": ev.created_at,
    }


@router.get("/feedback/{fid}")
def feedback_detail(
    fid: int,
    tenant: models.Tenant = Depends(get_tenant),
    db: Session = Depends(get_db),
):
    fb = _get_owned(db, tenant, fid)
    data = feedback_to_dict(fb)
    data["events"] = [_event(ev) for ev in fb.events]
    return data


@router.post("/feedback/{fid}/events")
def add_note(
    fid: int,
    item: NoteIn,
    tenant: models.Tenant = Depends(get_tenant),
    db: Session = Depends(get_db),
):
    fb = _get_owned(db, tenant, fid)
    ev = models.TicketEvent(
        feedback_id=fb.id,
        kind="note",
        text=item.text.strip(),
        is_public=item.is_public,
        author="owner",
    )
    db.add(ev)
    db.commit()
    db.refresh(ev)
    return _event(ev)