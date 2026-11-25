from fastapi import APIRouter, Depends, HTTPException
from fastapi.responses import HTMLResponse
from sqlalchemy.orm import Session

from app import models
from app.database import get_db
from app.limits import rate_limit

router = APIRouter(tags=["track"])

PAGE = """<!doctype html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Track</title>
<style>
*{box-sizing:border-box}
[hidden]{display:none!important}
body{margin:0;background:#f3f1fb;color:#1b1a22;font-family:system-ui,-apple-system,"Segoe UI",Tahoma,sans-serif}
.wrap{max-width:480px;margin:0 auto;padding:28px 18px 48px}
.logo{width:54px;height:54px;border-radius:18px;background:#d9d2f7;display:flex;align-items:center;justify-content:center;font-size:26px}
h1{font-size:24px;margin:22px 0 6px}
.sub{color:#7c7a8a;margin:0 0 22px}
.card{background:#fff;border-radius:22px;padding:22px;margin-bottom:14px}
.steps{display:flex;gap:8px}
.step{flex:1;text-align:center;padding:12px 4px;border-radius:14px;background:#ece9f7;color:#7c7a8a;font-size:14px}
.step.on{background:#d9d2f7;color:#1b1a22;font-weight:700}
.card h2{font-size:16px;margin:0 0 10px}
.ev{padding:10px 0;border-top:1px solid #eee;line-height:1.7}
.ev:first-of-type{border-top:0}
.when{color:#7c7a8a;font-size:13px}
.err{border-radius:18px;padding:14px 16px;background:#fde8e8;color:#b02a2a}
</style>
</head>
<body>
<div class="wrap">
  <div class="logo">📋</div>
  <h1 id="biz">...</h1>
  <p class="sub" id="code"></p>
  <div id="err" class="err" hidden></div>
  <div id="main" hidden>
    <div class="card"><div class="steps" id="steps"></div></div>
    <div class="card"><h2 id="uph"></h2><div id="events"></div></div>
  </div>
</div>
<script>
var code = decodeURIComponent(location.pathname.split('/').filter(Boolean).pop() || '');
var T = {
  ar: {code:'كود المتابعة', st_new:'تم الاستلام', st_in_progress:'قيد المعالجة', st_resolved:'تم الحل', st_closed:'مغلقة', updates:'آخر التحديثات', none:'لا توجد تحديثات بعد.', bad:'الكود غير صحيح'},
  en: {code:'Tracking code', st_new:'Received', st_in_progress:'In progress', st_resolved:'Resolved', st_closed:'Closed', updates:'Latest updates', none:'No updates yet.', bad:'This code is not valid'}
};
var lang = 'ar';
function $(id) { return document.getElementById(id); }
function t(k) { return T[lang][k]; }
function when(s) {
  var d = new Date(/Z|[+-][0-9][0-9]:[0-9][0-9]$/.test(s) ? s : s + 'Z');
  return d.toLocaleString();
}
async function init() {
  try {
    var r = await fetch('/public/track/' + encodeURIComponent(code));
    if (!r.ok) throw new Error('bad');
    var d = await r.json();
    lang = d.language === 'en' ? 'en' : 'ar';
    document.documentElement.lang = lang;
    document.documentElement.dir = lang === 'ar' ? 'rtl' : 'ltr';
    $('biz').textContent = d.business;
    document.title = d.business;
    $('code').textContent = t('code') + ': ' + code.toUpperCase();
    var order = ['new', 'in_progress', 'resolved'];
    var idx = d.status === 'closed' ? 2 : Math.max(order.indexOf(d.status), 0);
    var steps = $('steps');
    order.forEach(function (k, i) {
      var s = document.createElement('div');
      s.className = 'step' + (i <= idx ? ' on' : '');
      s.textContent = t('st_' + (k === 'resolved' && d.status === 'closed' ? 'closed' : k));
      steps.appendChild(s);
    });
    $('uph').textContent = t('updates');
    var box = $('events');
    if (!d.events.length) {
      var n = document.createElement('div');
      n.className = 'ev';
      n.textContent = t('none');
      box.appendChild(n);
    }
    d.events.slice().reverse().forEach(function (ev) {
      var row = document.createElement('div');
      row.className = 'ev';
      var text = document.createElement('div');
      text.textContent = ev.kind === 'status' ? t('st_' + ev.status) : ev.text;
      var at = document.createElement('div');
      at.className = 'when';
      at.textContent = when(ev.at);
      row.appendChild(text);
      row.appendChild(at);
      box.appendChild(row);
    });
    $('main').hidden = false;
  } catch (e) {
    $('biz').textContent = '';
    $('err').textContent = t('bad');
    $('err').hidden = false;
  }
}
init();
</script>
</body>
</html>
"""


@router.get("/public/track/{code}", dependencies=[Depends(rate_limit("track", 30, 60))])
def track(code: str, db: Session = Depends(get_db)):
    fb = db.query(models.Feedback).filter_by(track_code=code.strip().upper()).first()
    if not fb:
        raise HTTPException(status_code=404, detail="not found")
    events = []
    for ev in fb.events:
        if ev.kind == "status":
            events.append({"kind": "status", "status": ev.new_value, "text": None, "at": ev.created_at})
        elif ev.kind == "note" and ev.is_public:
            events.append({"kind": "note", "status": None, "text": ev.text, "at": ev.created_at})
    return {
        "business": fb.tenant.name,
        "language": fb.tenant.language,
        "status": fb.status,
        "created_at": fb.created_at,
        "entity": fb.entity.name if fb.entity else None,
        "events": events,
    }


@router.get("/t/{code}", response_class=HTMLResponse, include_in_schema=False)
def track_page(code: str):
    return PAGE