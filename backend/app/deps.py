import secrets
from typing import Optional

from fastapi import Depends, Header, HTTPException
from sqlalchemy.orm import Session

from app import models
from app.config import settings
from app.database import get_db
from app.security import decode_token


def _active(tenant: Optional[models.Tenant]) -> models.Tenant:
    if not tenant:
        raise HTTPException(status_code=401, detail="invalid credentials")
    if not tenant.is_active:
        raise HTTPException(status_code=403, detail="account is disabled")
    return tenant


def get_tenant(
    authorization: Optional[str] = Header(default=None),
    x_api_key: Optional[str] = Header(default=None),
    db: Session = Depends(get_db),
):
    tenant = None
    if authorization and authorization.lower().startswith("bearer "):
        user_id = decode_token(authorization[7:].strip())
        user = db.get(models.User, user_id) if user_id else None
        tenant = user.tenant if user else None
    elif x_api_key:
        tenant = db.query(models.Tenant).filter_by(api_key=x_api_key).first()
    return _active(tenant)


def get_user(
    authorization: Optional[str] = Header(default=None),
    db: Session = Depends(get_db),
) -> models.User:
    """مستخدم مسجّل بتوكن (مش api_key) - للعمليات الحساسة زي تغيير الباسوورد."""
    user = None
    if authorization and authorization.lower().startswith("bearer "):
        user_id = decode_token(authorization[7:].strip())
        user = db.get(models.User, user_id) if user_id else None
    if not user:
        raise HTTPException(status_code=401, detail="invalid credentials")
    _active(user.tenant)
    return user


def get_public_tenant(
    x_public_key: str = Header(...), db: Session = Depends(get_db)
):
    tenant = db.query(models.Tenant).filter_by(public_key=x_public_key).first()
    return _active(tenant)


def require_admin(x_admin_key: str = Header(...)):
    if not settings.ADMIN_KEY or not secrets.compare_digest(
        x_admin_key.encode("utf-8"), settings.ADMIN_KEY.encode("utf-8")
    ):
        raise HTTPException(status_code=401, detail="invalid admin key")
