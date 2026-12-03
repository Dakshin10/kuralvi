# Kuralvi — Phase-Wise Implementation Tracker (Through Phase 8)

> **Purpose:** Tracks every implemented phase (`Phase 0 / M0` through `Phase 8 / M5`), verified git commit history, technology stack additions, delivered product features, architectural deviations, and test coverage across the Kuralvi monorepo.

**Current milestone status:** Core deterministic engine (`M1`), UI/L10n foundations, offline SQLCipher storage & server sync (`M4`), local voice + Rules + Gemma 3 1B int4 SLM NLU pipeline (`M2`), offline Agent Orchestrator/Tools/Monitor (`M3`), Onboarding/Member/Approver/Operator/Leader Non-Money UIs (`M7`), and Phase 8 Ledger, Disputes, Quorum & Simulated UPI Payout (`M5`) are implemented and verified. Next up: Flutter Web dashboard (`W01–W11`), Cloud AI Groq/Lyzr wiring (Phase 9), and target Android hardware benchmarks.

---

## 1. Phase Timeline & Commit Index

| Phase | Milestone | Git Commit(s) | Summary & Detailed Doc |
|---|---|---|---|
| **Design Plan** | — | `7a7fffd`, `d8287d3` | Core specs `docs/00`–`docs/25` and `docs/README.md` |
| **Phase 0** | **M0** | `15eefb5` | Monorepo scaffold (`pubspec.yaml` workspace, `melos.yaml`, CI workflows, dependency/secret guards, JSON schemas, FastAPI + SQLAlchemy/Alembic skeleton) → [phase-0-m0-foundations.md](phase-0-m0-foundations.md) |
| **Phase 1** | **M1** | `251c27a` | Pure integer-paise domain engine parity (`kuralvi_domain` Dart + `server/app/domain` Python), 24 golden fixtures, `demo_world.json`, property tests, SHA-256 parity script → [phase-1-m1-domain-engine.md](phase-1-m1-domain-engine.md) |
| **Phase 2** | **M2 (UI/L10n)** | `22ea6d1` | `kuralvi_ui` WCAG AA design system & 12 components, bundled Tamil/English fonts, `kuralvi_l10n` ARB + Tamil number parser/verbaliser (`T-VOICE-1`, `T-NLU-1..2`), GoRouter shells & deep links → [phase-2-m2-ui-l10n-navigation.md](phase-2-m2-ui-l10n-navigation.md) |
| **Phase 4A** | **M4 (Mobile Data)** | `3b5d74f` | Drift + SQLCipher 25-table encrypted schema, Keystore key management, single-write-path `OpWriter` + hash-chained `AuditChain`, `Argon2id` PIN auth + lockout, DPDP `ConsentService`, `RoleScopedRepository`, Mullai SHG demo generator → [phase-4a-mobile-offline-auth.md](phase-4a-mobile-offline-auth.md) |
| **Phase 4B** | **M4 (Server & Sync)** | `fd8ff9a`, `bee333d` | FastAPI Alembic schema + immutable `audit_log`, simulated OTP + JWT rotation + QR bundles, RBAC/tenancy, `/v1/sync/{push,pull,ack}`, `daily_monitor`, `kuralvi_api` Dio client, mobile `SyncWorker` (`Workmanager`), L14 `ConflictHandler` → [phase-4b-server-sync.md](phase-4b-server-sync.md) |
| **Phase 5A** | **M2 (Voice & Rules)** | `3a55442`, `07ee8df` | 16 kHz mono PCM + ZCR/RMS VAD `VoiceRecorder`, `SttEngine` adapters (`sherpa_onnx`, Android `SpeechRecognizer`, keypad fallback), `DeviceTtsEngine` (`flutter_tts` + 6 WAV assets), `MainActivity.kt` channels, `ModelRegistry`, `RulesNluGrammar`, `NluRouter`, `M05`/`S05`/`S06` screens, 50×3 benchmark harness → [phase-5a-voice-pipeline-rules-nlu.md](phase-5a-voice-pipeline-rules-nlu.md) |
| **Phase 5B** | **M2 (Local SLM)** | `85c756c` | `flutter_gemma 0.12.6` + Gemma 3 1B int4 (`NluSchemaValidator` vs `shared/schemas/nlu.json`, `T-NLU-3` numeric grounding guard, lazy load, STT eviction on T1/T2, 60 s idle eviction, OOM session disable + `slm.oom_count`, ADR-05 bench gate, `MODEL_LICENCES.md` verification) → [phase-5b-local-slm-gemma.md](phase-5b-local-slm-gemma.md) |
| **Phase 6** | **M3 (Agent Core)** | `ca4f8ea` | 10-state `OrchestratorFsm`, 16 typed `OpWriter`-only tools (`AgentToolExecutor`, money-tool cloud exclusion), PIN-gated expiring proposals + supersede/regenerate (`ApprovalGate`), `<= 200`-turn `CaseMemoryService`, bilingual `AgentRecovery`, `ADR-23` 08:00 one-off `OrderMonitor`, `kDebugMode` `DemoSimulationService` → [phase-6-agent-orchestrator.md](phase-6-agent-orchestrator.md) |
| **Phase 7A** | **M2/M4/M7 (Onboarding & Member UI)** | `ca4f8ea` | Shared onboarding `S01`–`S08` (offline `KV1.` QR join, playback-gated consent naming Groq/Lyzr, 2-fail keypad mic test, Disclosures), member screens (`M01` lockout, `M03` today target & `T-SEC-1`, `M04` voice/stepper + adjustment ops, `M10` receipts, `M11`–`M12`, `M06`–`M09` roadmap routes), `NotificationScheduler` → [phase-7a-onboarding-member-screens.md](phase-7a-onboarding-member-screens.md) |
| **Phase 7B** | **M3/M7 (Leader & Assisted UI)** | `ca4f8ea` | Leader screens `L00–L07` & `L10–L18` (F1 voice intake/disambiguation, L04 BOM costing `THIN`/`LOSS` + Sandbox quote, L05 Auto/Manual allocation & infeasibility guard, L06/L07 Day 8 delay reassignment & Sandbox `+3d`, `L10`–`L18` QR/PIN reset/Sync diff/Rules/Audit), `L13` assisted witnessed entry, `M03`->`L09` Approver Mode, `Operator` shell subset → [phase-7b-leader-assisted-screens.md](phase-7b-leader-assisted-screens.md) |
| **Phase 8** | **M5 (Ledger, Quorum & Payout)** | *(working tree)* | Server verify/mismatch/auto-recompute/release, `SimulatedUpiAdapter` (3x retries, zero VPA), W06/W07 read models, `kuralvi_api` `LedgerPayoutGateway`, Mobile `L08`, `L09`, `M06–M09`, single-line dispute recompute, `speakNumbers` spoken receipt → [phase-8-ledger-quorum-payout.md](phase-8-ledger-quorum-payout.md) |

