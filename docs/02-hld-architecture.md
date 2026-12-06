# 02 — High-Level Design (HLD)

Method: first-principles order — product reality → load reality → constraint diagnosis → simplest architecture → justify every component.

## A. Product reality

| Question | Answer |
|---|---|
| Who uses it? | Leader (daily), members (daily, 30 s sessions), second approver (per payout), café operator (occasional) |
| Critical action | Report progress; approve allocation; approve payout |
| Must feel instant | Tap-to-speak read-back; saving progress; seeing "my earnings" |
| Can be delayed | Sync to cloud, announcements delivery, dashboard refresh, cloud explanations |
| **Must never be wrong** | Payout amounts; who approved what; a member's unit count |

## B. Load reality
Tiny write volume (see `01` §6). Read/write ≈ 3:1. Fan-out: one allocation approval → ~15 member notifications. The expensive operations are **on-device inference** (CPU/RAM bound) and **cloud LLM calls** (cost/latency bound), not database load.

## C. Constraint diagnosis

> **The first constraint to dominate is the phone, not the server**: CPU, RAM and storage on a 4 GB Android, followed by **network availability** (not bandwidth). Second: **human trust** (correctness + approvals). Database, queue and cache constraints do not appear until ~1000× pilot scale.

Consequences:
1. Inference must be small, lazily loaded, and *optional* on the critical path.
2. The device is a **first-class node** with its own source of truth for in-progress work.
3. Server is a sync + capability hub: one modular monolith.

## D. Architecture

### D.1 System context

```mermaid
graph TB
    subgraph Users
        L["👩 Leader"]
        M["👩‍🦱 Members (shared phones)"]
        A["🧾 Second approver"]
        C["☕ JanAI Café operator"]
    end
    subgraph Device["📱 Kuralvi Android app (Flutter) — works offline"]
        APP["Role-based UI<br/>Leader / Member / Assisted"]
    end
    subgraph Cloud["☁️ Kuralvi Cloud (FastAPI modular monolith)"]
        API["Sync + AI + Dashboard API"]
    end
    WEB["🖥️ Web dashboard (Flutter Web)"]
    subgraph Ext["🌐 External (simulated where no open API)"]
        LLM["Cloud LLM + cloud STT<br/>Groq (free tier)"]
        FCM["Push notifications<br/>Firebase Cloud Messaging (free)"]
        LYZR["Lyzr agent (optional, off by default)"]
        UPI["Leader's UPI app<br/>(intent / QR handoff)"]
        SMS["SMS / WhatsApp — SANDBOX"]
    end
    L & M & A --> APP
    C --> APP
    C --> WEB
    L --> WEB
    APP <-->|"sync when online"| API
    WEB --> API
    API --> LLM & FCM & LYZR & UPI & SMS
```

### D.2 Container view (on-device + cloud)

```mermaid
graph TB
    subgraph Phone["📱 Phone"]
        UI["Flutter UI<br/>(screens, mic FAB, read-aloud)"]
        VOICE["Voice layer<br/>VAD · local STT · local TTS"]
        ORCH["Agent orchestrator (Dart FSM)<br/>understand → plan → approve → monitor"]
        NLU["NLU tier<br/>① rules grammar ② local SLM (JSON)"]
        DOMAIN["Domain engine — DETERMINISTIC<br/>orders · capacity · allocation · forecast · ledger"]
        STORE[("SQLite (Drift)<br/>entities + op_log + audit")]
        SYNC["Sync worker<br/>(WorkManager)"]
        UI <--> VOICE
        UI <--> ORCH
        ORCH --> NLU
        ORCH --> DOMAIN
        DOMAIN --> STORE
        ORCH --> STORE
        SYNC <--> STORE
    end
    subgraph Server["☁️ FastAPI modular monolith"]
        GW["HTTP layer<br/>auth · validation · rate limit"]
        SYNCM["sync module<br/>idempotent op apply"]
        DOM2["domain module (Python mirror)<br/>ledger recompute + verify"]
        AIM["ai module<br/>cloud extract / explain / chat"]
        SPM["speech module<br/>cloud STT/TTS proxy"]
        PAY["payments module<br/>UPI request/QR + payment records"]
        DASH["dashboard read models"]
        PG[("Postgres<br/>tenant = group_id")]
        OBJ[("Object storage<br/>(roadmap: photos)")]
        GW --> SYNCM & AIM & SPM & PAY & DASH
        SYNCM --> DOM2 --> PG
        DASH --> PG
        PAY --> PG
    end
    SYNC <-->|"HTTPS JSON · push ops / pull since cursor"| GW
    WEBAPP["Flutter Web dashboard<br/>(shares kuralvi_domain + kuralvi_ui)"] --> GW
```

### D.3 Why this shape (and why simpler/complex alternatives fail)

