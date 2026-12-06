# 05 — API Specification

**Protocol:** HTTPS + JSON, REST, versioned under `/v1`. **Auth:** bearer JWT (device-bound) for app; JWT + httpOnly cookie for web. **Tenant:** every token carries `group_id`; server filters every query by it.

## 1. Conventions
- IDs: UUIDv7 strings. Money: integer `*_paise`. Dates: `YYYY-MM-DD` (IST); timestamps ISO-8601 UTC.
- Pagination: `?limit=50&cursor=<opaque>` → `{ items, next_cursor }`.
- Writes from the app go through **sync** (op-log), not resource-specific POSTs. Direct POSTs exist only for web dashboard actions and server-only actions (payout).
- Timeouts: server → LLM 8 s, → STT 10 s, → UPI sandbox 10 s. Client → server 15 s.
- Rate limits (per group): sync 60 req/min; AI 30 req/min and a daily paise budget; auth 5 OTP/hour/phone.
- Header `Idempotency-Key` required on every non-sync POST.

## 2. Error shape
```json
{ "error": { "code": "STALE_VERSION", "message": "Order was changed on another phone.",
  "message_ta": "இந்த ஆர்டர் வேறு போனில் மாற்றப்பட்டது.", "details": { "entity_id": "...", "current_version": 7 },
  "retryable": false, "request_id": "req_01J..." } }
```
Codes: `VALIDATION` 422 · `UNAUTHENTICATED` 401 · `FORBIDDEN` 403 · `NOT_FOUND` 404 · `STALE_VERSION` 409 · `DUPLICATE` 200 (idempotent replay) · `QUORUM_NOT_MET` 409 · `LEDGER_MISMATCH` 409 · `RATE_LIMITED` 429 · `UPSTREAM_TIMEOUT` 504 · `INTERNAL` 500.

## 3. Endpoint map

```
# Auth
POST   /v1/auth/otp/request          → send OTP (SIMULATED in demo: fixed code shown in dev banner)   Auth: N
POST   /v1/auth/otp/verify           → JWT for device+profile                                          Auth: N
POST   /v1/auth/refresh              → rotate tokens                                                   Auth: Y
POST   /v1/devices/register          → register device, profiles on this phone                         Auth: Y

# Group bootstrap
POST   /v1/groups                    → create group (leader)                                           Auth: Y
GET    /v1/groups/me                 → group + settings + members                                      Auth: Y

# Sync (the main write path for the app)
POST   /v1/sync/push                 → apply batch of ops (idempotent)                                 Auth: Y
GET    /v1/sync/pull?cursor=&limit=  → ops/entities changed since cursor                               Auth: Y

# AI (only when online + consent)
POST   /v1/ai/extract                → utterance text → intent+slots (JSON schema)                     Auth: Y
POST   /v1/ai/explain                → ledger line / proposal → plain Tamil/English paraphrase         Auth: Y
POST   /v1/ai/chat                   → coordinator chat (web) with read-only tools                     Auth: Y
POST   /v1/speech/stt                → audio → text (cloud fallback)                                   Auth: Y
POST   /v1/speech/tts                → text → audio (cloud voice)                                      Auth: Y

# Ledger & payout (server-authoritative)
GET    /v1/orders/{id}/ledger        → ledger + lines + verified flag                                  Auth: Y
POST   /v1/ledgers/{id}/verify       → recompute server-side, compare hashes                           Auth: Y (leader)
POST   /v1/ledgers/{id}/approve      → record leader / approver approval (PIN step-up)                 Auth: Y
GET    /v1/ledgers/{id}/payable      → quorum status + per-member owed / paid / pending                Auth: Y
POST   /v1/payments/upi-request      → build upi:// URI + QR payload for member (amount ≤ pending)     Auth: Y (leader/approver)
POST   /v1/payments                  → record a member payment (full/partial, method, txn_ref)         Auth: Y (leader/approver)
GET    /v1/payments?order=&member=&status=&from=&to=  → transaction ledger                           Auth: Y
GET    /v1/payments/{id}/receipt.pdf → receipt                                                         Auth: Y

# Clients, buyers, products
GET/POST/PATCH /v1/clients[/{id}]    → client directory                                               Auth: Y
GET/POST       /v1/products          → product templates (default BOM, image)                        Auth: Y
POST   /v1/orders/{id}/buyer-payments → record buyer advance/balance                                  Auth: Y (leader)
POST   /v1/orders/{id}/deliver       → mark delivered                                                 Auth: Y (leader)

# Analytics, search, chat
GET    /v1/analytics/summary?from=&to=        → KPIs with deltas                                      Auth: Y
GET    /v1/analytics/revenue?from=&to=&by=product|client                                             Auth: Y
GET    /v1/analytics/production?from=&to=&by=member (weekly)                                         Auth: Y
GET    /v1/analytics/contributions?from=&to=  → leader/approver only                                Auth: Y
GET    /v1/analytics/fulfilment?from=&to=     → on-time rate, cycle time                              Auth: Y
POST   /v1/reports                            → generate PDF/CSV (async, returns link)               Auth: Y
GET    /v1/search?q=                          → orders, clients, members, transactions                Auth: Y
GET/POST /v1/chat/channels/{id}/messages?since=  → chat (web; app uses sync)                         Auth: Y
GET/POST /v1/goals                            → monthly unit goal                                     Auth: Y

# Dashboard read models (web)
GET    /v1/dashboard/summary         → KPIs: active orders, progress %, month earnings, pending payouts Auth: Y
GET    /v1/orders?status=            → list                                                            Auth: Y
GET    /v1/orders/{id}               → detail + allocation + progress + forecast                       Auth: Y
GET    /v1/members                   → list with capacity, current load                                Auth: Y
GET    /v1/members/{id}              → profile, history (role-restricted)                              Auth: Y
GET    /v1/audit?entity=&from=&to=   → audit log                                                       Auth: Y (leader/approver)
POST   /v1/announcements             → create (web)                                                    Auth: Y (leader)
GET    /v1/reports/order/{id}.pdf    → order summary PDF                                               Auth: Y

# Ops
GET    /healthz  /readyz  /metrics (Prometheus, internal)
```

