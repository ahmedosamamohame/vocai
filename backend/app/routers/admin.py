from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import func
from sqlalchemy.orm import Session

from app import models
from app.database import get_db
from app.deps import require_admin

router = APIRouter(
    prefix="/admin", tags=["admin"], dependencies=[Depends(require_admin)]
)


@router.get("/tenants")
def list_tenants(db: Session = Depends(get_db)):
    counts = dict(
        db.query(models.Feedback.tenant_id, func.count(models.Feedback.id))
        .group_by(models.Feedback.tenant_id)
        .all()
    )
    rows = db.query(models.Tenant).order_by(models.Tenant.id).all()
    return [
        {
            "id": t.id,
            "name": t.name,
            "industry": t.industry,
            "is_active": t.is_active,
            "feedback_count": counts.get(t.id, 0),
            "created_at": t.created_at,
        }
        for t in rows
    ]


@router.patch("/tenants/{tenant_id}/active")
def set_active(tenant_id: int, active: bool, db: Session = Depends(get_db)):
    tenant = db.get(models.Tenant, tenant_id)
    if not tenant:
        raise HTTPException(status_code=404, detail="not found")
    tenant.is_active = active
    db.commit()
    return {"id": tenant.id, "is_active": tenant.is_active}
