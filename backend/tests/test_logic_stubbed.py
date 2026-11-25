"""
اختبارات للمنطق الصافي بدون FastAPI/SQLAlchemy/Gemini الحقيقيين (بتستخدم stubs).
تشغيل:  python tests/test_logic_stubbed.py
مش بديل لاختبارات pytest الحقيقية بعد ما تثبّت المكتبات.
"""
import json
import sys
import time
import types as pytypes
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))


def mod(name, **attrs):
    m = pytypes.ModuleType(name)
    m.__dict__.update(attrs)
    sys.modules[name] = m
    return m


# ---- stubs ----
class APIError(Exception):
    def __init__(self, code, msg="x"):
        super().__init__(msg)
        self.code = code


class HttpOptions:
    def __init__(self, timeout=None):
        self.timeout = timeout


class GenCfg:
    def __init__(self, **kw):
        pass


CALLS = []   # (model, timeout) لكل محاولة
SCRIPT = []  # قائمة نتايج: نص JSON أو Exception


class _Models:
    def generate_content(self, model, contents, config):
        CALLS.append(model)
        item = SCRIPT.pop(0)
        if isinstance(item, Exception):
            raise item
        return pytypes.SimpleNamespace(text=item)


class Client:
    def __init__(self, api_key=None, http_options=None):
        self.models = _Models()


mod("google")
errors_m = mod("google.genai.errors", APIError=APIError)
types_m = mod("google.genai.types", HttpOptions=HttpOptions, GenerateContentConfig=GenCfg)
genai_m = mod("google.genai", Client=Client, errors=errors_m, types=types_m)
sys.modules["google"].genai = genai_m


class S:  # settings
    GEMINI_API_KEY = "k"
    GEMINI_MODEL = "m1"
    GEMINI_FALLBACK_MODELS = "m2,m3"
    GEMINI_TIMEOUT_SECONDS = 20
    TRUSTED_PROXY_HOPS = 0
    AI_DAILY_CALLS = 3
    TIMEZONE = "Africa/Cairo"
    DAILY_ANALYSIS_LIMIT = 200


mod("app")
sys.modules["app"].__path__ = [str(Path(__file__).resolve().parents[1] / "app")]
mod("app.config", settings=S)
mod("app.models", Tenant=object, Feedback=object, Analysis=type("Analysis", (), {"__init__": lambda self, **kw: self.__dict__.update(kw), "__getattr__": lambda self, n: None}), User=object)
sys.modules["app"].models = sys.modules["app.models"]
mod("app.database", SessionLocal=lambda: None)
mod("sqlalchemy", or_=lambda *a: None, select=lambda *a: None, func=None)
mod("sqlalchemy.orm", Session=object)

# gemini + analysis + serializers الحقيقيين
import app.services.gemini as gem  # noqa: E402
gem.time.sleep = lambda s: None
import app.serializers as ser  # noqa: E402
import app.services.analysis as an  # noqa: E402

ok = 0


def check(cond, label):
    global ok
    assert cond, "FAIL: " + label
    ok += 1
    print("PASS", label)


# ---- safe_text ----
check(gem.safe_text('a"""b', 10) == "a'''b", "safe_text يمنع كسر علامات الاقتباس الثلاثية")
check(len(gem.safe_text("x" * 5000, 100)) == 100, "safe_text يقص الطول")

# ---- gemini.generate_json ----
GOOD = json.dumps({"a": 1})
CALLS.clear(); SCRIPT[:] = ["{bad json", GOOD]
check(gem.generate_json("p") == {"a": 1} and CALLS == ["m1", "m1"], "JSON بايظ بيتعاد بدل ما يبوّظ")
CALLS.clear(); SCRIPT[:] = ["```json\n" + GOOD + "\n```"]
check(gem.generate_json("p") == {"a": 1}, "بيشيل أسوار ```json")
CALLS.clear(); SCRIPT[:] = ["", GOOD]
check(gem.generate_json("p") == {"a": 1}, "رد فاضي بيتعاد")
CALLS.clear(); SCRIPT[:] = [APIError(404), GOOD]
check(gem.generate_json("p") == {"a": 1} and CALLS == ["m1", "m2"], "موديل 404 بينقل للموديل اللي بعده")
CALLS.clear(); SCRIPT[:] = [APIError(503), APIError(429), GOOD]
check(gem.generate_json("p") == {"a": 1} and CALLS == ["m1", "m1", "m1"], "503/429 بيتعاد")
CALLS.clear(); SCRIPT[:] = [APIError(401)]
try:
    gem.generate_json("p"); check(False, "401 لازم يرمي")
