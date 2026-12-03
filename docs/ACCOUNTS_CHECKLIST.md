# Human Accounts & Actions Checklist

All tasks below require human action (account sign-ups, secrets, real-world field work, or hardware).

## 1. Free-Tier Accounts & Secrets Setup (`22-free-tier-infrastructure.md` §4 + Lyzr Studio)

- [ ] **Groq:** Create org + API key → put in Render env `GROQ_API_KEY`; note the Limits page for chosen models (`openai/gpt-oss-120b`, `llama-3.1-8b-instant`, `whisper-large-v3-turbo`).
- [ ] **Neon:** Create Postgres project in Singapore (`AWS ap-southeast-1`) → copy pooled `DATABASE_URL` into Render env.
- [ ] **Render:** Create new Web Service from repo (`Dockerfile` in `server/`), Free plan, set env vars from `08-tech-stack.md` §4, health check `/healthz`.
- [ ] **Cloudflare Pages:** Connect repo, build `apps/dashboard_web` (`flutter build web --release`) in GitHub Actions and deploy with `wrangler pages deploy`.
- [ ] **Firebase:** Create project (Spark plan), add Android app (`dev.kuralvi.kuralvi_mobile`), download `google-services.json` (not committed; CI secret), put service account JSON in Render env `FCM_SERVICE_ACCOUNT_JSON`.
- [ ] **Sentry:** Create 2 projects (`flutter`, `python`) → set `SENTRY_DSN`.
- [ ] **Lyzr Studio (optional, off by default):** Create Coordinator agent in Lyzr Studio → set `LYZR_API_KEY` and `LYZR_AGENT_ID_COORDINATOR` in Render env (keep `LYZR_ENABLED=false` until Phase 9).
- [ ] **GitHub Actions secrets:** Add `RENDER_DEPLOY_HOOK`, `JOB_SECRET`, `API_URL`, `NEON_DATABASE_URL` (for backup), `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID`.
- [ ] **UptimeRobot:** Monitor `https://<api>.onrender.com/healthz`.

---

## 2. Your Actions (`25-planning-status.md` §2)

| # | Action | Why it matters | By |
|---|---|---|---|
| 1 | **Confirm deadline, submission format and IP terms** (HackCulture dashboard / `tech4bharath@rvce.edu.in`) | The whole schedule depends on it | 3 Dec |
| 2 | **Confirm team roster = 4 students** | Organiser rule | 3 Dec |
| 3 | **Create accounts** (Groq, Neon, Render, Cloudflare, Firebase, Sentry, Lyzr) — checklist above | Free tiers need sign-up; API keys go in Render env only | 3 Dec |
| 4 | **Record the 50-phrase Tamil set** with 2–3 real SHG members (or women relatives as a first proxy) | Benchmark + few-shot examples + field evidence | 4–6 Dec |
| 5 | **Borrow the cheapest Android phone** you can (note RAM/model) | Proves "works on entry-level phones" | 6 Dec |
| 6 | **Run the benchmark** (`06-ai-models-voice.md` §5) and lock the STT/SLM picks (ADR-06/07) | Judges score measured AI quality | 7 Dec |
| 7 | **Check model licences** you redistribute (IndicConformer, Gemma terms, any TTS) | Avoid IP issues at demo | 7 Dec |
| 8 | **Field validation** — 2–3 SHG conversations; write `docs/field-notes.md` | Organisers explicitly expect field work | by 14 Dec |
| 9 | **Confirm assumptions A1–A10** in `19-decisions-adr.md` | Several defaults (quorum, phone tier) come from them | 3 Dec |
| 10 | **Fix the mockup's allocation screen** (3 names vs 15 members) | Consistency in the deck | before deck |
