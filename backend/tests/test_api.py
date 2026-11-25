"""اختبارات الـ endpoints بـ TestClient على قاعدة SQLite مؤقتة (من غير Gemini).
تشغيل:  python -m pytest tests/test_api.py -q
"""
import os
import sys
import tempfile
from pathlib import Path

_tmp = tempfile.mkdtemp()
os.environ["DATABASE_URL"] = f"sqlite:///{_tmp}/test.db"
os.environ["JWT_SECRET"] = "t" * 48
os.environ["GEMINI_API_KEY"] = ""
os.environ["RETRY_PENDING_MINUTES"] = "0"
os.environ["ADMIN_KEY"] = "admin-test-key"
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import pytest
from fastapi.testclient import TestClient

from main import app

client = TestClient(app)


def _signup(email: str, name: str):
    r = client.post(
        "/auth/signup",
        json={"email": email, "password": "password123", "business_name": name},
    )
    assert r.status_code == 200, r.text
    return r.json()["token"]


def _h(token: str) -> dict:
    return {"Authorization": f"Bearer {token}"}


@pytest.fixture(scope="module")
def tokens():
    return _signup("a@test.com", "Tenant A"), _signup("b@test.com", "Tenant B")


def test_health_and_home():
    assert client.get("/health").json() == {"status": "ok"}
    assert "running" in client.get("/").json()["status"]


def test_duplicate_email_rejected(tokens):
    r = client.post(
        "/auth/signup",
        json={"email": "a@test.com", "password": "password123", "business_name": "X"},
    )
    assert r.status_code == 409


def test_login_ok_and_wrong_password(tokens):
    ok = client.post("/auth/login", json={"email": "a@test.com", "password": "password123"})
    assert ok.status_code == 200 and "token" in ok.json()
    bad = client.post("/auth/login", json={"email": "a@test.com", "password": "wrong-pass"})
    assert bad.status_code == 401


def test_me_requires_auth(tokens):
    assert client.get("/auth/me").status_code == 401
    assert client.get("/auth/me", headers=_h("garbage")).status_code == 401
    me = client.get("/auth/me", headers=_h(tokens[0]))
    assert me.status_code == 200 and me.json()["tenant"]["name"] == "Tenant A"


def test_tenant_isolation_entities(tokens):
    a, b = tokens
    r = client.post("/entities", headers=_h(a), json={"type": "branch", "name": "Only-A-Branch"})
    assert r.status_code == 200, r.text
    assert "Only-A-Branch" in client.get("/entities", headers=_h(a)).text
    assert "Only-A-Branch" not in client.get("/entities", headers=_h(b)).text


def test_tenant_isolation_feedback_list(tokens):
    a, b = tokens
    assert client.get("/feedback", headers=_h(b)).status_code == 200
    assert client.get("/feedback/999999", headers=_h(a)).status_code == 404


def test_admin_requires_key(tokens):
    assert client.get("/admin/tenants", headers={"X-Admin-Key": "nope"}).status_code == 401
    ok = client.get("/admin/tenants", headers={"X-Admin-Key": "admin-test-key"})
    assert ok.status_code == 200 and len(ok.json()) >= 2


def test_public_requires_valid_key():
    r = client.get("/public/tenant-info", headers={"X-Public-Key": "pub_invalid"})
    assert r.status_code == 401