except APIError:
    check(True, "401 بيرمي فورًا من غير retry")
CALLS.clear(); SCRIPT[:] = [APIError(503)] * 9
try:
    gem.generate_json("p"); check(False, "لازم يفشل")
except RuntimeError as e:
    check(len(CALLS) == 9 and "all models failed" in str(e), "9 محاولات (3 موديلات × 3) وبعدها خطأ واضح")

# ---- تطبيع التحليل ----
class T:  # tenant stub
    categories = "مواعيد, الأسعار، نظافة"
    language = "ar"
    name = "n"
    industry = "i"
    is_active = True

check(an._priority("URGENT ") == "urgent", "priority بحروف كبيرة")
check(an._priority("critical") == "medium", "priority غريبة → medium")
check(an._score("85", "positive") == 85 and an._score(250, "positive") == 100 and an._score(-999, "negative") == -100, "score بيتحصر بين -100 و100")
check(an._score(None, "negative") == -60 and an._score("abc", "positive") == 60, "score ناقص بيتحسب من الانطباع")
check(an._category("الأسعار", T) == "الأسعار" and an._category(" نظافة ", T) == "نظافة", "category مطابقة")
check(an._category("حاجة تانية", T) == "other", "category برا القايمة → other")
check(an._sentiment("Negative") == "negative" and an._sentiment("POSITIVE!") == "positive" and an._sentiment(None) == "neutral", "sentiment بيتطبّع")
check(an.clean_aspects([{"name": "سرعة", "sentiment": "Negative"}, {"name": "سرعة"}, "x"]) == [{"name": "سرعة", "sentiment": "negative"}, {"name": "x", "sentiment": "neutral"}], "aspects بدون تكرار")

# ---- run_analysis بـ db وهمي ----
class DB:
    def add(self, x): pass
    def commit(self): pass
    def refresh(self, x): pass

class FB:
    id = 1; text = "t"; type = "complaint"; product_ref = None; analysis = None

def fake_ok(*a, **k):
    return {"category": "مواعيد", "sentiment": "Negative", "sentiment_score": "-70", "priority": "HIGH",
            "summary": "s", "suggested_action": "a", "suggested_reply": "r", "customer_reply": "c",
            "aspects": [], "mentioned_brands": []}

an.generate_json = lambda prompt, max_wait=None: fake_ok()
fb = FB()
check(an.run_analysis(DB(), fb, T) is True, "run_analysis بينجح")
a = None
# analysis بيتحفظ على fb.analysis؟ run_analysis بتعمل Analysis جديد ومش بتربطه (الربط بالـrelationship في الـDB الحقيقي)
def run_and_get(script):
    holder = {}
    class A(sys.modules["app.models"].Analysis): pass
    fb = FB()
    created = {}
    orig = sys.modules["app.models"].Analysis
    def factory(**kw):
        o = orig(**kw); created["o"] = o; return o
    sys.modules["app.models"].Analysis = factory
    an.models.Analysis = factory
    an.generate_json = script
    try:
        res = an.run_analysis(DB(), fb, T)
    finally:
        sys.modules["app.models"].Analysis = orig
        an.models.Analysis = orig
    return res, created["o"], fb

res, o, fb = run_and_get(lambda p, max_wait=None: fake_ok())
check(res and o.sentiment == "negative" and o.priority == "high" and o.sentiment_score == -70 and o.status == "done" and o.error is None, "الحقول بتتحفظ مطبّعة")
def boom(p, max_wait=None): raise RuntimeError("gemini down")
res, o, fb = run_and_get(boom)
check((not res) and o.status == "pending" and "gemini down" in o.error, "الفشل بيسيب الحالة pending مع سبب")
res, o, fb = run_and_get(lambda p, max_wait=None: ["not", "a", "dict"])
check((not res) and o.status == "pending", "رد مش object بيعتبر فشل")
# تحليل قديم سليم ما يتمسحش لو إعادة التحليل فشلت
prev = sys.modules["app.models"].Analysis(feedback_id=1)
prev.status = "done"; prev.summary = "قديم"
fb2 = FB(); fb2.analysis = prev
an.generate_json = boom
check(an.run_analysis(DB(), fb2, T) is False and prev.status == "done" and prev.summary == "قديم", "إعادة تحليل فاشلة ما بتمسحش النتيجة القديمة")

