# Kuralvi (குரல்வி)

An offline-first, voice-first agentic assistant for Women's Self-Help Group (SHG) order fulfilment and pay.

> From *"we got a bulk order"* to *"every member was paid fairly, and she can hear why."*

---

## Toolchain (Pinned)

| Tool | Pinned Version | Notes |
|---|---|---|
| **Flutter** | `3.38.3` (stable) | Android app + Flutter Web dashboard |
| **Dart SDK** | `^3.10.0` (verified `3.10.1`) | Pub workspaces require Dart ≥ 3.5 |
| **Python** | `3.12.5` (`>=3.12`) | FastAPI backend |
| **uv** | `0.7.8` | Python package manager & lockfile |

---

## Local Development Commands

### Dart / Flutter (Pub Workspace)
```bash
# Resolve dependencies for the entire workspace (run at repo root)
dart pub get

# Run static analysis across all packages
dart analyze --fatal-infos

# Run tests in a package
flutter test packages/kuralvi_domain

# Run code generation in packages needing build_runner
dart run build_runner build -d

# Run mobile app (Android)
flutter run -d <android-device> -t apps/mobile/lib/main.dart

# Run web dashboard (Chrome)
cd apps/dashboard_web && flutter run -d chrome
```

### Python Backend (`server/`)
```bash
cd server
uv sync
uv run alembic upgrade head
uv run uvicorn app.main:app --reload
uv run pytest
uv run python scripts/seed_demo.py
```

### CI Checks (Local)
```bash
python scripts/check_dependencies.py
python scripts/check_secrets.py
```

---

## Mocks & External Integrations Disclosure

Per `docs/16-security-privacy.md` §6, every simulated or sandboxed integration is explicitly labelled in both code and UI:

| Integration | Prototype Status |
|---|---|
| **OTP SMS** | Simulated (fixed demo code) |
| **UPI payouts** | Simulated adapter (`SIMULATED_UPI` — no real money moved) |
| **WhatsApp / SMS notifications** | Sandbox / simulated (in-app notifications are real) |
| **Groq cloud LLM + Whisper STT** | Real when online + consented (free tier); disabled otherwise |
| **Lyzr agent (web coordinator)** | Real when online + consented (`LYZR_ENABLED=true`); disabled by default |
| **LokOS records (My Records)** | Mock / roadmap |
| **ONDC / GeM / eSARAS** | Roadmap only |

---

## Documentation
All design specifications live in [`docs/`](docs/README.md).
- [`CLAUDE.md`](CLAUDE.md) — Engineering invariants & non-negotiables
- [`docs/24-project-structure.md`](docs/24-project-structure.md) — Monorepo layout & package rules
- [`docs/TRACEABILITY.md`](docs/TRACEABILITY.md) — FR-01..FR-18 traceability matrix
- [`docs/ACCOUNTS_CHECKLIST.md`](docs/ACCOUNTS_CHECKLIST.md) — Human setup checklist
