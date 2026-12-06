# 17 — Reliability, Observability & Deployment

## 1. Failure modes (first-principles: retries, timeouts, breakers, degraded mode)

| Component | Failure | Detection | Mitigation | Degraded mode |
|---|---|---|---|---|
| Local STT | Low confidence / crash | conf < τ; exception | Retry once, then keypad | Touch-only entry |
| Local SLM | OOM, slow load (> 8 s) | load timer, OOM handler | Disable for session | Rules grammar only |
| Device storage full | Write fails | SQLite error | Warn early at < 200 MB free; prune model caches | Block new voice capture, keep keypad |
| Sync | Network flaps | HTTP errors | Exponential backoff + jitter, max 5 min | Local-only, queue grows |
| Sync poison op | Repeated non-stale rejection | attempts ≥ 5 | Move to rejected list (L14) | Others continue |
| Server | 5xx / down | health checks | Platform auto-restart; phones keep working | Dashboard stale banner |
| Cloud LLM | Timeout / 5xx / rate limit | 8 s timeout; status | 1 retry w/ jitter; circuit breaker (5 fails/60 s → open 2 min); fallback to second Groq model | Local result or ask user |
| Cloud budget exhausted | Daily cap | budget counter | Disable cloud AI for group till midnight | Local only |
| UPI handoff | App blocks intent / returns no status | intent result | Offer QR or "mark paid + UTR"; idempotent per Pay tap | Payment stays "Pending" until confirmed |
| Ledger mismatch | hash differ | verify step | Block release, alert | Leader sees "Recheck needed" |

Server worker model: async FastAPI; outbound calls via `httpx.AsyncClient` with explicit timeouts; no unbounded queues. Daily monitor job: Render free instances sleep, so an in-process scheduler is unreliable → a **GitHub Actions scheduled workflow** (free) calls `POST /v1/jobs/daily-monitor` with a secret; phones also run their own local monitor. Separate worker at 10×.

## 2. Observability

### 2.1 Signals
**Device (opt-in metrics, batched on sync):**
- `voice.tap_to_readback_ms` (P50/P95/P99), `stt.confidence`, `stt.engine`, `nlu.tier_used` (rules/slm/cloud), `nlu.correction_rate` (user edited after read-back), `slm.load_ms`, `slm.oom_count`
- `sync.queue_depth`, `sync.oldest_unsynced_age_s`, `sync.last_success_at`
- crash-free sessions (Sentry)

**Server:**
- RED per route: rate, errors, duration P50/P95/P99
- `sync.ops_applied_total{result}`, `sync.stale_rejections_total`
- `ledger.mismatch_total` (**alert on any**), `ledger.verify_latency_ms`
- `ai.calls_total{provider,kind,result}`, `ai.latency_ms`, `ai.cost_paise_total`, `ai.fallback_total`, `ai.breaker_open`
- `payout.release_total{result}`, `payout.txn_fail_total`
- DB: connections, P95 query time, disk %

### 2.2 Logs & traces
Structured JSON: `ts, level, request_id, group_id, device_id, route, op_id, latency_ms, code`. No transcripts or names. Trace id propagated from app (`X-Request-Id`) through server to provider calls.

### 2.3 Alerts (pilot)
| Alert | Condition |
|---|---|
| Ledger mismatch | any in 5 min |
| Sync error rate | > 5% of ops rejected (non-stale) over 15 min |
| API P99 | > 2 s for 10 min (excl. AI routes) |
| AI breaker open | > 10 min |
| Device not synced | leader's device > 3 days (shown in-app, not paging) |

### 2.4 Dashboards
1) Voice quality (latency percentiles, tier mix, correction rate) — this is also a **pitch slide**. 2) Sync health. 3) AI cost & fallback. 4) Money integrity (verifications, mismatches, releases).

## 3. Deployment

| Piece | Where | How |
|---|---|---|
| API | **Render free web service** (Docker, Singapore) — sleeps when idle; warm it before demos | `main` → CI green → auto deploy; one instance |
| Postgres | **Neon free** (1 GB, scale-to-zero) | Short restore window on free → nightly `pg_dump` via GitHub Actions to a private artifact |
| Web | **Flutter Web on Cloudflare Pages** (or Firebase Hosting free) | Build in GitHub Actions, deploy static `build/web` |
| APK | GitHub Releases / Firebase App Distribution | Signed release build; demo phones side-loaded |
| Models | GitHub Releases / Hugging Face mirror + sha256 | Downloaded by app; also on SD card for demo |

### Release & rollback
- DB migrations with Alembic: **expand → migrate → contract**; never drop a column in the same release that stops using it.
- API backward compatible for 2 app versions (`app_version` sent on sync; server rejects too-old with a clear upgrade message).
- Rollback: redeploy previous image; migrations are forward-compatible.
- Feature flags (server settings table): `cloud_ai_enabled`, `lyzr_enabled` (default off), `payout_release_enabled`.

### Backups & DR
Daily logical backup to object storage (encrypted), 14-day retention. Phones are an additional partial replica. RPO 24 h (server) / 0 for local unsynced; RTO 2 h.

## 4. Cost controls
- Per-group daily AI budget (`AI_DAILY_BUDGET_PAISE`, default ₹5/day pilot).
- Local-first means typical day = **0 cloud calls**.
- Cache TTS audio for fixed phrases (prompts, earcons) — bundled in APK.

## 5. Demo-day resilience
- Two phones with everything pre-downloaded + a **recorded backup video** of the full loop.
- Local hotspot as network; demo works with *no* venue Wi-Fi.
- Seed script resets demo data in one command.

> The core tradeoff is: we keep operations minimal (one instance, one DB, in-process jobs) and push resilience to the phone, accepting a single server point of failure because the core loop never depends on it.