---

## 2. Technology Stack Added Through Phase 7B

### Toolchain & Monorepo Infrastructure
- **Flutter `3.38.3` (stable)** & **Dart SDK `^3.10.0`** using Dart **pub workspaces** (`pubspec.yaml`), optional `melos.yaml`, and `very_good_analysis: ^7.0.0` (`--fatal-infos`).
- **Python `>=3.12` (`3.12.5`)** managed via **`uv` (`0.7.8`)** with `ruff` + `mypy` + `pytest`.
- **Android Build Targets (`apps/mobile/android/app/build.gradle.kts`):** `minSdk = 29`, `abiFilters = ["arm64-v8a", "armeabi-v7a"]`, Kotlin native channels in `MainActivity.kt`.
- **CI/CD & Quality Gates (`.github/workflows/`):** `ci.yml`, `build-apk.yml`, `deploy-web.yml`, `cron-daily-monitor.yml`, `cron-backup.yml`, plus Python repo guards `scripts/check_dependencies.py`, `scripts/check_secrets.py`, and `scripts/check_parity.py`.

### Dart / Flutter Packages Added (`docs/08-tech-stack.md` aligned)
| Layer | Packages / Assets | Phase |
|---|---|---|
| **Domain & Property Tests** | Pure Dart (`kuralvi_domain`, zero runtime deps), `glados: ^1.1.7`, custom `sha256` | Phase 1 |
| **UI & Typography** | `kuralvi_ui` with bundled `NotoSansTamil-Regular.ttf`, `NotoSans-Regular.ttf`, `BalooThambi2-Regular.ttf` | Phase 2 |
| **Localization & Numbers** | `flutter_localizations`, `intl` (`ARB` gen-l10n for `ta` & `en`), custom Tamil/English number parser & `speakNumbers` | Phase 2 |
| **State & Navigation** | `flutter_riverpod: ^2.6.1`, `go_router: ^14.6.2` | Phase 2 |
| **Encrypted Storage & Auth** | `drift: ^2.22.1`, `drift_dev: ^2.22.1`, `sqlcipher_flutter_libs: ^0.6.4`, `sqlite3: ^2.4.7`, `flutter_secure_storage: ^9.2.2`, pure-Dart RFC 9106 `Argon2id` | Phase 4A |
| **API & Sync** | `dio: ^5.7.0`, `freezed_annotation: ^2.4.4`, `json_annotation: ^4.9.0`, `workmanager: ^0.10.10`, `connectivity_plus: ^7.3.2` | Phase 4B |
| **Voice, Speech & Local SLM** | `record: ^6.2.1`, `sherpa_onnx: ^2.0.3`, `flutter_tts: ^4.2.5`, `flutter_gemma: ^0.12.6`, 6 bundled WAV earcons/phrases (`apps/mobile/assets/audio/*.wav`) | Phase 5A–5B |
| **Agent, Notifications & Offline QR** | Built with existing stack (`workmanager` one-off scheduler for `ADR-23`, `MethodChannel('in.kuralvi/notifications')`, compact `KV1.` QR parser) — zero new third-party deps added in Phases 6–7B | Phase 6–7B |

