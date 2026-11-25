"""Masks personal data (phones, emails) before text is sent to the AI."""

import re

_EMAIL = re.compile(r"[\w.+-]+@[\w-]+(?:\.[\w-]+)+")
_PHONE = re.compile(r"(?<!\w)\+?\d[\d\s\-()]{6,}\d(?!\w)")


def _mask_phone(match):
    digits = sum(1 for c in match.group() if c.isdigit())
    return "[phone]" if digits >= 8 else match.group()


def mask_pii(text):
    """بيخفي الإيميلات وأرقام التليفونات قبل ما النص يروح لـ Gemini."""
    if not text:
        return text
    text = _EMAIL.sub("[email]", text)
    return _PHONE.sub(_mask_phone, text)