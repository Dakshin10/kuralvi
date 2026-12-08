# Kuralvi (குரல்வி)

An offline-first, Tamil-first voice-driven agentic assistant for Women's Self-Help Group (SHG) order fulfilment and fair pay.

> From *"we got a bulk order"* to *"every member was paid fairly, and she can hear why."*

---

## Architecture Overview

### 1. Offline-First Mobile, Sync & Server Architecture

```mermaid
flowchart TB
    subgraph Mobile["Android Mobile App (apps/mobile)"]
        UI["UI Shells (Member / Leader / Approver / Operator)<br/>S01–S08 · M01–M12 · L00–L18"]
        Voice["Voice & Local NLU<br/>16 kHz PCM + VAD · sherpa_onnx / SpeechRecognizer<br/>RulesNluGrammar + Gemma 3 1B int4 (flutter_gemma)"]
        Agent["Agent Core<br/>10-State OrchestratorFsm · ApprovalGate (PIN)<br/>16 Typed Tools · CaseMemory · ADR-23 Monitor"]
        WritePath["OpWriter (Single Write Path)"]
        DB[("SQLCipher Drift DB<br/>25 Tables + Hash-Chained audit_log")]
        SyncWorker["SyncWorker (Workmanager + Backoff)"]
    end

    subgraph Shared["Shared Workspace Packages"]
        Domain["kuralvi_domain (Pure Dart · Integer Paise)"]
        L10n["kuralvi_l10n (Tamil/English ARB + speakNumbers)"]
        UiPkg["kuralvi_ui (WCAG AA · 56dp/48dp · Bundled Tamil Fonts)"]
        ApiPkg["kuralvi_api (Dio + Typed DTOs)"]
    end

    subgraph Server["FastAPI Backend (server/)"]
        API["Auth/OTP/QR · /v1/sync/{push,pull,ack}<br/>/v1/ledgers/{verify,release} · Dashboard Read Models"]
        PyDomain["server/app/domain (Byte-for-Byte Parity w/ Dart)"]
        PG[("PostgreSQL + Alembic<br/>Immutable audit_log Triggers")]
        SimUPI["SimulatedUpiAdapter<br/>(3x Retries · Zero VPA · Simulated Only)"]
    end

    UI --> Voice --> Agent --> WritePath --> DB
    UI --> Agent
    WritePath --> Domain
    DB --> SyncWorker --> ApiPkg --> API
    API --> PyDomain --> PG
    API --> SimUPI
```

### 2. Order-to-Simulated-Payout Lifecycle (Phases 1–8)

```mermaid
flowchart LR
    Intake["F1: Voice Order Intake<br/>L02 · L03 ConfirmCard"] --> Cost["F2: BOM Costing & Allocation<br/>L04 THIN/LOSS · L05 Auto/Manual"]
    Cost --> Track["F3/F4: Offline Progress & Monitor<br/>M04/M05 · L06/L07 Reassign"]
    Track --> Compute["F5: Device Ledger Compute<br/>L08 Publish (2m Demo / 48h Prod)"]
    Compute --> MemberRev["Member Review & Disputes<br/>M06 Auto-Speak · M07 Why? · M08 Dispute · M09 Agree"]
    MemberRev --> Verify["Server Hash Verify<br/>POST /v1/ledgers/{id}/verify"]
    Verify -->|"Match (Phone = Server ✓)"| Quorum["F6: Quorum Gate (L09)<br/>Leader + 2nd Approver + >=50% Member Acks"]
    Verify -->|"LEDGER_MISMATCH"| Block["Blocked + Alert Metric<br/>(ledger_mismatch_total)"]
    Quorum -->|"Online-Only + PIN"| Release["SIMULATED_UPI Batch<br/>M06 Spoken Receipt (speakNumbers)"]
```

---

## Supported Features (Implemented Through Phase 8 / M5)

### Deterministic Domain & Parity (`kuralvi_domain` & `server/app/domain`)
- **Integer-paise arithmetic everywhere** (zero `double`/`float` in money math) covering order costing (`THIN` / `LOSS`), capacity-capped fair allocation, pace forecasting, reassignment proposals, ledger waterfalls, rounding-to-group-fund, and quorum checks.
- **24 golden fixtures** + property-based tests (`glados` in Dart, `hypothesis` in Python) verified byte-for-byte via `scripts/check_parity.py`.

