# VOC AI — Voice of Customer Platform

**Turn raw customer feedback into decisions with LLMs.** Customers write a complaint, a compliment or an idea (through a link or a QR code), an LLM (Google Gemini) reads it, and the business gets a classified, prioritised ticket with a suggested action and a ready reply, plus the recurring problems behind the noise.

One platform, any business: a clinic, a car showroom, a clothing store, a restaurant, a hospital, an internet provider. You describe your business once, and everything adapts to it.

![Flutter](https://img.shields.io/badge/Flutter-Cubit-02569B?logo=flutter&logoColor=white)
![FastAPI](https://img.shields.io/badge/FastAPI-Python%203.13-009688?logo=fastapi&logoColor=white)
![Gemini](https://img.shields.io/badge/Google-Gemini-4285F4?logo=google&logoColor=white)
![Languages](https://img.shields.io/badge/UI-Arabic%20%2B%20English-5B67D8)
![License](https://img.shields.io/badge/License-MIT-green)

<p align="center">
  <img src="docs/screenshots/05-dashboard-home.png" width="260" alt="Dashboard"/>
  <img src="docs/screenshots/01-customer-form.jpg" width="200" alt="Customer form"/>
  <img src="docs/screenshots/08-ai-analysis.png" width="260" alt="AI analysis"/>
</p>

---

## Table of contents

1. [Why I built this](#why-i-built-this)
2. [What it does](#what-it-does)
3. [Screenshots](#screenshots)
4. [Who can use it](#who-can-use-it)
5. [How it works](#how-it-works)
6. [Tech stack](#tech-stack)
7. [How the AI parts work (LLM, embeddings, RAG)](#how-the-ai-parts-work)
8. [Architecture](#architecture)
9. [Getting started](#getting-started)
10. [Test it from a real phone (QR + tunnel)](#test-it-from-a-real-phone)
11. [Connecting your own system](#connecting-your-own-system)
12. [Configuration](#configuration)
13. [API overview](#api-overview)
14. [Extending the project](#extending-the-project)
15. [Security and limits](#security-and-limits)
16. [Troubleshooting](#troubleshooting)
17. [Author and license](#author-and-license)

---

## Why I built this

Every business that serves people gets feedback: Google reviews, WhatsApp messages, phone calls, paper forms. Almost nobody reads all of it, and the owner never sees the pattern: *"Cairo branch waiting time keeps coming up"*, *"every complaint this week mentions the same product"*.

I wanted a tool that does three things without manual work:

1. **Collects** feedback from anywhere (a public link, a QR code on the counter, an API, a CSV file).
2. **Understands** each message: what it is about, how angry the customer is, how urgent it is, and what to do about it.
3. **Shows the big picture**: recurring problems, trends, and answers to questions like *"what do customers hate most about our delivery?"*

It is built to be **generic**. A dental clinic is just one tenant. A hospital or a car showroom plugs in the same way, with its own categories, branches and language.

---

## What it does

**For the customer**
- Opens a public page from a link or a QR code. No app, no account.
- Chooses *complaint / praise / suggestion*, writes the message, optionally rates 1 to 5 stars and leaves a name and phone number.
- Gets a **tracking code** and a polite reply immediately.
- Can open a **tracking page** later and see the status of the ticket and the notes the business chose to show.

**For the business**
- **AI analysis of every message**: category, sentiment (and a -100..100 score), priority (urgent / high / medium / low), a one-line summary, a suggested action for the staff, a suggested reply and a short reply that goes straight to the customer.
- **Aspect detection**: the specific things a customer talks about (for a car showroom: *dealing with staff*, *price*, *delivery time*), each with its own sentiment.
- **Competitor / brand mentions**: names of other places or products the customer mentions.
- **Tickets**: status flow *New → In progress → Resolved → Closed*, internal notes, notes visible to the customer, and assignment to a person (every change is logged in the ticket timeline).
- **Recurring problems**: complaints are grouped by root cause and ranked by importance.
- **Ask your data**: a chat over your own feedback (RAG) that answers with references to real messages.
- **Auto FAQ**: draft FAQ entries generated from what customers keep asking or complaining about.
- **Stats**: totals, sentiment split, average sentiment, most mentioned aspects.
- **Branches and entities**: each branch, doctor or product gets its own link and QR code, so feedback is tied to the right place.
- **Telegram alerts**: every new message (urgent and high-priority ones are flagged with 🚨) and **spike detection** when negative feedback jumps above the normal level.
- **Weekly digest**: an AI summary of the week, sent on demand or by a cron job.
- **CSV import**: bring existing reviews in bulk (up to 200 rows per file).
- **Arabic and English** with automatic RTL / LTR.
- **Multi-tenant**: every business sees only its own data.

---

## Screenshots

### The customer side

| Public form (from the QR) | Confirmation + tracking code | Tracking page | Tracking page after a reply |
|---|---|---|---|
| <img src="docs/screenshots/01-customer-form.jpg" width="190"/> | <img src="docs/screenshots/02-customer-confirmation.jpg" width="190"/> | <img src="docs/screenshots/03-tracking-received.jpg" width="190"/> | <img src="docs/screenshots/04-tracking-updated.jpg" width="190"/> |

### The business dashboard (Flutter)

| Home | Recent feedback | Feedback details |
|---|---|---|
| <img src="docs/screenshots/05-dashboard-home.png" width="250"/> | <img src="docs/screenshots/06-recent-feedback.png" width="250"/> | <img src="docs/screenshots/07-feedback-details.png" width="250"/> |

| AI analysis | Reply and status | Ticket notes |
|---|---|---|
| <img src="docs/screenshots/08-ai-analysis.png" width="250"/> | <img src="docs/screenshots/09-reply-and-status.png" width="250"/> | <img src="docs/screenshots/10-ticket-notes.png" width="250"/> |

| Recurring problems | Stats | More menu |
|---|---|---|
| <img src="docs/screenshots/11-problems.png" width="250"/> | <img src="docs/screenshots/12-stats.png" width="250"/> | <img src="docs/screenshots/13-more-menu.png" width="250"/> |

| Branch QR code |
|---|
| <img src="docs/screenshots/14-entity-qr.png" width="250"/> |

> The demo data in these screenshots is a car showroom ("معرض سيارات") with test messages. Personal data was blurred.

---

## Who can use it

Anything that has customers and feedback. The same engine, a different business description.

| # | Business | What you would learn from it |
|---|---|---|
| 1 | Dental / medical clinic | waiting time, cleanliness, doctor behaviour, prices |
| 2 | Hospital | emergency delays, nursing, billing, cleanliness per department |
| 3 | Pharmacy | stock availability, staff advice, prices |
| 4 | Car showroom | sales staff, price clarity, delivery time, after-sales |
| 5 | Car repair shop | repair quality, delays, hidden costs |
| 6 | Clothing store | sizes, fabric quality, returns, shipping |
| 7 | Supermarket | queues, freshness, prices, cleanliness |
| 8 | Restaurant / cafe | food quality, service speed, hygiene per branch |
| 9 | Hotel | rooms, cleaning, reception, noise |
| 10 | Internet / telecom provider | outages, support response, billing |
| 11 | Bank | queues, app problems, fees |
| 12 | School | teachers, facilities, communication with parents |
| 13 | University / academy | course content, instructors, platform issues |
| 14 | Gym | equipment, crowding, coaches |
| 15 | Delivery / shipping company | late deliveries, damaged items, couriers |
| 16 | Real estate | agents, property condition, follow-up |
| 17 | E-commerce store | product quality, shipping, returns |
| 18 | Mobile app | store reviews, bugs, feature requests |
| 19 | Call center / customer service | agent quality, resolution time |
| 20 | Mall / shopping center | parking, cleanliness, tenants |

The business type and categories are set when you register. The AI can **suggest categories** from a short business description, and the analysis prompt uses the business type to talk about the right things.

---

## How it works

```
 Customer                  Backend (FastAPI)                         Business
 ────────                  ─────────────────                         ────────
 QR / link  ──►  /f/{public_key}  (public form)
 API / CSV  ──►  POST /public/feedback, /feedback, /import/feedback
                         │
                         ▼
                 save feedback + ticket code
                         │  (background task)
                         ▼
              mask phones / emails  ──►  Gemini: analysis (JSON)
                         │                 category, sentiment, priority,
                         │                 summary, action, replies, aspects
                         ▼
                 store analysis ──► reply shown to customer + tracking page
                         │
                         ├──► Telegram: new message / urgent / spike alert
                         ├──► Problems: group complaints by root cause
                         ├──► Embeddings: index for "Ask your data"
                         └──► Weekly digest

                                                          Flutter dashboard
                                                          list · details · stats
                                                          problems · ask · tickets
```

1. A message arrives through the public form, the API or a CSV import.
2. It is saved immediately, so the customer gets a tracking code without waiting for the AI.
3. In the background, phone numbers and emails are masked, and the text is sent to Gemini with a prompt built from the business name, type and categories.
4. The structured answer is validated and saved. If the AI is busy, the message stays *pending* and a background loop retries it every few minutes.
5. Notifications, problem grouping and indexing run from the stored result.

---

## Tech stack

| Layer | Technology | Why |
|---|---|---|
| Mobile / web app | **Flutter**, **flutter_bloc (Cubit)**, **dio**, `shared_preferences`, `flutter_secure_storage`, `qr_flutter`, `equatable` | one codebase for Chrome and phones, clean state management |
| Localisation | `flutter_localizations` + a central strings file | Arabic and English, RTL / LTR automatically, no hard-coded text |
| API | **FastAPI** (Python 3.13) + **Uvicorn** | fast, typed, automatic docs at `/docs` |
| Database | **SQLAlchemy 2** on **SQLite** (set `DATABASE_URL` for PostgreSQL) | zero setup for development, swappable for production |
| Validation / settings | **Pydantic v2**, `pydantic-settings` | typed requests and `.env` configuration |
| Auth | **JWT** (PyJWT) + **bcrypt**, tenant **API keys**, public keys | dashboard users, server-to-server, and a write-only key for the public form |
| LLM | **Google Gemini** (`google-genai`) with fallback models | analysis, grouping, answers, FAQ, digest |
| Embeddings | **gemini-embedding-001** (768 dimensions) | semantic search for RAG |
| Notifications | **Telegram Bot API** | alerts and weekly digest |
| Packaging | **Docker** + docker compose | one command to run the backend |
| Tests | **pytest** + FastAPI `TestClient`, a stub-based logic suite, `flutter test`, `flutter analyze`, **GitHub Actions** | the logic and the API can be checked anywhere, with no network and no API key |

---

## How the AI parts work

### 1. Feedback analysis (LLM)
Each message goes to Gemini with the business name, business type, allowed categories, the message type and the text. The model must answer with **JSON only**: category, sentiment, sentiment score, priority, summary, suggested action, suggested reply, a short reply for the customer, aspects and mentioned brands. The reply rules are strict: never promise refunds, discounts or times, never blame staff, never give medical, legal or financial advice.

### 2. Reliability around the LLM
- A list of **fallback models** is tried in order (`GEMINI_FALLBACK_MODELS`).
- Each model gets **3 attempts** on temporary errors (429, 500, 503, 504) and on broken JSON.
- Timeouts are bounded, and a request waits only a few seconds before returning to the customer.
- Messages whose analysis failed stay **pending** and are retried by a background loop (`RETRY_PENDING_MINUTES`).
- A **daily AI budget** per business protects the quota.

### 3. Privacy and prompt-injection protection
- Phone numbers and emails are **masked** (`[phone]`, `[email]`) before any text leaves for the LLM.
- Customer text is treated as **data only**. Every prompt tells the model to ignore instructions inside it, and the text is sanitised and length-limited before it is placed in a prompt.

### 4. Recurring problems
Complaints and negative messages (the latest 80) are sent to Gemini, which groups the ones that describe the same root cause and names each group. Groups are ranked by priority and number of complaints, and each one links back to the real messages.

### 5. RAG: "Ask your data"
1. **Index**: each analysed feedback is turned into an embedding (`gemini-embedding-001`, 768 dimensions, normalised) and stored in the `feedback_embeddings` table. Indexing happens automatically for small batches and on demand through `POST /ask/index`.
2. **Retrieve**: the owner's question is embedded as a query, and the **top 8** most similar messages are found by cosine similarity.
3. **Generate**: Gemini gets the business overview numbers, the ranked problems and the retrieved messages, and must answer **only from that data**, in at most 6 sentences, citing message ids like `[12]`. If the data is not enough, it says so.

The same idea powers the **auto FAQ**: the most repeated topics become question and answer drafts.

### 6. Alerts and spike detection
For each new negative message the backend compares the last 24 hours with the daily average of the previous 7 days, per category and per branch. When the count crosses `max(SPIKE_MIN_COUNT, SPIKE_FACTOR × normal)` it sends **one** Telegram alert, so you are not spammed. Duplicates within `DEDUPE_MINUTES` are suppressed.

---

## Architecture

### Repository layout

```
vocai/
├── README.md                    # this file
├── .github/workflows/ci.yml     # CI: backend checks + Flutter analyze
├── docs/screenshots/            # images used in this README
├── lib/                         # Flutter app
├── test/                        # Flutter tests
└── backend/                     # FastAPI service
```

### Backend

```
backend/
├── main.py                 # app factory, CORS, routers, background retry loop
├── app/
│   ├── config.py           # all settings, read from .env
│   ├── constants.py        # languages, feedback types, statuses, limits
│   ├── models.py           # SQLAlchemy models
│   ├── schemas.py          # Pydantic request models
│   ├── serializers.py      # model -> JSON
│   ├── deps.py             # auth: JWT bearer / X-API-Key / X-Public-Key / admin
│   ├── limits.py           # rate limiting + daily quotas
│   ├── security.py         # bcrypt, JWT, key generation
│   ├── migrate.py          # lightweight migrations on startup
│   ├── routers/            # HTTP layer only
│   │   ├── auth.py  tenant.py  feedback.py  tickets.py  entities.py
│   │   ├── public.py  pages.py  track.py  digest.py  imports.py
│   │   └── problems.py  ask.py  admin.py
│   └── services/           # business logic
│       ├── analysis.py  gemini.py  embeddings.py  rag.py
│       ├── problems.py  alerts.py  notify.py  digest.py
│       ├── categories.py  privacy.py  pipeline.py  stats.py
│       └── feedback.py  account.py  pages.py
├── scripts/seed_demo.py    # five demo businesses with analysed feedback
├── tests/
│   ├── test_logic_stubbed.py   # pure logic, runs with stubs
│   └── test_api.py             # endpoints through TestClient (auth, tenant isolation, admin)
├── Dockerfile  docker-compose.yml  .dockerignore
└── requirements.txt  requirements-dev.txt
```

**Rule of thumb:** routers stay thin, logic lives in `services/`.

**Main tables:** `tenants`, `users`, `entities`, `user_entities`, `feedback`, `ticket_events`, `analysis`, `problems`, `problem_links`, `feedback_embeddings`.

### Flutter app

```
lib/
├── main.dart
├── app/                     # app widget, dependency injection (app_dependencies.dart)
├── core/
│   ├── theme/               # colors + theme (one place to change the look)
│   ├── network/             # ApiClient (dio) + endpoint constants
│   ├── storage/             # secure token storage
│   ├── l10n/                # Arabic / English strings
│   ├── models/  state/  utils/
│   └── widgets/             # shared widgets
└── features/                # one folder per feature
    ├── auth  home  feedback  problems  stats  ask
    ├── entities  team  connect  settings  shell
    └── each one: presentation/ (cubit + screens + widgets) and data/ (repository)
```

Rules I followed: no repeated code, shared colors and constants so one change updates the whole app, every screen talks to a repository (never to dio directly), and no hard-coded texts.

---

## Getting started

### Requirements
- Python 3.11+ (the Docker image uses 3.13)
- Flutter SDK
- A free Gemini API key from [Google AI Studio](https://aistudio.google.com/apikey)

### 1. Backend

```bash
cd backend
python -m venv venv
# Windows:  venv\Scripts\activate        macOS/Linux:  source venv/bin/activate
pip install -r requirements-dev.txt
cp .env.example .env        # Windows: copy .env.example .env
```

Open `.env` and fill:

```
GEMINI_API_KEY=your_key
JWT_SECRET=a_random_string_of_32_or_more_characters
ADMIN_KEY=another_long_random_string
```

Generate a secret:

```bash
python -c "import secrets;print(secrets.token_urlsafe(48))"
```

Run it:

```bash
uvicorn main:app --reload
```

Open **http://localhost:8000/docs** for the interactive API. Health check: `GET /health`.

Load demo businesses (a clinic, a clothing store, a hospital, a restaurant, an internet company):

```bash
python -m scripts.seed_demo
```

It prints each demo API key **once** and does not save them to disk, so copy what you need.

### 2. Backend with Docker

```bash
cd backend
cp .env.example .env
docker compose up --build
```

The database lives in a Docker volume, so it survives restarts.

### 3. Flutter app

```bash
flutter pub get
flutter run -d chrome        # or any connected phone / emulator
```

The default engine address is `http://localhost:8000`, and `http://10.0.2.2:8000` on the Android emulator. You can change it any time from the **Connect** tab, and the app remembers it.

Then **sign up** inside the app with an email and password, register your business (name, type, language), pick or generate categories, and you are in.

### 4. Tests

```bash
cd backend
python tests/test_logic_stubbed.py      # pure logic, with stubs
python -m pytest tests/test_api.py -q   # endpoints through TestClient
```

```bash
flutter analyze
flutter test
```

None of them needs an API key. The backend logic tests and `flutter analyze` run on every push through GitHub Actions (`.github/workflows/ci.yml`).

---

## Test it from a real phone

The QR code and the public form must open on a phone, but `localhost` on a phone means *the phone itself*. This is the number one reason the QR "does not work". The QR is built from the **Connection** field in the Connect tab, so that field must hold an address the phone can reach.

The quickest way, with no account and no router changes, is a Cloudflare quick tunnel.

**Windows (PowerShell)**

```powershell
# download once, into the project folder
Invoke-WebRequest -Uri "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe" -OutFile "cloudflared.exe"

# keep the backend running in another terminal, then:
.\cloudflared.exe tunnel --url http://localhost:8000
```

**macOS / Linux**

```bash
cloudflared tunnel --url http://localhost:8000
```

Then:

1. Copy the `https://something.trycloudflare.com` address it prints.
2. In the app, open **Connect**, replace `http://localhost:8000` with that address (no trailing `/`), and press **Save and test connection**.
3. The QR code and the link under it now point to the tunnel. Scan it with the phone, or open the link in any browser.

Things to know:
- The address **changes every time** you restart the tunnel, so paste the new one.
- Keep the tunnel terminal open while testing.
- Do not commit `cloudflared.exe` to Git.
- For a permanent address, deploy the backend to a server.

---

## Connecting your own system

You do not have to use the Flutter app. Any system (hospital software, a POS, a website, a CRM) can send feedback to the backend.

| Method | How |
|---|---|
| **Public link / QR** | `https://YOUR-HOST/f/{public_key}`. Print the QR per branch. Write-only, safe to share. |
| **Website form** | `POST /public/feedback` with header `X-Public-Key`. |
| **Server to server** | `POST /feedback` with header `X-API-Key: voc_...`. |
| **CSV import** | `POST /import/feedback`. Columns are matched by name in English or Arabic: `text`, `type`, `rating`, `entity` / `branch` / `product`, `customer_name`, `customer_phone`. Up to 200 rows per file. |
| **Per branch / doctor / product** | Create entities, and each one gets its own link and QR. |

Example (server to server):

```bash
curl -X POST http://localhost:8000/feedback \
  -H "X-API-Key: voc_your_key" \
  -H "Content-Type: application/json" \
  -d '{"text":"Waited 90 minutes and nobody apologised","type":"complaint"}'
```

**Telegram alerts**
1. Create a bot with `@BotFather` and put the token in `TELEGRAM_BOT_TOKEN`.
2. Send a message to your bot and find your chat id.
3. Save it on the business with `PATCH /tenant` (`telegram_chat_id`). An empty value disconnects it.

**Weekly digest**
- On demand: `POST /digest/send` (or the *Send weekly report* button in the app).
- Scheduled: call `POST /cron/weekly-digest` with the header `X-Cron-Key` from any cron service. Set `CRON_KEY` in `.env`.

**Ideas for plugging it into other systems:** a hospital information system sending post-visit surveys, a POS printing a QR on every receipt, a WhatsApp bot forwarding messages to the API, a script importing Google or app-store reviews as CSV.

---

## Configuration

Everything is read from `backend/.env`. Never commit that file.

| Variable | Default | Meaning |
|---|---|---|
| `GEMINI_API_KEY` | none | Google AI Studio key (required for analysis) |
| `GEMINI_MODEL` | `gemini-2.5-flash` | main model |
| `GEMINI_FALLBACK_MODELS` | `gemini-3.1-flash-lite,gemini-2.5-flash-lite` | tried in order when the main one fails |
| `GEMINI_TIMEOUT_SECONDS` | `20` | per-request timeout |
| `JWT_SECRET` | none | **required**, 32+ random characters |
| `JWT_DAYS` | `7` | login validity |
| `ADMIN_KEY` | none | protects `/admin/*` |
| `CORS_ORIGINS` | `http://localhost:3000,http://localhost:8080` | allowed browser origins, comma-separated. Add the address of your frontend (use `*` only for quick local tests) |
| `DATABASE_URL` | `sqlite:///./voc.db` | any SQLAlchemy URL, e.g. PostgreSQL |
| `DAILY_ANALYSIS_LIMIT` | `200` | max feedback per business per day |
| `AI_DAILY_CALLS` | `300` | max AI calls per business per day |
| `PUBLIC_RATE_PER_MIN` / `PUBLIC_RATE_PER_HOUR` | `8` / `60` | public form rate limits |
| `PUBLIC_ANALYSIS_WAIT_SECONDS` | `8` | how long the public form waits for the AI |
| `API_ANALYSIS_WAIT_SECONDS` | `25` | same, for the API |
| `RETRY_PENDING_MINUTES` | `5` | retry pending analyses (0 = off) |
| `TELEGRAM_BOT_TOKEN` | none | optional alerts and digest |
| `TELEGRAM_CHAT_ID` | none | owner chat id (testing only) |
| `TELEGRAM_FALLBACK_TO_OWNER` | `false` | send tenants' alerts to the owner chat. **Leave off in production.** |
| `CRON_KEY` | none | protects `/cron/weekly-digest` |
| `SPIKE_MIN_COUNT` / `SPIKE_FACTOR` | `3` / `2.0` | spike alert thresholds |
| `DEDUPE_MINUTES` | `10` | suppress duplicate alerts |
| `EMBEDDING_MODEL` / `EMBEDDING_DIM` | `gemini-embedding-001` / `768` | RAG embeddings |
| `TIMEZONE` | `Africa/Cairo` | day boundaries for daily limits |
| `TRUSTED_PROXY_HOPS` | `0` | set to 1 when behind one reverse proxy |

---

## API overview

Full interactive documentation is at `/docs` while the server runs. Authentication is `Authorization: Bearer <jwt>` for dashboard users, `X-API-Key` for servers, `X-Public-Key` for the public form, `X-Admin-Key` for admin and `X-Cron-Key` for cron.

| Area | Endpoints |
|---|---|
| Auth | `POST /auth/signup`, `POST /auth/login`, `GET /auth/me`, `POST /auth/change-password`, `POST /auth/delete-account` |
| Business | `GET/PATCH /tenant`, `POST /tenant/suggest-categories`, `POST /tenant/rotate-public-key`, `POST /tenant/rotate-api-key` |
| Feedback | `POST/GET /feedback`, `PATCH/DELETE /feedback/{id}`, `POST /feedback/{id}/reanalyze`, `POST /feedback/reanalyze-pending`, `GET /stats` |
| Tickets | `GET /feedback/{id}` (with timeline), `POST /feedback/{id}/events` |
| Entities | `GET/POST /entities`, `PATCH /entities/{id}` |
| Problems | `GET /problems`, `POST /problems/rebuild`, `GET /problems/{id}/feedback` |
| Ask (RAG) | `GET /ask/status`, `POST /ask/index`, `POST /ask`, `POST /faq` |
| Public | `GET /f/{public_key}` (form page), `GET /public/tenant-info`, `POST /public/feedback`, `GET /public/track/{code}`, `GET /t/{code}` (tracking page) |
| Digest | `POST /digest/send`, `POST /cron/weekly-digest` |
| Import | `POST /import/feedback` |
| Admin | `GET /admin/tenants`, `PATCH /admin/tenants/{id}/active` |
| System | `GET /health` |

---

## Extending the project

**Add an endpoint**
1. Create `backend/app/routers/my_feature.py` with `router = APIRouter(tags=["my_feature"])`.
2. Put the logic in `backend/app/services/my_feature.py`.
3. Import the module in `main.py` and add it to the router list.

**Change what the AI says or extracts**
Edit the prompts in `app/services/analysis.py` (analysis), `problems.py` (grouping), `rag.py` (ask and FAQ) and `categories.py` (category suggestions). Models and retries live in `app/services/gemini.py`.

**Use another model or provider**
Everything goes through `generate_json()` in `services/gemini.py` and `embed_texts()` in `services/embeddings.py`. Replace those two functions and the rest keeps working.

**Use PostgreSQL**
Set `DATABASE_URL`, for example `postgresql+psycopg://user:pass@host/db`, and install the driver.

**Add a Flutter feature**
1. Create `lib/features/my_feature/` with `data/my_feature_repository.dart` and `presentation/` (cubit, screens, widgets). Shared models go in `core/models/`.
2. Add the endpoint to `core/network/api_endpoints.dart`.
3. Create the repository in `app/app_dependencies.dart` and expose it with a `RepositoryProvider` in `app/app.dart`.
4. Add every text to the matching file in `core/l10n/strings/` in both languages.

**Change the look**
Colors live in `core/theme/app_colors.dart` and the theme in `core/theme/app_theme.dart`. Change them once and the whole app follows.

**Add a language**
Add it to the strings file in Flutter, to `constants.py` (`Language`) and the prompt language mapping in the backend, and to the public page texts.

---

## Security and limits

- Every query is scoped by `tenant_id`, so a business can never read another one's data.
- Passwords are hashed with **bcrypt**. Logins use short-lived **JWT**.
- The public form uses a **write-only public key**. It can be rotated from the app without touching the API key.
- **Rate limits** on signup, login, public form, tracking, import, digest and key rotation.
- **Daily quotas** per business for feedback and for AI calls.
- Phone numbers and emails are **masked before reaching the LLM**.
- Prompts treat customer text as **data**, with sanitising and length limits against prompt injection.
- The login token is kept in the platform's secure storage (Keychain / Keystore) through `flutter_secure_storage`.
- The Docker image runs as a non-root user, and `.dockerignore` keeps `.env`, databases and demo keys out of the image.
- The tracking page exposes only what the business marks as *visible to customer*.
- On startup the server warns about a short `JWT_SECRET`, a missing Gemini key, `CORS_ORIGINS=*` and `TELEGRAM_FALLBACK_TO_OWNER`.

**Before going to production:** use a strong `JWT_SECRET` and `ADMIN_KEY`, set `CORS_ORIGINS` to your real frontend address, keep `TELEGRAM_FALLBACK_TO_OWNER` off, put the API behind HTTPS and set `TRUSTED_PROXY_HOPS`. **Never commit `.env`, `*.db` or `demo_keys.json`** (they are already in `.gitignore`). If a key ever leaks, revoke it in Google AI Studio and create a new one.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| The QR opens `localhost` and fails on the phone | Put a tunnel or server address in **Connect → Connection** and save. See [Test it from a real phone](#test-it-from-a-real-phone). |
| `cloudflared` is not recognised in PowerShell | Run it as `.\cloudflared.exe` from the folder where you downloaded it. |
| The browser blocks requests from Flutter web (CORS error) | Add the address shown in the browser, for example `http://localhost:5000`, to `CORS_ORIGINS` in `backend/.env` and restart the server. |
| `JWT_SECRET is missing` on startup | Fill `JWT_SECRET` in `backend/.env` (32+ characters). |
| Feedback stays *pending* | Check `GEMINI_API_KEY`. If the model is overloaded the retry loop will finish it, or press **Re-analyze**. |
| `429 daily AI limit reached` | Raise `AI_DAILY_CALLS` or `DAILY_ANALYSIS_LIMIT`. |
| Phone cannot reach the backend on the same Wi-Fi | Run uvicorn with `--host 0.0.0.0` and allow it in the firewall, or use the tunnel. |
| Android emulator cannot reach the server | Use `http://10.0.2.2:8000`. |
| Pasting Python into PowerShell breaks indentation | Save it as a `.py` file or use a here-string instead of pasting. |

---

## Author and license

Built by **Ahmed Osama Elshakoushy** ([@ahmedosamamohame](https://github.com/ahmedosamamohame)).

Released under the **MIT License**. See [`LICENSE`](LICENSE).

Contributions and ideas are welcome: open an issue, or send a pull request that keeps the same rules (thin routers, logic in services, no repeated code, no hard-coded texts).
