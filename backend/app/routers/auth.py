from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app import models
from app.database import get_db
from app.deps import get_tenant, get_user
from app.limits import rate_limit
from app.schemas import ChangePasswordIn, DeleteAccountIn, LoginIn, SignupIn
from app.security import (
    create_token,
    hash_password,
    new_api_key,
    new_public_key,
    verify_password,
)
from app.serializers import tenant_to_dict
from app.services.account import delete_tenant

router = APIRouter(prefix="/auth", tags=["auth"])


def _session_payload(user: models.User):
    return {"token": create_token(user.id), "tenant": tenant_to_dict(user.tenant)}


@router.post("/signup", dependencies=[Depends(rate_limit("signup", 5, 3600))])
def signup(item: SignupIn, db: Session = Depends(get_db)):
    email = item.email.strip().lower()
    if db.query(models.User).filter_by(email=email).first():
        raise HTTPException(status_code=409, detail="email already registered")
    tenant = models.Tenant(
        name=item.business_name.strip(),
        industry=item.industry.strip(),
        categories=item.categories.strip(),
        language=item.language,
        api_key=new_api_key(),
        public_key=new_public_key(),
    )
    db.add(tenant)
    db.flush()
    user = models.User(
        email=email,
        password_hash=hash_password(item.password),
        tenant_id=tenant.id,
    )
    db.add(user)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(status_code=409, detail="email already registered")
    db.refresh(user)
    return _session_payload(user)


@router.post("/login", dependencies=[Depends(rate_limit("login", 10, 60))])
def login(item: LoginIn, db: Session = Depends(get_db)):
    user = db.query(models.User).filter_by(email=item.email.strip().lower()).first()
    if not user or not verify_password(item.password, user.password_hash):
        raise HTTPException(status_code=401, detail="wrong email or password")
    if not user.tenant.is_active:
        raise HTTPException(status_code=403, detail="account is disabled")
    return _session_payload(user)


@router.get("/me")
def me(tenant: models.Tenant = Depends(get_tenant)):
    return {"tenant": tenant_to_dict(tenant)}


@router.post(
    "/change-password", dependencies=[Depends(rate_limit("change_password", 5, 600))]
)
def change_password(
    item: ChangePasswordIn,
    user: models.User = Depends(get_user),
    db: Session = Depends(get_db),
):
    if not verify_password(item.current_password, user.password_hash):
        raise HTTPException(status_code=401, detail="wrong password")
    user.password_hash = hash_password(item.new_password)
    db.commit()
    return {"status": "ok"}


@router.post(
    "/delete-account", dependencies=[Depends(rate_limit("delete_account", 3, 600))]
)
def delete_account(
    item: DeleteAccountIn,
    user: models.User = Depends(get_user),
    db: Session = Depends(get_db),
):
    """بيمسح النشاط وكل آراءه وتحليلاته ومشاكله ومستخدميه نهائيًا."""
    if not verify_password(item.password, user.password_hash):
        raise HTTPException(status_code=401, detail="wrong password")
    delete_tenant(db, user.tenant)
    return {"status": "deleted"}