### Offline-First Encrypted Storage, Auth & Sync (`M4`)
- **25-table Drift + SQLCipher database** keyed from Android Keystore (`flutter_secure_storage`).
- **Single-write-path `OpWriter`** recording every mutation to `op_log` and a tamper-evident **SHA-256 hash-chained `audit_log`** (enforced on Postgres by Alembic `UPDATE`/`DELETE` immutability triggers).
- **Shared-phone multi-profile auth** (`Argon2id` 4-digit PIN, 3-strike 30 s lockout, leader PIN reset), **offline `KV1.` QR group join bundles**, **DPDP consent log** (`core_records`, `cloud_ai`, `share_with_lender`, witnessed `assisted`), and **RBAC-filtered read repositories** (`T-SEC-1`).
- **Offline sync engine** (`SyncWorker` via `Workmanager` + exponential backoff, poison-op quarantine at `attempts >= 5`, `/v1/sync/{push,pull,ack}`, and **L14 conflict diff UI**).

### Tamil-First Local Voice & SLM NLU (`M2` / Phase 5A–5B)
- **Explicit tap-only 16 kHz mono PCM + ZCR/RMS VAD recorder** (zero raw audio persisted by default).
- **Swappable STT & TTS:** `sherpa_onnx` IndicConformer-ta, Android `SpeechRecognizer`, automatic retry-once to keypad fallback, `DeviceTtsEngine` with Tamil voice checks, bundled WAV earcons, and `speakNumbers` Tamil number verbalisation.
- **Hybrid NLU (`RulesNluGrammar` + Gemma 3 1B int4 via `flutter_gemma 0.12.6`):** Schema-constrained JSON extraction (`shared/schemas/nlu.json`), `T-NLU-3` numeric hallucination guard, lazy-load after STT, 60 s idle eviction, and OOM session auto-disable (`slm.oom_count`).

### Offline Agent Orchestrator, Proposals & Monitor (`M3` / Phase 6)
- **10-state `OrchestratorFsm`** (`Idle` → `Listening` → `Understanding` → `Clarifying` → `Planning` → `AwaitingConfirm` → `Executing` → `Speaking` / `Monitoring` / `Recovering`).
- **16 typed `OpWriter`-only tools** (`AgentToolExecutor`) with strict money-tool exclusion from cloud schemas.
- **PIN-gated `ApprovalGate`** with expiry (24 h allocation, 12 h reassignment/extension) and automatic stale-proposal supersede + regeneration.
- **200-turn `CaseMemoryService`**, bilingual `AgentRecovery`, **`ADR-23` 08:00 one-off `OrderMonitor`**, and `kDebugMode`-only `DemoSimulationService` (`/debug/sim`).

### Complete Mobile Screens (`M7` / Phases 7A–7B & `M5` / Phase 8)
- **Onboarding (`S01–S08`):** Language, QR/6-digit offline join, profile + PIN x2, playback-gated consent naming Groq & Lyzr, model tiering/Wi-Fi download, mic test with keypad fallback, settings/Disclosures, and help.
- **Member (`M01`, `M03–M12`):** PIN profile picker, home with today's target & spoken summary, voice/stepper progress reporting (`M04`/`M05`), **earnings breakdown (`M06`), "Why this amount?" (`M07`), PIN-gated disputes (`M08`), payout agreement (`M09`)**, announcements with heard receipts (`M10`), and local `kuralvi://` notifications.
- **Leader, Approver & Operator (`L00–L18`):** Group setup, KPI & Needs-You home (`L01`), voice order intake & confirmation (`L02–L03`), BOM costing & Sandbox buyer quote (`L04`), Auto/Manual allocation (`L05`), behind-first order detail & delay reassignment (`L06–L07`), **ledger publish, pace-anomaly badges, single-line dispute resolution & server hash check (`L08`), Approver Mode & online-only `SIMULATED_UPI` quorum payout (`L09`)**, assisted witnessed entry (`L13`), Sync Center (`L14`), announcements (`L15`), versioned rules (`L17`), and hash-chained activity feed (`L18`).

