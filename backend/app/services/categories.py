"""Suggests feedback categories for a tenant based on its industry."""

from app.services.gemini import generate_json, safe_text

PROMPT = """Suggest customer-feedback categories for a business.
Business name: {name}
Business type: {industry}

Return ONLY a JSON object: {{"categories": [...]}}
Rules:
- 6 to 8 short categories (1-3 words each), written in {lang}
- cover what customers of this kind of business usually complain about or praise
- no duplicates, no generic words like "other"
"""


def suggest_categories(name: str, industry: str, language: str) -> list:
    prompt = PROMPT.format(
        name=safe_text(name, 200),
        industry=safe_text(industry, 200),
        lang="Arabic" if language == "ar" else "English",
    )
    data = generate_json(prompt)
    raw = data.get("categories", []) if isinstance(data, dict) else []
    seen, result = set(), []
    for item in raw:
        cat = str(item).strip()
        if cat and cat not in seen:
            seen.add(cat)
            result.append(cat)
    return result[:8]
