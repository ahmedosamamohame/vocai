"""Background pipeline that runs analysis and notifications after a feedback is saved."""

import logging

from app import models
from app.database import SessionLocal
from app.services.analysis import analyze_in_background
from app.services.notify import notify_reception

log = logging.getLogger(__name__)


def finalize_feedback(feedback_id: int) -> None:
    """
    بيتنفذ في الخلفية بعد حفظ أي رأي جديد:
    1) لو التحليل ما خلصش (فشل أو اتأخر) بيحاول تاني بوقت أطول.
    2) يبعت إشعار Telegram للنشاط (بالتحليل لو جهز).
    """
    try:
        db = SessionLocal()
        try:
            fb = db.get(models.Feedback, feedback_id)
            if not fb:
                return
            done = bool(fb.analysis and fb.analysis.status == "done")
        finally:
            db.close()
        if not done:
            analyze_in_background(feedback_id, max_wait=60)
        notify_reception(feedback_id)
    except Exception:
        log.exception("finalize_feedback failed for %s", feedback_id)
