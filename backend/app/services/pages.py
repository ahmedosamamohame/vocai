"""Public feedback form and tracking page (server-rendered HTML)."""

from fastapi import APIRouter
from fastapi.responses import HTMLResponse

router = APIRouter(tags=["pages"], include_in_schema=False)

PAGE = """<!doctype html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Feedback</title>
<style>
*{box-sizing:border-box}
[hidden]{display:none!important}
body{margin:0;background:#f3f1fb;color:#1b1a22;font-family:system-ui,-apple-system,"Segoe UI",Tahoma,sans-serif}
.wrap{max-width:480px;margin:0 auto;padding:28px 18px 48px}
.logo{width:54px;height:54px;border-radius:18px;background:#d9d2f7;display:flex;align-items:center;justify-content:center;font-size:26px}
h1{font-size:26px;margin:22px 0 6px}
.sub{color:#7c7a8a;margin:0 0 22px}
.chips{display:flex;gap:8px;margin-bottom:14px;flex-wrap:wrap}
.chip{border:0;border-radius:20px;padding:10px 16px;background:#fff;font:inherit;cursor:pointer}
.chip.on{background:#d9d2f7;font-weight:700}
textarea,input{width:100%;border:0;border-radius:18px;padding:14px 16px;background:#fff;font:inherit;margin-bottom:12px}
textarea{min-height:130px;resize:vertical}
.send{width:100%;border:0;border-radius:22px;padding:16px;background:#1b1a22;color:#fff;font:inherit;font-weight:700;cursor:pointer}
.send:disabled{opacity:.6}
.err{border-radius:18px;padding:14px 16px;margin-bottom:12px;background:#fde8e8;color:#b02a2a}
.reply{background:#fff;border-radius:22px;padding:22px;line-height:1.8}
.reply b{display:block;margin-bottom:8px}
</style>
</head>
<body>
<div class="wrap">
  <div class="logo">🎧</div>
  <h1 id="biz">...</h1>
  <p class="sub" data-t="sub"></p>
  <div id="form">
    <div class="chips" id="chips"></div>
    <textarea id="text" data-p="ph_text"></textarea>
    <input id="cname" data-p="ph_name" maxlength="100">
    <input id="cphone" data-p="ph_phone" maxlength="50" inputmode="tel">
    <div id="err" class="err" hidden></div>
    <button class="send" id="btn" data-t="send"></button>
  </div>
  <div id="done" class="reply" hidden><b data-t="done_title"></b><span id="reply"></span></div>
</div>
<script>
var key = location.pathname.split('/').filter(Boolean).pop();
var H = {'X-Public-Key': key};
var T = {
  ar: {sub:'اكتب رأيك أو شكواك وسيصل لفريقنا فوراً', send:'إرسال', sending:'جاري الإرسال...', ph_text:'اكتب هنا...', ph_name:'اسمك (اختياري)', ph_phone:'رقم موبايلك للتواصل (اختياري)', done_title:'وصلتنا رسالتك', required:'اكتب رسالتك أولاً', fail:'حدث خطأ، حاول مرة أخرى', busy:'طلبات كثيرة، جرّب بعد قليل', badlink:'هذا الرابط غير صحيح', complaint:'شكوى', praise:'إشادة', suggestion:'اقتراح', thanks:'شكراً لتواصلك معنا.'},
  en: {sub:'Write your feedback and it will reach our team right away', send:'Send', sending:'Sending...', ph_text:'Write here...', ph_name:'Your name (optional)', ph_phone:'Phone number to reach you (optional)', done_title:'We received your message', required:'Please write your message first', fail:'Something went wrong, try again', busy:'Too many requests, try again shortly', badlink:'This link is not valid', complaint:'Complaint', praise:'Praise', suggestion:'Suggestion', thanks:'Thank you for contacting us.'}
};
var lang = 'ar', type = 'complaint';
function $(id) { return document.getElementById(id); }
function t(k) { return T[lang][k]; }
function fail(m) { var e = $('err'); e.textContent = m; e.hidden = false; }
function drawChips() {
  var box = $('chips');
  box.textContent = '';
  ['complaint', 'praise', 'suggestion'].forEach(function (k) {
    var b = document.createElement('button');
    b.type = 'button';
    b.className = 'chip' + (k === type ? ' on' : '');
    b.textContent = t(k);
    b.onclick = function () { type = k; drawChips(); };
    box.appendChild(b);
  });
}
function apply() {
  document.documentElement.lang = lang;
  document.documentElement.dir = lang === 'ar' ? 'rtl' : 'ltr';
  document.querySelectorAll('[data-t]').forEach(function (e) { e.textContent = t(e.dataset.t); });
  document.querySelectorAll('[data-p]').forEach(function (e) { e.placeholder = t(e.dataset.p); });
  drawChips();
}
async function init() {
  apply();
  try {
    var r = await fetch('/public/tenant-info', {headers: H});
    if (!r.ok) throw new Error('bad');
    var d = await r.json();
    lang = d.language === 'en' ? 'en' : 'ar';
    $('biz').textContent = d.name;
    document.title = d.name;
    apply();
  } catch (e) {
    $('form').hidden = true;
    $('biz').textContent = '';
    $('done').hidden = false;
    $('reply').textContent = t('badlink');
  }
}
async function send() {
  var text = $('text').value.trim();
  $('err').hidden = true;
  if (!text) { fail(t('required')); return; }
  var btn = $('btn');
  btn.disabled = true;
  btn.textContent = t('sending');
  try {
    var r = await fetch('/public/feedback', {
      method: 'POST',
      headers: {'X-Public-Key': key, 'Content-Type': 'application/json'},
      body: JSON.stringify({
        text: text,
        type: type,
        customer_name: $('cname').value.trim() || null,
        customer_phone: $('cphone').value.trim() || null
      })
    });
    if (r.status === 429) throw new Error('busy');
    if (!r.ok) throw new Error('fail');
    var d = await r.json();
    $('form').hidden = true;
    $('reply').textContent = d.reply || t('thanks');
    $('done').hidden = false;
  } catch (e) {
    fail(e.message === 'busy' ? t('busy') : t('fail'));
    btn.disabled = false;
    btn.textContent = t('send');
  }
}
$('btn').onclick = send;
init();
</script>
</body>
</html>
"""


@router.get("/f/{public_key}", response_class=HTMLResponse)
def feedback_form(public_key: str):
    return PAGE