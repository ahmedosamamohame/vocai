import asyncio
import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy import text

from app.config import settings
from app.database import SessionLocal
from app.migrate import run_migrations
from app.routers import (
    admin,
    ask,
    auth,
    digest,
    entities,
    feedback,
    imports,
    pages,
    problems,
    public,
    tenant,
    tickets,
    track,
)
from app.services.analysis import retry_pending

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s: %(message)s")
log = logging.getLogger("voc")


def _check_settings() -> None:
    if not settings.JWT_SECRET:
        raise RuntimeError("JWT_SECRET is missing in .env (use a random string of 32+ chars)")
    if len(settings.JWT_SECRET) < 32:
        log.warning("JWT_SECRET is shorter than 32 characters")
    if not settings.GEMINI_API_KEY:
        log.warning("GEMINI_API_KEY is missing - analysis will stay pending")
    if settings.CORS_ORIGINS.strip() == "*":
        log.warning("CORS_ORIGINS is '*' - restrict it in production")
    if settings.TELEGRAM_FALLBACK_TO_OWNER:
        log.warning("TELEGRAM_FALLBACK_TO_OWNER is on - customers' messages of tenants "
                    "without their own Telegram chat go to TELEGRAM_CHAT_ID")


async def _retry_loop() -> None:
    while True:
        await asyncio.sleep(settings.RETRY_PENDING_MINUTES * 60)
        try:
            n = await asyncio.to_thread(retry_pending)
            if n:
                log.info("re-analyzed %s pending feedback", n)
        except Exception:
            log.exception("retry pending failed")


@asynccontextmanager
async def lifespan(app: FastAPI):
    _check_settings()
    task = None
    if settings.RETRY_PENDING_MINUTES > 0:
        task = asyncio.create_task(_retry_loop())
    yield
    if task:
        task.cancel()


run_migrations()
app = FastAPI(
    title="VOC AI",
    version="1.0.0",
    description=(
        "Multi-tenant Voice-of-Customer API. Collect customer feedback, analyze it with Gemini "
        "(category, sentiment, priority, suggested reply), track tickets, group recurring problems, "
        "and send alerts/digests to Telegram. Auth: `Authorization: Bearer <jwt>` or `X-API-Key`."
    ),
    openapi_tags=[
        {"name": "auth", "description": "Sign up, log in, current user."},
        {"name": "tenant", "description": "Business profile, settings and public link keys."},
        {"name": "feedback", "description": "Create, list, update and delete feedback; dashboard stats."},
        {"name": "tickets", "description": "Ticket timeline: status changes, assignment, notes."},
        {"name": "entities", "description": "Branches, doctors, products... that feedback can target."},
        {"name": "public", "description": "Public endpoints used by the feedback form."},
        {"name": "track", "description": "Customer-facing ticket tracking by code."},
        {"name": "digest", "description": "Weekly digest and cron endpoint."},
        {"name": "imports", "description": "Bulk CSV import of feedback."},
        {"name": "admin", "description": "Admin-only tenant management (ADMIN_KEY)."},
        {"name": "pages", "description": "Server-rendered public form page."},
        {"name": "problems", "description": "Recurring problems grouped from feedback."},
        {"name": "ask", "description": "Ask questions over your feedback (RAG)."},
    ],
    lifespan=lifespan,
)

origins = [o.strip() for o in settings.CORS_ORIGINS.split(",") if o.strip()]
app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_methods=["*"],
    allow_headers=["*"],
)

for module in (
    auth,
    tenant,
    feedback,
    tickets,
    entities,
    public,
    track,
    digest,
    imports,
    admin,
    pages,
    problems,
    ask,
):
    app.include_router(module.router)


@app.get("/")
def home():
    return {"status": "VOC AI is running"}


@app.get("/health")
def health():
    db = SessionLocal()
    try:
        db.execute(text("select 1"))
    except Exception:
        raise HTTPException(status_code=503, detail="database unavailable")
    finally:
        db.close()
    return {"status": "ok"}
