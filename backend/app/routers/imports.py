import csv
import io
import logging
import time

from fastapi import APIRouter, BackgroundTasks, Depends, HTTPException
from sqlalchemy.orm import Session

from app import models
from app.constants import MAX_TEXT_LENGTH
from app.database import get_db
from app.deps import get_tenant
from app.limits import rate_limit
from app.schemas import ImportIn
from app.services.analysis import analyze_in_background
from app.services.feedback import create_feedback, normalize_text

log = logging.getLogger(__name__)
router = APIRouter(tags=["import"])

MAX_ROWS = 200
ANALYSIS_GAP_SECONDS = 1.5
TYPES = {"complaint", "suggestion", "praise", "question"}
ALIASES = {
    "text": {"text", "review", "comment", "feedback", "الرأي", "النص", "التعليق", "الشكوى"},
    "type": {"type", "النوع"},
    "rating": {"rating", "stars", "score", "التقييم", "النجوم"},
    "entity": {"entity", "branch", "product", "الكيان", "الفرع", "المنتج"},
    "customer_name": {"customer_name", "name", "الاسم"},
    "customer_phone": {"customer_phone", "phone", "الموبايل", "التليفون"},
}


def _canonical(header: str):
    h = (header or "").replace("\ufeff", "").strip().lower().replace(" ", "_")
    for key, names in ALIASES.items():
        if h in names:
            return key
    return None


def _rating(value):
    try:
        n = int(float(str(value).strip()))
    except (TypeError, ValueError):
        return None
    return n if 1 <= n <= 5 else None


def _analyze_batch(ids: list) -> None:
    for fid in ids:
        try:
            analyze_in_background(fid)
        except Exception as e:
            log.warning("import analysis failed for %s: %s", fid, e)
        time.sleep(ANALYSIS_GAP_SECONDS)


@router.post("/import/feedback", dependencies=[Depends(rate_limit("import", 5, 60))])
def import_feedback(
    item: ImportIn,
    background: BackgroundTasks,
    tenant: models.Tenant = Depends(get_tenant),
    db: Session = Depends(get_db),
):
    raw = item.csv_text.replace("\ufeff", "")
    try:
        dialect = csv.Sniffer().sniff(raw[:2000], delimiters=",;\t")
    except csv.Error:
        dialect = csv.excel
    rows = list(csv.reader(io.StringIO(raw), dialect))
    if len(rows) < 2:
        raise HTTPException(status_code=400, detail="file has no data rows")
    header = [_canonical(h) for h in rows[0]]
    if "text" not in header:
        raise HTTPException(status_code=400, detail="missing text column")

    data_rows = rows[1:]
    over_limit = max(len(data_rows) - MAX_ROWS, 0)
    data_rows = data_rows[:MAX_ROWS]

    by_name = {
        e.name.strip().casefold(): e
        for e in db.query(models.Entity).filter(
            models.Entity.tenant_id == tenant.id, models.Entity.is_active.is_(True)
        )
    }
    seen = {
        normalize_text(t)
        for (t,) in db.query(models.Feedback.text).filter(
            models.Feedback.tenant_id == tenant.id
        )
    }

    ids, unknown, duplicates, empty = [], set(), 0, 0
    for row in data_rows:
        cell = {}
        for key, value in zip(header, row):
            if key and key not in cell:
                cell[key] = (value or "").strip()
        text = cell.get("text", "")[:MAX_TEXT_LENGTH]
        if not text:
            empty += 1
            continue
        norm = normalize_text(text)
        if norm in seen:
            duplicates += 1
            continue
        seen.add(norm)

        rating = _rating(cell.get("rating"))
        ftype = (cell.get("type") or "").lower()
        if ftype not in TYPES:
            ftype = "praise" if rating and rating >= 4 else "complaint"
        entity = None
        name = cell.get("entity", "")
        if name:
            entity = by_name.get(name.casefold())
            if entity is None:
                unknown.add(name)
        fb = create_feedback(
            db,
            tenant,
            text,
            ftype,
            "import",
            customer_name=cell.get("customer_name"),
            customer_phone=cell.get("customer_phone"),
            entity=entity,
            rating=rating,
            strict=False,
        )
        ids.append(fb.id)

    if ids:
        background.add_task(_analyze_batch, ids)
    return {
        "imported": len(ids),
        "skipped_duplicates": duplicates,
        "skipped_empty": empty,
        "over_limit": over_limit,
        "unknown_entities": sorted(unknown),
        "analysis": "running_in_background" if ids else "none",
    }