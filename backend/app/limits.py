import hashlib
import time
from collections import defaultdict, deque
from datetime import datetime, timezone
from threading import Lock
from zoneinfo import ZoneInfo

from fastapi import Depends, HTTPException, Request
from sqlalchemy.orm import Session

from app import models
from app.config import settings
from app.deps import get_tenant

_hits = defaultdict(deque)
_lock = Lock()
_calls = 0
_ai_used = defaultdict(int)  # (tenant_id, yyyy-mm-dd) -> عدد استدعاءات الـAI


def client_ip(request: Request) -> str:
    """
    IP العميل الحقيقي. ورا proxy موثوق اضبط TRUSTED_PROXY_HOPS (مثلا 1)،
    وبناخد العنوان اللي أضافه الـproxy مش اللي العميل كتبه.
    """
    hops = settings.TRUSTED_PROXY_HOPS
    if hops > 0:
        parts = [
            p.strip()
            for p in request.headers.get("x-forwarded-for", "").split(",")
            if p.strip()
        ]
        if len(parts) >= hops:
            return parts[-hops]
    return request.client.host if request.client else "unknown"


def _credential_hash(request: Request) -> str:
    raw = (
        request.headers.get("x-public-key")
        or request.headers.get("x-api-key")
        or request.headers.get("authorization")
        or ""
    )
    return hashlib.sha256(raw.encode()).hexdigest()[:16] if raw else ""


def _purge(now: float) -> None:
    for key in [k for k, q in _hits.items() if not q or now - q[-1] > 3600]:
        _hits.pop(key, None)


def rate_limit(name: str, max_calls: int, per_seconds: int, scope: str = "ip"):
    """
    scope="ip": الحد لكل IP (للتسجيل والدخول).
    scope="client": الحد لكل (IP + مفتاح/توكن)، فالأنشطة اللي بتشارك نفس الواي فاي
    مابتحجبش بعض.
    """

    def dependency(request: Request):
        global _calls
        ip = client_ip(request)
        key = (name, ip, _credential_hash(request) if scope == "client" else "")
        now = time.monotonic()
        with _lock:
            _calls += 1
            if _calls % 500 == 0:
                _purge(now)
            queue = _hits[key]
            while queue and now - queue[0] > per_seconds:
                queue.popleft()
            if len(queue) >= max_calls:
                raise HTTPException(
                    status_code=429, detail="too many requests, try again later"
                )
            queue.append(now)

    return dependency


def ai_budget(cost: int = 1):
    """ميزانية يومية لاستدعاءات الـAI لكل نشاط (في الذاكرة - بتتصفّر مع إعادة التشغيل)."""

    def dependency(tenant: models.Tenant = Depends(get_tenant)):
        limit = settings.AI_DAILY_CALLS
        if not limit:
            return
        today = datetime.now(timezone.utc).strftime("%Y-%m-%d")
        key = (tenant.id, today)
        with _lock:
            for old in [k for k in _ai_used if k[1] != today]:
                _ai_used.pop(old, None)
            if _ai_used[key] + cost > limit:
                raise HTTPException(status_code=429, detail="daily AI limit reached")
            _ai_used[key] += cost

    return dependency


def _day_start_utc() -> datetime:
    try:
        tz = ZoneInfo(settings.TIMEZONE)
    except Exception:
        tz = timezone.utc
    local = datetime.now(tz).replace(hour=0, minute=0, second=0, microsecond=0)
    return local.astimezone(timezone.utc).replace(tzinfo=None)


def check_daily_quota(db: Session, tenant: models.Tenant):
    used = (
        db.query(models.Feedback)
        .filter(
            models.Feedback.tenant_id == tenant.id,
            models.Feedback.created_at >= _day_start_utc(),
        )
        .count()
    )
    if used >= settings.DAILY_ANALYSIS_LIMIT:
        raise HTTPException(status_code=429, detail="daily feedback limit reached")
