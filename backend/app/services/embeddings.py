"""Text embeddings (Gemini) and cosine similarity helpers."""

import math
import time

from google import genai
from google.genai import errors, types

from app.config import settings

RETRY_CODES = {429, 500, 503, 504}
ATTEMPTS = 3
BATCH = 20


def _normalize(v: list) -> list:
    n = math.sqrt(sum(x * x for x in v)) or 1.0
    return [x / n for x in v]


def embed_texts(texts: list, task: str) -> list:
    """task: RETRIEVAL_DOCUMENT للشكاوى، RETRIEVAL_QUERY للسؤال."""
    if not texts:
        return []
    if not settings.GEMINI_API_KEY:
        raise RuntimeError("GEMINI_API_KEY is missing")

    client = genai.Client(api_key=settings.GEMINI_API_KEY)
    config = types.EmbedContentConfig(
        task_type=task, output_dimensionality=settings.EMBEDDING_DIM
    )
    out = []
    for i in range(0, len(texts), BATCH):
        chunk = texts[i : i + BATCH]
        last_error = None
        for attempt in range(ATTEMPTS):
            try:
                res = client.models.embed_content(
                    model=settings.EMBEDDING_MODEL, contents=chunk, config=config
                )
                out.extend(_normalize(list(e.values)) for e in res.embeddings)
                break
            except errors.APIError as e:
                if e.code not in RETRY_CODES:
                    raise
                last_error = e
                if attempt < ATTEMPTS - 1:
                    time.sleep(attempt * 2 + 1)
        else:
            raise RuntimeError(f"embedding failed: {last_error}")
    if len(out) != len(texts):
        raise RuntimeError("embedding count mismatch")
    return out
