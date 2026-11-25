from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import func
from sqlalchemy.orm import Session

from app import models
from app.database import get_db
from app.deps import get_tenant
from app.schemas import EntityIn, EntityUpdate

router = APIRouter(prefix="/entities", tags=["entities"])

MAX_ENTITIES = 50


def _stats(db: Session, tenant_id: int) -> dict:
    rows = (
        db.query(
            models.Feedback.entity_id,
            func.count(models.Feedback.id),
            func.avg(models.Feedback.rating),
        )
        .filter(
            models.Feedback.tenant_id == tenant_id,
            models.Feedback.entity_id.isnot(None),
        )
        .group_by(models.Feedback.entity_id)
        .all()
    )
    negative = dict(
        db.query(models.Feedback.entity_id, func.count(models.Feedback.id))
        .select_from(models.Feedback)
        .join(models.Analysis, models.Analysis.feedback_id == models.Feedback.id)
        .filter(
            models.Feedback.tenant_id == tenant_id,
            models.Feedback.entity_id.isnot(None),
            models.Analysis.sentiment == "negative",
        )
        .group_by(models.Feedback.entity_id)
        .all()
    )
    return {
        eid: {
            "feedback_count": n,
            "avg_rating": round(avg, 1) if avg is not None else None,
            "negative_count": negative.get(eid, 0),
        }
        for eid, n, avg in rows
    }


def _to_dict(tenant: models.Tenant, e: models.Entity, stats: dict) -> dict:
    s = stats.get(e.id, {})
    return {
        "id": e.id,
        "type": e.type,
        "name": e.name,
        "code": e.code,
        "is_active": e.is_active,
        "form_path": f"/f/{tenant.public_key}?e={e.code}",
        "feedback_count": s.get("feedback_count", 0),
        "avg_rating": s.get("avg_rating"),
        "negative_count": s.get("negative_count", 0),
    }


def _get_owned(db: Session, tenant: models.Tenant, eid: int) -> models.Entity:
    e = db.query(models.Entity).filter_by(id=eid, tenant_id=tenant.id).first()
    if not e:
        raise HTTPException(status_code=404, detail="not found")
    return e


@router.get("")
def list_entities(
    tenant: models.Tenant = Depends(get_tenant), db: Session = Depends(get_db)
):
    rows = db.query(models.Entity).filter_by(tenant_id=tenant.id).order_by(models.Entity.id).all()
    stats = _stats(db, tenant.id)
    return [_to_dict(tenant, e, stats) for e in rows]


@router.post("")
def create_entity(
    item: EntityIn,
    tenant: models.Tenant = Depends(get_tenant),
    db: Session = Depends(get_db),
):
    name = item.name.strip()
    rows = db.query(models.Entity).filter_by(tenant_id=tenant.id).all()
    if len(rows) >= MAX_ENTITIES:
        raise HTTPException(status_code=400, detail="too many entities")
    if any(e.name.strip().casefold() == name.casefold() for e in rows):
        raise HTTPException(status_code=409, detail="name already exists")
    e = models.Entity(tenant_id=tenant.id, type=item.type, name=name)
    db.add(e)
    db.commit()
    db.refresh(e)
    return _to_dict(tenant, e, {})


@router.patch("/{eid}")
def update_entity(
    eid: int,
    item: EntityUpdate,
    tenant: models.Tenant = Depends(get_tenant),
    db: Session = Depends(get_db),
):
    e = _get_owned(db, tenant, eid)
    if item.name is not None:
        e.name = item.name.strip()
    if item.is_active is not None:
        e.is_active = item.is_active
    db.commit()
    db.refresh(e)
    return _to_dict(tenant, e, _stats(db, tenant.id))