| Alternative | Why rejected |
|---|---|
| **Cloud-only app (thin client)** | Fails the hard constraint: no connectivity → no progress capture. |
| **WhatsApp bot only** | Needs connectivity; no offline ledger; hard to show "see and hear her record" with approvals; Business API access limited for a hackathon (would be mocked anyway). |
| **Microservices (one per agent)** | No team/scale constraint justifies it; adds network calls, partial failure, deployment overhead. Nine "agents" are **modules + tool functions**, not services. |
| **LLM computes allocation/payout** | Non-deterministic, unauditable → violates the "never wrong" requirement. |
| **Peer-to-peer phone sync (Bluetooth)** | Attractive for villages but large scope; roadmap. |

### D.4 Hybrid routing (local vs cloud)

```mermaid
flowchart TD
    U["Utterance (audio)"] --> S1{"Local STT<br/>confidence ≥ τ_stt?"}
    S1 -- yes --> N1["Rules grammar"]
    S1 -- no --> O1{"Online + consented?"}
    O1 -- yes --> CS["Cloud STT"] --> N1
    O1 -- no --> ASK1["Ask to repeat / show keypad"]
    N1 --> G{"All required slots<br/>filled & valid?"}
    G -- yes --> CONF["Read-back confirmation card"]
    G -- no --> SLM["Local SLM → JSON (schema-constrained)"]
    SLM --> V{"Valid JSON +<br/>confidence ≥ τ_nlu?"}
    V -- yes --> CONF
    V -- no --> O2{"Online + consented?"}
    O2 -- yes --> CL["Cloud LLM tool-call"] --> CONF
    O2 -- no --> ASK2["Ask the one missing slot<br/>(e.g. 'How many days?')"]
    CONF --> H{"User confirms?"}
    H -- yes --> T["Execute typed tool<br/>(deterministic domain)"]
    H -- edit --> EDIT["Edit field by voice/tap"] --> CONF
```

**Rule:** the system never saves a number the human has not heard/seen and confirmed. Escalation never changes *what* is computed — only *how well* text is understood.

## E. Data ownership (summary — full schema in `04`)

| Entity | Writer (MVP single-writer) | Source of truth |
|---|---|---|
| Group, members, rules | Leader | Server after first sync; device cache |
| Order, allocation, reassignment | Leader | Device op-log → server |
| Progress entry | Member (or assisted operator on her behalf) | Device op-log → server |
| Ledger | Computed (device) | **Recomputed on server and compared**; mismatch blocks payout |
| Approvals, disputes | The person approving/disputing | Op-log → server |
| Payment record | Leader/approver (after server-checked quorum) | Server |

## F. Interfaces (summary — full contracts in `05`)
- Device ↔ server: `POST /v1/sync/push` (batch ops, idempotent by `op_id`), `GET /v1/sync/pull?cursor=`.
- Device → server AI: `/v1/ai/extract`, `/v1/ai/explain`, `/v1/speech/stt`, `/v1/speech/tts` (only when online + consent).
- Web → server: read models `/v1/dashboard/*`, approvals, coordinator chat `/v1/ai/chat`.

## G. Failure modes (summary — detail in `17`)

| Failure | Degraded behaviour |
|---|---|
| No network | Everything local; queue grows; badge "Saved on phone" |
| Local SLM fails to load (RAM) | Rules grammar + keypad; app stays usable |
| Local STT low confidence | Ask to repeat → keypad fallback |
| Cloud LLM timeout (8 s) | Fall back to local result or ask user; never block |
| Sync conflict (stale version) | Server rejects op → device shows both values to leader |
| Ledger mismatch device vs server | **Payout blocked**, alert, leader sees "Recheck needed" |
| UPI app blocks intent / no response | Fall back to QR or "mark paid + UTR"; record idempotent per Pay tap |

## H. Observability (summary — detail in `17`)
Device: STT/NLU latency P50/P95, confidence histogram, correction rate, SLM load time, queue depth, oldest unsynced op age. Server: sync apply errors, ledger mismatches (**must be 0**), cloud LLM latency/cost/fallback rate, approval→payout time.

## I. Production readiness (hackathon-appropriate)
Auth via phone + OTP (simulated in demo) → JWT; RBAC per group; secrets in env; Alembic migrations; Docker deploy to Render free web service; Neon free Postgres; free-tier map in `22`; daily backup via GitHub Actions; feature flag for cloud AI. Details in `16`, `17`.

## J. Scale evolution

| Stage | Change | Trigger (named constraint) |
|---|---|---|
| **MVP** | 1 FastAPI instance + Postgres; device does all inference | — |
| **10×** (1k groups) | Add background worker (RQ/Arq on Postgres-backed queue or Redis) for reports + notifications | Report generation exceeds request latency budget |
| **100×** (10k groups) | Object storage + CDN for photos/voice lessons; read replica for dashboards; per-group rate limits on cloud AI | Dashboard queries contend with sync writes; AI cost |
| **1000×** (100k groups) | Partition tables by `group_id`/state; regional deployment (MeitY-empanelled cloud); event stream only if multiple consumers (lenders, SRLM MIS, LokOS) need replay | Multiple independent consumers + compliance boundaries |

> The core tradeoff is: we put the source of truth for in-progress work **on the phone** (accepting sync complexity and a mirrored deterministic engine) because the dominant constraint is connectivity and device capability, not server load — and we keep the server a boring modular monolith because nothing in our load justifies more.
