# Phase 0 (M0) — Monorepo Foundations, Schemas & CI

**Commits:** `7a7fffd` / `d8287d3` (Design docs), `15eefb5` (`chore(m0): scaffold Kuralvi monorepo, FastAPI server, schemas, docs, and CI`)

## 1. Objective
Establish the single-repo Dart/Flutter pub workspace + Python FastAPI backend structure matching `docs/24-project-structure.md`, enforce architecture/security invariants via CI scripts from day one, and define shared JSON schemas before domain or API code.

## 2. Tech Added
- **Workspace & Tooling:** Root `pubspec.yaml` Dart pub workspace (`sdk: ^3.10.0`), `melos.yaml`, `analysis_options.yaml` (`very_good_analysis`), `.gitignore`.
- **Android Build Config (`apps/mobile/android/app/build.gradle.kts`):** `applicationId = "dev.kuralvi.kuralvi_mobile"`, `minSdk = 29`, `abiFilters = ["arm64-v8a", "armeabi-v7a"]`.
- **Backend Skeleton (`server/`):** `pyproject.toml`, `uv.lock`, `Dockerfile`, `alembic.ini`, `migrations/env.py`, `app/config.py`, `app/db.py`, `app/main.py` (`/healthz`, `/readyz`), `app/observability.py`, `.env.example`, `tests/test_health.py`.
- **CI Workflows (`.github/workflows/`):** `ci.yml` (`checks`, `dart-flutter`, `python-server`, `fixtures-parity`), `build-apk.yml`, `deploy-web.yml`, `cron-daily-monitor.yml`, `cron-backup.yml`.

## 3. Features & Guardrails Added
- **Governance Docs:** `CLAUDE.md` (six non-negotiables, Kuralvi branding rule, integer paise rule, doc-08 dependency constraint), root `README.md` (pinned toolchain + simulated integrations table), `docs/TRACEABILITY.md`, `docs/ACCOUNTS_CHECKLIST.md`, `docs/26-amendments.md`, `docs/27-lyzr-integration.md`.
- **CI Guard Scripts (`scripts/`):**
  - `scripts/check_dependencies.py` — fails if `kuralvi_domain` imports any external/Flutter package, or if `apps/dashboard_web` imports `sherpa_onnx`, `flutter_gemma`, `drift`, native SQLite libs, or `workmanager`.
  - `scripts/check_secrets.py` — scans repo files for API-key/secret patterns (`GROQ_API_KEY`, `LYZR_API_KEY`, JWTs, etc.).
- **Shared JSON Schemas (`shared/schemas/`):** `nlu.json`, `ops.json`, `coordinator_response.json`, and 11 typed tool schemas under `shared/schemas/tools/*.json`.
