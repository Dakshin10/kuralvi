# 22 — Free-Tier Infrastructure Plan

Goal: build, demo and run a small pilot at **₹0/month**. Limits below were read from provider pages / reviews in late 2026 — **re-check each console before relying on a number**; free plans change.

## 1. Service map

```mermaid
graph LR
    subgraph Phones["📱 Android phones (Flutter)"]
        APP["Kuralvi app<br/>local STT/SLM/TTS · SQLite"]
    end
    subgraph Free["☁️ Free-tier cloud"]
        CF["Cloudflare Pages<br/>Flutter Web dashboard"]
        RENDER["Render Free<br/>FastAPI (Docker)"]
        NEON[("Neon Free<br/>Postgres")]
        GROQ["Groq Free<br/>LLM + Whisper STT"]
        FCM["Firebase Cloud Messaging<br/>push"]
        GHA["GitHub Actions<br/>CI · cron · backups"]
        SENTRY["Sentry Developer<br/>errors"]
        UP["UptimeRobot<br/>health checks"]
        HF["Hugging Face Hub / GitHub Releases<br/>model packs"]
    end
    APP <--> RENDER
    APP -->|"download once on Wi-Fi"| HF
    CF --> RENDER
    RENDER --> NEON
    RENDER --> GROQ
    RENDER --> FCM
    GHA -->|"cron: daily monitor, pg_dump"| RENDER
    GHA --> NEON
    APP & RENDER & CF --> SENTRY
    UP --> RENDER
```

## 2. Services, limits and why

| Need | Service | Free plan (as reported) | Fit / gotchas |
|---|---|---|---|
| **Cloud LLM + STT** | **Groq Free** | No card; limits are per model and per organisation; e.g. `openai/gpt-oss-120b` ≈ 30 RPM, 1,000 RPD, 8K TPM, 200K TPD; Whisper models have their own audio limits | Our use is fallback-only → well within limits. Exact numbers: console → Settings → Limits. |
| **Postgres** | **Neon Free** | No card; ~1 GB storage per project, compute scales to zero after ~5 min idle; short restore window | Doesn't expire or pause for a week (unlike some alternatives). Cold start ~0.5–1 s. Use the **pooled** connection string. |
| **API hosting** | **Render Free web service** | One web service, small RAM; sleeps when idle (cold start ~30–60 s) | Fine for demo + pilot. Warm before demos. Region: Singapore (closest). |
| **Web dashboard** | **Cloudflare Pages** (alt: Firebase Hosting Spark) | Static hosting, generous bandwidth | Flutter Web builds to static files. |
| **Push** | **Firebase Cloud Messaging** | Free | Needs a Firebase project (Spark plan). |
| **Cron + CI** | **GitHub Actions** | Free for public repos; private repos get a monthly minutes allowance | Scheduled workflows are disabled after 60 days of repo inactivity. |
| **Errors / perf** | **Sentry Developer** | 1 user, limited events/month | Sample perf traces at 10%. |
| **Uptime** | **UptimeRobot** (or Better Stack) free | 5-min checks | Ping `/healthz`; alerts by email. Don't rely on it to keep Render awake. |
| **Model hosting** | **Hugging Face Hub** / **GitHub Releases** | Free public files | Mirror the ONNX/LiteRT packs we use; check each model's licence allows redistribution. |
| **Object storage (roadmap)** | Cloudflare R2 free | ~10 GB, no egress fees | Only when QC photos arrive. |
| **OTP SMS** | — (simulated) | — | Real SMS is not reliably free; keep simulated and labelled. |
| **WhatsApp** | — (simulated) | — | Business API not free; in-app notifications + FCM instead. |
| **Domain** | `*.pages.dev` / `*.onrender.com` | Free subdomains | Custom domain optional. |

### Alternatives considered
| Option | Why not primary |
|---|---|
| Supabase Free (Postgres + auth + storage) | Free projects pause after ~1 week idle; 500 MB; good backup option |
| Render Free Postgres | Expires ~30 days after creation — ends before/around the finale |
| Railway | Trial credits, not a standing free tier |
| Koyeb free instance | Good alternative host for the API if Render cold starts hurt |
| Hugging Face Spaces (Docker) | Free CPU; sleeps after inactivity; fine as a backup API host |

## 3. Living with free-tier limits

| Limit | Mitigation |
|---|---|
| Render sleeps | Phone loop never needs the server; warm-up script (`curl /healthz` + one DB query) 5 min before demo; UptimeRobot only for alerting |
| Neon scale-to-zero | First query slower → `/readyz` warms DB; keep pool small (5) |
| Groq rate limits | Local-first means most days 0 calls; per-group budget (`AI_DAILY_REQUEST_BUDGET_PER_GROUP`); second Groq model as fallback (separate limits); honour `429` + `retry-after` |
| Neon storage ~1 GB | No audio stored; ~50 MB/year at pilot scale |
| GitHub Actions minutes | Cache Flutter + uv; run heavy integration tests only on `main` |
| Sentry event quota | Sample; drop noisy breadcrumbs |
| Free-tier ToS | Don't run abusive keep-alive loops; read each provider's acceptable-use terms |

## 4. Setup checklist (one afternoon)
- [ ] Groq: create org + API key → put in Render env `GROQ_API_KEY`; note the Limits page for chosen models
- [ ] Neon: project in Singapore/AWS ap-southeast-1 → pooled `DATABASE_URL`
- [ ] Render: new Web Service from repo, Dockerfile in `server/`, Free plan, env vars from `08` §4, health check `/healthz`
- [ ] Cloudflare Pages: connect repo, build `apps/dashboard_web` (`flutter build web --release`) in GitHub Actions and deploy with `wrangler pages deploy`
- [ ] Firebase: project (Spark), add Android app, download `google-services.json` (not committed; CI secret), service account JSON → Render env
- [ ] Sentry: 2 projects (flutter, python)
- [ ] GitHub Actions secrets: `RENDER_DEPLOY_HOOK`, `JOB_SECRET`, `API_URL`, `NEON_DATABASE_URL` (for backup), `CLOUDFLARE_API_TOKEN`
- [ ] Workflows: `ci.yml`, `deploy-web.yml`, `cron-daily-monitor.yml` (08:00 IST), `cron-backup.yml` (nightly `pg_dump` → encrypted artifact, 7-day retention)
- [ ] UptimeRobot: monitor `https://<api>.onrender.com/healthz`

## 5. Cost if limits are outgrown (pilot, 100 SHGs)
Rough upgrade path: Render starter instance, Neon Launch plan, Groq Developer (pay-per-token) — order of a few thousand rupees per month. Members still pay ₹0. Re-check current pricing before quoting in the pitch.