# ---- serializers.iso ----
import datetime as dt
check(ser.iso(dt.datetime(2026, 11, 23, 10, 0, 0)) == "2026-11-23T10:00:00Z" and ser.iso(None) is None, "iso بيضيف Z")
class AN:  # analysis stub
    status="pending"; error="boom internal"; category=None; sentiment=None; sentiment_score=None; priority=None
    summary=None; suggested_action=None; suggested_reply=None; customer_reply=None; aspects=None; mentioned_brands=None
class F2:
    id=1;text="t";type="complaint";channel="c";status="new";assigned_to=None;customer_name=None;customer_phone=None
    product_ref=None;created_at=dt.datetime(2026,1,1);analysis=AN()
    entity_id=None;entity=None;rating=None;track_code=None
d = ser.feedback_to_dict(F2())
check(d["analysis"]["error"] == "analysis_failed" and "boom" not in json.dumps(d), "تفاصيل الخطأ الداخلي ماتتسربش")
AN.status="done"
check(ser.feedback_to_dict(F2())["analysis"]["error"] is None, "خطأ قديم + تحليل سليم → error=None")

# ---- limits (مع stub لـ fastapi و deps) ----
class HTTPException(Exception):
    def __init__(self, status_code, detail=None): self.status_code=status_code; self.detail=detail
mod("fastapi", HTTPException=HTTPException, Depends=lambda f=None: f, Request=object)
mod("app.deps", get_tenant=lambda: None)
mod("zoneinfo", ZoneInfo=__import__("zoneinfo").ZoneInfo)
import app.limits as lim  # noqa: E402

class Req:
    def __init__(self, headers=None, host="1.1.1.1"):
        self.headers = {k.lower(): v for k, v in (headers or {}).items()}
        self.client = pytypes.SimpleNamespace(host=host)

S.TRUSTED_PROXY_HOPS = 0
check(lim.client_ip(Req({"X-Forwarded-For": "9.9.9.9"})) == "1.1.1.1", "من غير proxy موثوق: X-Forwarded-For بيتتجاهل (ماينفعش يتزوّر)")
S.TRUSTED_PROXY_HOPS = 1
check(lim.client_ip(Req({"X-Forwarded-For": "6.6.6.6, 2.2.2.2"})) == "2.2.2.2", "ورا proxy: بناخد اللي أضافه الـproxy مش اللي كتبه العميل")
S.TRUSTED_PROXY_HOPS = 0

dep = lim.rate_limit("t", 3, 60, "client")
rq = Req({"x-public-key": "A"})
for _ in range(3): dep(rq)
try:
    dep(rq); check(False, "الرابع لازم يتحجب")
except HTTPException as e:
    check(e.status_code == 429, "الحد بيشتغل (429)")
dep(Req({"x-public-key": "B"}))  # عميل تاني من نفس الـIP
check(True, "نشاط تاني على نفس الـIP مابيتحجبش")

bud = lim.ai_budget(2)
ten = pytypes.SimpleNamespace(id=7)
bud(ten)
try:
    bud(ten); check(False, "الميزانية لازم تخلص")
except HTTPException as e:
    check(e.status_code == 429, "ميزانية الـAI اليومية بتتحجب (2+2 > 3)")

# ---- Telegram chat id regex ----
import re
CHAT_ID = re.compile(r"^(-?\d{5,20}|@[A-Za-z0-9_]{4,64})$")
check(all(CHAT_ID.match(x) for x in ["123456789", "-1001234567890", "@my_channel"]) and not any(CHAT_ID.match(x) for x in ["abc", "12", "<script>", ""]), "تحقق chat id")

print(f"\nكل الاختبارات نجحت: {ok}")