## 4. Key contracts

### 4.1 `POST /v1/sync/push`
Request:
```json
{ "device_id": "dev_01J...", "app_version": "0.4.0",
  "ops": [
    { "op_id": "0193a6c2-...", "profile_id": "mem_meena", "entity": "progress_entry",
      "entity_id": "0193a6c2-...", "op_type": "create", "base_version": 0,
      "payload": { "order_id": "ord_1", "member_id": "mem_meena", "work_date": "2026-12-09",
                   "units": 30, "channel": "voice", "transcript": "இன்று 30 பைகள் முடித்தேன்",
                   "stt_confidence": 0.91 },
      "created_at": "2026-12-09T13:05:11Z" } ] }
```
Response (per-op results, same order):
```json
{ "results": [ { "op_id": "0193a6c2-...", "status": "applied", "server_seq": 1042, "new_version": 1 } ],
  "server_time": "2026-12-09T13:20:02Z" }
```
`status ∈ applied | duplicate | rejected(code)`. Batch max 200 ops / 512 KB. Partial success allowed (each op independent).

### 4.2 `GET /v1/sync/pull`
```json
{ "changes": [ { "server_seq": 1043, "entity": "allocation_line", "entity_id": "...", "version": 2,
                 "data": { "...": "..." }, "deleted": false } ],
  "next_cursor": "1043", "has_more": false }
```

### 4.3 `POST /v1/ai/extract`
Request:
```json
{ "utterance": "ஐநூறு பை ஆர்டர் இருபது நாள்ல வேணும் ஒரு பைக்கு நூறு ரூபா",
  "lang_hint": "ta", "expected_intents": ["create_order"], "context": { "screen": "L02" } }
```
Response (validated against JSON schema before returning):
```json
{ "intent": "create_order", "confidence": 0.93,
  "slots": { "product": "bag", "quantity": 500, "deadline_days": 20, "price_per_unit_paise": 10000 },
  "missing": [], "provider": "groq:<model>", "latency_ms": 820 }
```
Never returns amounts it computed — only values present in the utterance.

### 4.4 `POST /v1/payments/upi-request` and `POST /v1/payments`
Preconditions (server, one transaction): ledger `verified`, no open disputes, window closed, quorum met (`03` §6.6), `amount ≤ pending(member)`.
`upi-request` response:
```json
{ "upi_uri": "upi://pay?pa=lakshmi789@upi&pn=Lakshmi&am=4900.00&cu=INR&tn=Kuralvi%20ORD-0108",
  "qr_png_base64": "...", "amount_paise": 490000, "member_id": "mem_lakshmi",
  "note": "Payment happens in your UPI app. Kuralvi only records it." }
```
`POST /v1/payments` (Idempotency-Key required):
```json
{ "ledger_id": "led_0108", "member_id": "mem_lakshmi", "amount_paise": 490000, "kind": "full",
  "method": "upi_intent", "upi_app": "gpay", "txn_ref": "UPI784512309876", "intent_status": "SUCCESS" }
```
Errors: `QUORUM_NOT_MET` (`details.missing = ["approver", "member_acks: 6/8"]`), `LEDGER_MISMATCH`, `OVERPAYMENT`.

### 4.5 `POST /v1/ai/chat` (web coordinator — LangGraph + Groq; Lyzr optional)
Read-only tools exposed to the cloud agent: `get_order_status`, `get_member_progress`, `get_month_earnings`, `draft_announcement` (draft only), `suggest_plan_to_meet_deadline` (returns a *proposal* the leader must approve in the app). The chat agent cannot write or release money.

## 5. Validation rules (boundary)
- `quantity` 1–100,000; `deadline` ≥ today; `units` per entry 1–1,000; `rate_paise` 1–10,000,000.
- Text fields ≤ 500 chars; transcripts ≤ 2,000 chars.
- Audio upload ≤ 30 s, 16 kHz mono, ≤ 1 MB.
- Profile must belong to `group_id` in token; members may only create progress for themselves unless role=operator with consent record.
