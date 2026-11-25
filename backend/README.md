# VOC AI — Backend

Multi-tenant **Voice-of-Customer** API. Businesses collect customer feedback (public link, API, CSV import),
and the backend analyzes each message with **Google Gemini**: category, sentiment, priority, summary,
suggested action and suggested reply. It also groups feedback into recurring problems, sends alerts/digests
to Telegram, and answers questions over the feedback (RAG).

Built with **FastAPI · SQLAlchemy · SQLite (swappable) · Gemini**. Pairs with a Flutter client.

## Quick start

```bash
python -m venv venv && source venv/bin/activate      # Windows: venv\Scripts\activate
pip install -r requirements-dev.txt
cp .env.example .env                                  # then fill GEMINI_API_KEY, JWT_SECRET, ADMIN_KEY
uvicorn main:app --reload
```

Open **http://localhost:8000/docs** for interactive API docs. Health check: `GET /health`.

Load demo data (prints demo API keys once, saves nothing to disk):

```bash
python -m scripts.seed_demo
```

### Docker

```bash
cp .env.example .env && docker compose up --build
```

### Tests

```bash
python tests/test_logic_stubbed.py
```

The logic tests run with stubs, so they need no API keys or network. CI runs them on every push.

## Project layout

```
main.py                 App factory, CORS, router registration, background retry loop
app/
  config.py             All settings (read from .env)
  constants.py          Shared literals (languages, feedback types/status, limits)
  models.py             SQLAlchemy models
  schemas.py            Pydantic request models
  serializers.py        Model -> JSON
  deps.py               Auth dependencies (JWT bearer or X-API-Key -> tenant)
  limits.py             Rate limiting + daily AI budget
  routers/              HTTP layer only: auth, tenant, feedback, tickets, entities,
                        public, track, digest, imports, admin, pages, problems, ask
  services/             Business logic: analysis (Gemini), rag, problems, notify,
                        digest, stats, embeddings, ...
scripts/seed_demo.py    Demo data
tests/                  Tests
```

Rule of thumb: **routers stay thin, logic lives in `services/`**.

## Auth

- Dashboard users: `POST /signup`, `POST /login` -> JWT, sent as `Authorization: Bearer <token>`.
- Server-to-server: `X-API-Key: <tenant api key>`.
- Admin endpoints: protected by `ADMIN_KEY`. Cron endpoint: protected by `CRON_KEY`.
- Every query is scoped by `tenant_id`.

## Extending

**Add an endpoint**
1. Create `app/routers/my_feature.py` with `router = APIRouter(tags=["my_feature"])`.
2. Put logic in `app/services/my_feature.py`.
3. Import the module in `main.py` and add it to the router list.

**Change the AI behavior:** edit `app/services/analysis.py` and `app/services/gemini.py`.

**Use another database:** set `DATABASE_URL` (e.g. PostgreSQL).

## Configuration

See `.env.example`. Before production: set a strong `JWT_SECRET`, restrict `CORS_ORIGINS`,
and keep `TELEGRAM_FALLBACK_TO_OWNER` off.

## License

MIT — see `LICENSE`.
