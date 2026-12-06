# CLAUDE.md — Kuralvi (குரல்வி) Engineering Rules

Read `docs/README.md` and the relevant module docs in `docs/` before writing any code.

## Brand & Source of Truth
- **Product name:** **Kuralvi (குரல்வி)** everywhere. Never use "CollectiveOS" or "SHG Order & Payout Platform".
- **Spec docs are the source of truth.** Any intentional deviation must be recorded in `docs/DEVIATIONS.md`.
- **Do not add dependencies outside `docs/08-tech-stack.md`.**
- **Free-tier services only** (`docs/22-free-tier-infrastructure.md`).

## The Six Non-Negotiables (from `docs/README.md`)
1. **Money maths is deterministic code, never an LLM.** The LLM may extract and explain, never compute or decide.
2. **AI proposes, humans approve.** Anything that changes work, money, a buyer commitment, or personal data needs an explicit human tap.
3. **The group approves every payout**, and every member can **see and hear** her own record.
4. **Works with no internet.** Core loop runs on-device; cloud adds capability, never availability.
5. **Every mock is labelled** in the UI and README (UPI, WhatsApp, OTP, LokOS where simulated).
6. **One loop, done well**, beats fourteen modules done badly.

## Hard Engineering Invariants
- **Money = integer paise** (`int` in Dart and Python). **No `double` / `float` in domain money maths.**
- **LLMs never compute or decide** money, allocation, forecasts, or approvals.
- **No secrets in repo, APK, or web bundle.** `GROQ_API_KEY`, `LYZR_API_KEY`, `JWT_SECRET`, `DATABASE_URL`, and `JOB_SECRET` live only in server environment variables.
- **Every simulated integration** (OTP, UPI, SMS/WhatsApp, LokOS) must be explicitly labelled `"Simulated"` or `"Sandbox"` in code and UI.
- **Package dependency rules (`docs/24-project-structure.md`):**
  - `kuralvi_domain` imports nothing (pure Dart, no Flutter).
  - `apps/dashboard_web` (React + TypeScript) must never import server-side AI SDKs (`groq-sdk`, `openai`), database drivers (`pg`, `sqlite3`, `better-sqlite3`), `firebase-admin`, or secrets.
- **Tests first.** Write the tests listed in `docs/18-build-plan-and-tests.md` before implementing, and **run the full suite** (`dart analyze`, `flutter test`, `uv run pytest`, dependency & secret checks) before declaring any task done.