### Python Server Packages (`server/pyproject.toml`)
- **Web & Validation:** `fastapi>=0.115.0`, `uvicorn[standard]>=0.32.0`, `pydantic>=2.10.0`, `pydantic-settings>=2.6.0`, `httpx>=0.28.0`.
- **Database & Migrations:** `sqlalchemy[asyncio]>=2.0.36`, `asyncpg>=0.30.0`, `alembic>=1.14.0` (with `aiosqlite` in dev/test).
- **Security & Rate Limiting:** `pyjwt>=2.10.0`, `argon2-cffi>=23.1.0`, `slowapi>=0.1.9`.
- **Observability & Scheduling:** `structlog>=24.4.0`, `prometheus-fastapi-instrumentator>=7.0.0`, `sentry-sdk[fastapi]>=2.19.0`.
- **AI Dependencies Declared (integration scheduled in Cloud AI phase):** `groq>=0.13.0`, `langgraph>=0.2.0`, `langchain-groq>=0.2.0`.
- **Testing & Linting:** `pytest>=8.3.0`, `pytest-asyncio>=0.24.0`, `hypothesis>=6.122.0`, `respx>=0.21.1`, `ruff>=0.8.0`, `mypy>=1.13.0`.

---

## 3. Feature Inventory & Verification Snapshot (After `ca4f8ea`)

### Features Implemented
1. **Deterministic Order, Allocation, Costing, Forecast, Reassignment, Ledger & Quorum Core** — Integer-paise arithmetic across Dart and Python with zero `double`/`float` money maths and byte-for-byte digest parity across 24 golden fixtures.
2. **Tamil-First Design System, Localization & Navigation Shells** — Accessible components (56 dp member / 48 dp leader/web touch targets, WCAG AA verified contrast), `speakNumbers` (`₹8,400` → Tamil words), Tamil/English/code-mixed number parser, role-guarded GoRouter (`MemberShell`, `LeaderShell`, `Operator` subset, `Approver` `L09` access, `kuralvi://` deep links), S01 language screen, and 200%-scale component gallery.
3. **Offline-First Encrypted Persistence, Audit & Auth** — 25 SQLCipher Drift tables protected by Android Keystore key, atomic single-write-path `OpWriter` writing entity + `op_log` + SHA-256 hash-chained `audit_log`, shared-phone profile PIN auth (`Argon2id` + 3-strike 30 s lockout + leader reset), DPDP consent capture (`core_records`, `cloud_ai` naming Groq/Lyzr, `share_with_lender`, witnessed `assisted`), RBAC-filtered read repositories, and Mullai SHG demo scenario seeding.
4. **Cloud Sync Server & Device SyncWorker** — Alembic Postgres schema with database-level immutability triggers on `audit_log`, simulated OTP + JWT rotation + signed QR join bundles, group-tenancy RBAC, idempotent batched `/v1/sync/{push,pull,ack}`, `daily_monitor`, `kuralvi_api` Dio client, `Workmanager` periodic sync with exponential backoff, poison op quarantine (`attempts >= 5`), and L14 conflict handler UI.
5. **Local Voice Capture, Rules NLU, Model Registry & Local Gemma SLM** — Explicit tap-only 16 kHz mono PCM + ZCR/RMS VAD recorder (zero raw audio persisted by default), swappable `SttEngine` (`sherpa_onnx` IndicConformer-ta, Android `SpeechRecognizer`, Phase 9 Cloud hook, retry-once -> keypad fallback), `DeviceTtsEngine` Tamil voice detection, RAM tiering (`T1`/`T2`/`T3`) + Wi-Fi SHA-256 downloads + USB/SD side-load, 9-intent `RulesNluGrammar`, M05/S05/S06 UI, `flutter_gemma 0.12.6` Gemma 3 1B int4 schema-constrained extractor (`shared/schemas/nlu.json`), `T-NLU-3` numeric hallucination guard, STT eviction / 60 s idle / OOM session-disable, and ADR-05 5% Slot EM gate in `bench/run_bench.dart`.
6. **Agent Orchestrator FSM, Typed Tools, Proposals & Monitor (`M3`)** — 10-state `OrchestratorFsm`, 16 typed `OpWriter`-only tools (`cloudToolSchemaManifest` excluding money/server tools), PIN-gated `ApprovalGate` with 24 h allocation / 12 h reassignment/extension expiry & automatic stale supersede+regenerate, 200-turn `CaseMemoryService`, bilingual `AgentRecovery`, `ADR-23` 08:00 one-off `OrderMonitor`, and `kDebugMode`-only `DemoSimulationService` (`/debug/sim`).
7. **Full Onboarding, Member, Approver, Operator & Leader Non-Money UIs (`M7` through Phase 7B)** — Onboarding `S01`–`S08` (offline QR join, playback-gated consent, Disclosures), Member workflow (`M01`–`M05`, `M10`–`M12`, `NotificationScheduler`, `M06`–`M09` roadmap routes), Leader workflow (`L00`–`L07`, `L10`–`L18`: voice intake/disambiguation, BOM costing & Sandbox buyer quote / mandatory LOSS reason, Auto/Manual allocation & infeasibility/mismatch guards, Day 8 delay/reassignment & Sandbox `+3d`, group QR/PIN reset, L14 conflict diff, rules versioning, audit chain viewer), `L13` assisted witnessed entry, `M03`->`L09` Approver Mode, and `Operator` shell isolation.