### Upcoming / Roadmap (Phases 9+)
- **React + TypeScript Web Dashboard (`W01–W11`)** consuming the Phase 4B/8 server read models (`apps/dashboard_web`).
- **Cloud AI Integration:** `/v1/ai/extract`, `/v1/ai/explain`, `/v1/speech/stt` (Groq primary→fallback) and optional Lyzr LangGraph coordinator chat.
- **Hardware & Release:** Physical 4 GB Android Argon2id tuning, 50×3 Tamil WAV voice benchmarks, and APK release build.

---

## Toolchain (Pinned)

| Tool | Pinned Version | Notes |
|---|---|---|
| **Flutter** | `3.47.8` (stable) | Android app |
| **Dart SDK** | `^3.10.0` (verified `3.13.7`) | Pub workspaces require Dart >= 3.5 |
| **Node.js** | `24.x` (React 19 + TypeScript + Vite) | Web dashboard (`apps/dashboard_web`) |
| **Python** | `3.12.5` (`>=3.12`) | FastAPI backend |
| **uv** | `0.7.8` | Python package manager & lockfile |

---

## Environment Configuration

Template env files (containing **no real secrets**) are provided at:
- [`.env.example`](.env.example) (full reference for server + Flutter `--dart-define` flags)
- [`server/.env.example`](server/.env.example) (copy to `server/.env` before running the backend)

```bash
cp server/.env.example server/.env
```

---

## Local Development Commands

### Dart / Flutter (Pub Workspace)
```bash
# Resolve dependencies for the entire workspace (run at repo root)
dart pub get

# Run static analysis across a package or app
cd apps/mobile && flutter analyze --fatal-infos

# Run package or app tests
dart test packages/kuralvi_domain
dart test packages/kuralvi_api
cd apps/mobile && flutter test

# Run code generation (Drift)
cd apps/mobile && dart run build_runner build -d

# Run mobile app (Android)
flutter run -d <android-device> -t apps/mobile/lib/main.dart
```

### Web Dashboard (`apps/dashboard_web/`, React + TypeScript + Vite)
```bash
cd apps/dashboard_web
npm install
npm run dev
npm run typecheck && npm run lint && npm test && npm run build
```

**Group Leader Login:**
- **Username:** `kavitha@mullai.shg` (also accepts `kavitha` or `+919000001000`)
- **Password:** `kuralvi@123`

### Python Backend (`server/`)
```bash
cd server
uv sync
uv run alembic upgrade head
uv run uvicorn app.main:app --reload
uv run ruff check .
uv run pytest -v
uv run python -m scripts.seed_demo
```

### CI & Parity Checks (Local)
```bash
python scripts/check_dependencies.py
python scripts/check_secrets.py
python scripts/check_parity.py
```

---

## Mocks & External Integrations Disclosure

Per [`docs/16-security-privacy.md`](docs/16-security-privacy.md) §6, every simulated or sandboxed integration is explicitly labelled in both code and UI:

| Integration | Prototype Status |
|---|---|
| **OTP SMS** | Simulated (fixed demo code `123456`) |
| **UPI payouts** | Simulated adapter (`SIMULATED_UPI` — no real money moved; zero VPAs stored) |
| **WhatsApp / SMS notifications** | Sandbox / simulated (in-app & local notifications are real) |
| **Groq cloud LLM + Whisper STT** | Real when online + consented (server-side only); disabled otherwise |
| **Lyzr agent (web coordinator)** | Real when online + consented (`LYZR_ENABLED=true`); disabled by default |
| **LokOS records (My Records)** | Mock / roadmap |
| **ONDC / GeM / eSARAS** | Roadmap only |

---

## Documentation
- [`CLAUDE.md`](CLAUDE.md) — Engineering invariants & non-negotiables
- [`docs/implementation/README.md`](docs/implementation/README.md) — Phase-wise implementation tracker (Phases 0–8)
- [`docs/24-project-structure.md`](docs/24-project-structure.md) — Monorepo layout & package rules
- [`docs/TRACEABILITY.md`](docs/TRACEABILITY.md) — `FR-01..FR-18` traceability matrix
- [`docs/ACCOUNTS_CHECKLIST.md`](docs/ACCOUNTS_CHECKLIST.md) — Human setup checklist
