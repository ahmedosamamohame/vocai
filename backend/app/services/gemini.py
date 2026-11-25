"""Thin Gemini client: model fallback, timeouts, JSON output, error handling."""

import json
import logging
import re
import time

from google import genai
from google.genai import errors, types

from app.config import settings

log = logging.getLogger(__name__)

RETRY_CODES = {429, 500, 503, 504}
ATTEMPTS_PER_MODEL = 3
_FENCE = re.compile(r"^```(?:json)?\s*|\s*```$", re.IGNORECASE)


def safe_text(value, limit: int) -> str:
    """نص جاي من العميل هيتحط جوه برومبت: نقص الطول ونمنع كسر علامات الاقتباس."""
    return str(value or "").replace('"""', "'''")[:limit]


def _models():
    fallbacks = [
        m.strip() for m in settings.GEMINI_FALLBACK_MODELS.split(",") if m.strip()
    ]
    return [settings.GEMINI_MODEL] + [m for m in fallbacks if m != settings.GEMINI_MODEL]


def _is_network_error(e: Exception) -> bool:
    module = type(e).__module__ or ""
    return module.startswith(("httpx", "httpcore")) or isinstance(
        e, (TimeoutError, ConnectionError)
    )


def _parse(text) -> object:
    if not text:
        raise ValueError("empty answer from model")
    return json.loads(_FENCE.sub("", str(text).strip()))


def generate_json(prompt: str, max_wait: float | None = None):
    """
    بيجرّب الموديلات بالترتيب. max_wait = أقصى وقت إجمالي بالثواني (None = من غير حد).
    بيعيد المحاولة عند: أخطاء مؤقتة، JSON بايظ أو فاضي، انقطاع الشبكة.
    بينتقل للموديل التالي لو الموديل مش موجود (404).
    """
    if not settings.GEMINI_API_KEY:
        raise RuntimeError("GEMINI_API_KEY is missing")

    deadline = time.monotonic() + max_wait if max_wait else None
    config = types.GenerateContentConfig(
        response_mime_type="application/json", temperature=0.2
    )
    last_error = None
    models = _models()
    for mi, model in enumerate(models):
        for attempt in range(ATTEMPTS_PER_MODEL):
            timeout = float(settings.GEMINI_TIMEOUT_SECONDS)
            if deadline is not None:
                remaining = deadline - time.monotonic()
                if remaining <= 0.5:
                    raise RuntimeError(f"ai timeout - last: {last_error}")
                timeout = min(timeout, remaining)
            client = genai.Client(
                api_key=settings.GEMINI_API_KEY,
                http_options=types.HttpOptions(timeout=int(timeout * 1000)),
            )
            try:
                response = client.models.generate_content(
                    model=model, contents=prompt, config=config
                )
                return _parse(response.text)
            except errors.APIError as e:
                if e.code == 404:
                    last_error = f"[{model}] model not found"
                    log.warning("gemini model not available: %s", model)
                    break  # جرّب الموديل اللي بعده
                if e.code not in RETRY_CODES:
                    raise
                last_error = f"[{model}] {e}"
            except (ValueError, TypeError) as e:  # JSON بايظ/فاضي
                last_error = f"[{model}] bad json: {e}"
            except Exception as e:
                if not _is_network_error(e):
                    raise
                last_error = f"[{model}] network: {e}"

            is_last = mi == len(models) - 1 and attempt == ATTEMPTS_PER_MODEL - 1
            if not is_last:
                time.sleep(attempt + 1)
    raise RuntimeError(f"all models failed - last: {last_error}")
