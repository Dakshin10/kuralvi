# 08 — Tech Stack (final)

**Decisions locked (2 Dec 2026):** Flutter for every frontend (Android app + web dashboard) · Python (FastAPI) backend · **Groq** as the only cloud LLM and cloud STT · free-tier services everywhere (`22`).

## 1. At a glance

### Frontend — Flutter (one Dart workspace, see `24`)
| Concern | Choice | Why |
|---|---|---|
| Framework | **Flutter 3.x stable, Dart 3** (Android app + **Flutter Web** dashboard) | One language; shared domain engine, design system and API client across mobile and web |
| Monorepo | **Dart pub workspaces** (+ `melos` scripts optional) | Shared packages without publishing |
| State | **Riverpod 2** (`riverpod_generator`) | Testable, no BuildContext coupling |
| Routing | **go_router** | Declarative routes + deep links (`11`) |
| Models / JSON | **freezed + json_serializable** | Immutable models, generated JSON |
| HTTP | **dio** (+ retry interceptor) | Interceptors for auth, request id, retries |
| Local DB (mobile) | **Drift (SQLite)** + **sqlcipher_flutter_libs** | Typed SQL, migrations, streams; encrypted |
| Background | **workmanager** | Sync + daily monitor survive app kill |
| Secure storage | **flutter_secure_storage** | JWT/refresh, DB key (Android Keystore) |
| Local STT | **sherpa_onnx** + IndicConformer-ta int8 | Offline Tamil ASR (`06`) |
| Local SLM | **flutter_gemma** (MediaPipe / LiteRT-LM) + Gemma 3 1B int4 | Offline extraction on 4–6 GB phones |
| Local TTS | **flutter_tts** → Android Tamil voice | Free, offline, zero size |
| Audio capture | **record** (16 kHz mono PCM) + VAD in Dart | Feeds sherpa-onnx |
| Push | **firebase_messaging** (FCM) | Free push for "new task / approval needed" |
| Connectivity | **connectivity_plus** | Trigger sync |
| Charts (web + mobile) | **fl_chart** | Dual-axis trend, stacked area/bars, progress |
| UPI handoff | **url_launcher** / **android_intent_plus** (app: `upi://pay` intent + result) · **qr_flutter** (web QR) | Real payment in the leader's own UPI app; no PSP needed |
| Receipts & reports | **pdf + printing** (client) · WeasyPrint (server) | Receipt / report PDFs |
| Tables (web) | **data_table_2** | Sticky headers, sorting |
| i18n | **flutter_localizations + intl (ARB: ta, en)** | Tamil-first |
| Fonts | **google_fonts** (bundled offline: Noto Sans Tamil, Baloo Thambi 2) | Works without network |
| Errors | **sentry_flutter** | Crash + perf (free tier) |
| Tests | **flutter_test, mocktail, glados** (property tests), **integration_test** | Tests-first domain |
| Lint | **very_good_analysis** | Strict lints |

### Backend — Python
| Concern | Choice | Why |
|---|---|---|
| Runtime | **Python 3.12** | Stable, fast enough |
| Package manager | **uv** | Fast installs, lockfile, reproducible Docker builds |
| Web framework | **FastAPI** (+ Uvicorn) | Async, Pydantic v2 validation, OpenAPI for free |
| DB access | **SQLAlchemy 2 (async) + asyncpg** | Explicit transactions for money |
| Migrations | **Alembic** | Expand → migrate → contract |
| Validation / settings | **Pydantic v2 + pydantic-settings** | One schema source; env config |
| Auth | **PyJWT** + **argon2-cffi** | No external auth dependency |
| Cloud LLM | **`groq` official Python SDK** (OpenAI-compatible) | Free tier, fast; see `23` |
| Agent (web chat) | **LangGraph + langchain-groq** | Explicit graph, read-only tools |
| HTTP client | **httpx** (timeouts) | Outbound calls (sandbox SMS/UPI) |
| Rate limiting | **slowapi** (in-memory) | Per-group limits; no Redis needed at this scale |
| Logging | **structlog** (JSON) | Structured, PII-free logs |
| Metrics | **prometheus-fastapi-instrumentator** | `/metrics` RED metrics |
| Errors | **sentry-sdk** | Free tier |
| PDF reports | **WeasyPrint** (or ReportLab) | Order summary PDF |
| Tests | **pytest, pytest-asyncio, hypothesis, httpx.AsyncClient** | Golden fixtures + property tests |
| Lint/format/types | **ruff + mypy** | Fast, strict |