### Verified Test Suite Counts (Post-Phase 7B `ca4f8ea`)
| Check | Scope | Latest Result |
|---|---|---|
| `scripts/check_dependencies.py` | Package dependency rules + `kuralvi_ui` colour-token isolation | Passed |
| `scripts/check_secrets.py` | Repo secret & API-key pattern scan | Passed (`0` findings) |
| `scripts/check_parity.py` | Dart vs Python canonical digest parity | Passed (`24` fixtures matched) |
| `server/` (`uv run ruff check .` + `uv run pytest`) | FastAPI auth/RBAC, golden domain, properties, sync API, health, monitor job | `40` passed (`ruff`: all checks passed) |
| `packages/kuralvi_domain` (`dart analyze --fatal-infos` + `dart test`) | Golden suites (`T-LED`, `T-ALLOC`, `T-COST`, `T-FC`, `T-RE`, `T-Q`), `glados` properties, state machine | `34` passed (`0` analyzer issues) |
| `packages/kuralvi_l10n` (`flutter analyze --fatal-infos` + `flutter test`) | ARB l10n, `T-VOICE-1`, `T-NLU-1..2` | `7` passed (`0` analyzer issues) |
| `packages/kuralvi_ui` (`flutter analyze --fatal-infos` + `flutter test`) | WCAG AA contrast, touch targets, component hooks, 200% scale golden snapshot | `8` passed (`0` analyzer issues) |
| `apps/dashboard_web` (`flutter analyze --fatal-infos` + `flutter test`) | Web placeholder smoke test | `1` passed (`0` analyzer issues) |
| `apps/mobile` (`flutter analyze --fatal-infos` + `flutter test`) | Drift/OpWriter audit, Argon2id/PIN/consent, RBAC/demo, SyncWorker/L14, navigation, STT/TTS/VAD, Rules NLU, Gemma SLM/`T-NLU-3`, M05/S05/S06, Phase 6 Agent (`phase6_agent_test.dart`), Phase 7A (`phase7_screens_test.dart`), Phase 7B (`phase7b_leader_test.dart`) | `78` passed (`0` analyzer issues) |
| `bench/run_bench.dart` (`dart run`) | 50×3 benchmark matrix + ADR-05 gate (`UNMEASURED`, `DROP < 5 pp`, `KEEP >= 5 pp`) | Verified in Phase 5B (`0` analyzer issues) |

---

## 4. Documented Deviations & Remaining Roadmap

- **Logged Deviations (`docs/DEVIATIONS.md`):**
  1. **Status colour contrast adjustment:** Darkened `warning500` (`#945700`), `success500`/`moneyPaid` (`#156E44`), and `info500` (`#2458B8`) in `kuralvi_ui` to meet the >= 4.5:1 WCAG AA contrast ratio (`docs/01` §5, `docs/15` §1).
  2. **Missing spec inputs:** `docs/26-amendments.md` rows `ADR-18..ADR-25` remain `[Pending docs/28]` placeholders because `docs/28` and `docs/design/*.png` were absent when scaffolded.
- **Not Yet Implemented (Phases 9+):**
  - Flutter Web dashboard pages (`W01`–`W11`) consuming the Phase 4B/8 server read models.
  - Cloud AI endpoints (`/v1/ai/extract`, `/v1/ai/explain`, `/v1/speech/stt`, Groq primary→fallback, LangGraph coordinator chat, optional Lyzr).
  - Real Android APK release build (`build-apk.yml`), hardware Argon2id tuning on a 4 GB phone (`docs/PIN_TUNING.md`), physical 50×3 Tamil WAV recordings & benchmark fill-in (`bench/run_bench.dart`), and human sign-off on `docs/MODEL_LICENCES.md`.