### Data, infra & services (all free tier — details and limits in `22`)
| Concern | Choice |
|---|---|
| Postgres | **Neon Free** |
| API hosting | **Render Free web service** (Docker) |
| Web hosting | **Cloudflare Pages** (Flutter Web static build) |
| Push | **Firebase Cloud Messaging** |
| Cron jobs | **GitHub Actions scheduled workflows** |
| CI | **GitHub Actions** |
| Errors | **Sentry Developer (free)** |
| Uptime | **UptimeRobot / Better Stack free** |
| Model files | **GitHub Releases / Hugging Face Hub** (public mirrors) |
| Cloud AI | **Groq Free** (LLM + Whisper STT) |

## 2. Justification blocks (first-principles format)

**Tool: Flutter Web for the dashboard (instead of a JS framework)**
- Problem: leaders/café operators need a desktop view of orders, ledger, approvals.
- Constraint: 4-person team, 13 days; the ledger/forecast logic must match the phone exactly.
- Design choice: Flutter Web app in the same workspace, importing `kuralvi_domain` (same Dart code as the phone) and `kuralvi_ui`.
- Tradeoff: larger first load (~2–3 MB), weaker SEO (irrelevant for a logged-in dashboard).
- Failure mode: slow first paint on weak café internet.
- Observability signal: web first-contentful-paint in Sentry; use the CanvasKit/skwasm renderer only if HTML text rendering of Tamil looks wrong (test both).

**Tool: SQLite (Drift) on device** — Problem: offline progress. Constraint: availability. Choice: local relational store + op-log in one transaction. Tradeoff: schema on two sides. Failure: lost phone loses unsynced ops. Signal: `oldest_unsynced_op_age`.

**Tool: Neon Postgres (single DB)** — Problem: shared group state + money. Constraint: consistency. Choice: one Postgres, `group_id` tenancy. Tradeoff: free tier scales to zero → ~0.5–1 s cold start on first query after idle. Failure: DB asleep during demo → warm-up step. Signal: p95 query latency, connection errors.

**Tool: Render free web service** — Problem: host the API at $0. Constraint: cost. Choice: one Docker service. Tradeoff: instance sleeps when idle; first request after sleep is slow. Failure: cold start during judging → warm 5 min before, and the phone loop never depends on it. Signal: `/healthz` uptime monitor, response time.

**Tool: Groq** — Problem: harder utterances, explanations, web chat. Constraint: cost $0, latency. Choice: Groq free tier, two models for fallback, strict budget. Tradeoff: rate limits (per model, per org); Whisper weaker on Tamil than Indic models. Failure: 429 → fallback model → local result/ask user. Signal: `ai.calls_total{result="rate_limited"}`, fallback rate.

**Tool: GitHub Actions cron** — Problem: daily monitor + backups while the free server sleeps. Constraint: free instance sleeps. Choice: scheduled workflow calls a secret-protected job endpoint and runs `pg_dump`. Tradeoff: schedule can drift a few minutes. Failure: workflow disabled after 60 days repo inactivity. Signal: workflow run status email.

## 3. Deliberately NOT used
| Not used | Why | Add when |
|---|---|---|
| Redis / Celery | No hot-read or heavy job constraint; free tiers add moving parts | Jobs exceed request budget at 10× |
| Kafka | No multiple replay consumers | SRLM MIS + lenders + LokOS consume events |
| Microservices / Kubernetes | One team, one deploy | Separate teams / compliance boundary |
| Firebase as primary DB | Weak relational guarantees for ledger | — |
| Supabase as DB | Free projects pause after a week idle (risk over a 4-week hackathon) | — |
| Gemini / Sarvam / other LLM vendors | Decision: Groq only | Groq limits block pilot |
| Vector DB / RAG | No document corpus in MVP | Learning corner / scheme Q&A |

## 4. Environment variables (server)
`DATABASE_URL` (Neon, pooled) · `JWT_SECRET` · `GROQ_API_KEY` · `GROQ_MODEL_PRIMARY` · `GROQ_MODEL_FALLBACK` · `GROQ_STT_MODEL=whisper-large-v3-turbo` · `AI_DAILY_REQUEST_BUDGET_PER_GROUP=200` · `JOB_SECRET` · `OTP_MODE=simulated` · `UPI_MODE=simulated` · `FCM_SERVICE_ACCOUNT_JSON` · `SENTRY_DSN` · `CORS_ORIGINS` · `LYZR_ENABLED=false` · `LYZR_API_KEY` (optional).

**The Groq key lives only on the server.** The app never contains it; phones call our API, which calls Groq.
