# Kuralvi — Design Documentation

> **குரல்வி (Kuralvi)** — from *kural* (voice). A voice-first, offline-first, agentic assistant that takes a women's Self-Help Group (SHG) from **"we got a bulk order"** to **"every member was paid fairly, and she can hear why."**

**Hackathon:** Tech4Bharat 2026 (GAVS) · Theme 08 Youth & Women Empowerment · **PS 8.1 — SHG order fulfilment and pay** (Agentic AI)
**Team:** Harrington · **Docs version:** v1.2 · 2 Dec 2026 · **Finale:** 27 Dec 2026, Bangalore Palace

---

## How these docs were produced

Three design skills were applied together:

| Skill | What we took from it | Where it shows up |
|---|---|---|
| **system-design-first-principles** (snepraj2709) | Reason from constraints before tools. Every component justified as *Problem → Constraint → Design choice → Tradeoff → Failure mode → Observability signal*. Modular monolith by default; no Redis/Kafka/microservices without a named constraint. Scale evolution MVP → 1000×. Every architecture doc ends with "The core tradeoff is…" | `02`, `08`, `09`, `17` |
| **system-design-interview** (tylerpayne) | The 11-phase spine: context → FR → NFR → capacity → entities → API → data model → architecture → deep dives → build plan → decisions. LLD with **correctness tests written before implementation**. Anti-FAANG default. Output split into spec / architecture / api / data-model / implementation / build-plan / decisions. | `01`, `03`, `04`, `05`, `18`, `19` |
| **senior-saad** (a-elradi) | Phase 1 five-advisor **Council** stress-test; Mermaid architecture + journey diagrams; schema/endpoint maps; component tree; full UI/UX design system; Claude Code **prompt package**. | `00`, `10`–`15`, `21` |

**Deviation from the skills (deliberate):** both interview skills normally stop and ask the user one question at a time / wait for confirmation after the summary. The inputs already existed (product plan, pitch deck, CollectiveOS report, Kuralvi mockup, organiser brief), so answers were taken from them and every remaining assumption is logged in [`19-decisions-adr.md`](19-decisions-adr.md#assumptions). The visual style was taken from the existing Kuralvi mockup (lavender/purple, rounded cards) rather than asked.

---

## Two products (v1.2)
An **Android app** (leader + member: voice-first, offline) and a **website** (leader / bookkeeper / café: clients & orders, payments & ledger, analytics, AI assistant), both in Flutter, styled from the green CollectiveOS mockups, named **Kuralvi**. Scope matrix: [`26`](26-app-and-website-scope.md). Member payments are a **real UPI handoff** to the leader's own UPI app, unlocked only after group approval.

## Locked stack (v1.1)
**Flutter** (Android app + Flutter Web dashboard, shared Dart packages) · **Python FastAPI** backend · **Groq** as the only cloud LLM/STT (server-side key) · on-device Tamil STT + Gemma SLM + Android TTS · **free tiers**: Neon, Render, Cloudflare Pages, FCM, GitHub Actions, Sentry. See `08`, `22`, `23`, `24`.

## Reading order

| # | File | What it answers | Level |
|---|---|---|---|
| 00 | [00-council-verdict.md](00-council-verdict.md) | Is this worth building, what will kill it, what to do first | Strategy |
| 01 | [01-product-spec.md](01-product-spec.md) | Users, problem, functional + non-functional requirements, capacity, scope | Spec |
| 02 | [02-hld-architecture.md](02-hld-architecture.md) | **High-level design**: components, data flow, hybrid local/cloud, scale evolution | HLD |
| 03 | [03-lld-design.md](03-lld-design.md) | **Low-level design**: modules, classes, state machines, algorithms, invariants, tests-first | LLD |
| 04 | [04-data-model.md](04-data-model.md) | SQLite (device) + Postgres (cloud) schema, indexes, idempotency | LLD |
| 05 | [05-api-spec.md](05-api-spec.md) | REST contracts: sync, AI, speech, payouts, dashboard | LLD |
| 06 | [06-ai-models-voice.md](06-ai-models-voice.md) | **Best model picks** for local + cloud STT / LLM / TTS, routing, benchmarks | HLD+LLD |
| 07 | [07-agent-design.md](07-agent-design.md) | Agent orchestrator, typed tools, approval gate, memory, recovery | LLD |
| 08 | [08-tech-stack.md](08-tech-stack.md) | Every technology with first-principles justification | HLD |
| 09 | [09-offline-sync.md](09-offline-sync.md) | Offline-first deep dive: op-log, queue, conflicts, 4 states | Deep dive |
| 10 | [10-user-flows.md](10-user-flows.md) | End-to-end flows as Mermaid diagrams | UX |
| 11 | [11-navigation.md](11-navigation.md) | Navigation maps, routes, deep links, back-stack rules | UX |
| 12 | [12-screens-member-app.md](12-screens-member-app.md) | Every member screen: layout, content, states, voice | UI |
| 13 | [13-screens-leader-app.md](13-screens-leader-app.md) | Every leader screen: layout, content, states, voice | UI |
| 14 | [14-screens-web-dashboard.md](14-screens-web-dashboard.md) | Every website page (Home, Clients & Orders, Payments, Analytics…) | UI |
| 15 | [15-design-system.md](15-design-system.md) | Tokens, Tamil typography, components, accessibility, motion | UI |
| 16 | [16-security-privacy.md](16-security-privacy.md) | Auth, RBAC, DPDP consent, threat model, mocks disclosure | Ops |
| 17 | [17-reliability-observability-deploy.md](17-reliability-observability-deploy.md) | Failure modes, metrics, alerts, deployment, rollback | Ops |
| 18 | [18-build-plan-and-tests.md](18-build-plan-and-tests.md) | Phased plan to 15 Dec, acceptance tests, golden fixtures | Plan |
| 19 | [19-decisions-adr.md](19-decisions-adr.md) | ADRs, assumptions, open questions | Plan |
| 20 | [20-demo-and-pitch.md](20-demo-and-pitch.md) | Demo script mapped to the judging criteria, Q&A prep | Pitch |
| 21 | [21-claude-code-prompts.md](21-claude-code-prompts.md) | Ready-to-paste build prompts per module | Build |
| 22 | [22-free-tier-infrastructure.md](22-free-tier-infrastructure.md) | Every free-tier service, limits, setup checklist | Ops |
| 23 | [23-groq-integration.md](23-groq-integration.md) | Groq LLM + Whisper STT: models, budget, client, prompts, tests | LLD |
| 24 | [24-project-structure.md](24-project-structure.md) | Flutter workspace (mobile + web) + Python server layout | Build |
| 25 | [25-planning-status.md](25-planning-status.md) | Planning completeness + what only the team can do next | Plan |
| 26 | [26-app-and-website-scope.md](26-app-and-website-scope.md) | App vs website module matrix, priorities, mockup mapping | Spec |

Companion file one level up: `../KURALVI_HYBRID_BUILD_PLAN.md` (the earlier day-by-day plan; `18` supersedes it where they differ).

## The product in one diagram

```mermaid
flowchart LR
    A["🎙️ Leader speaks order<br/>(Tamil, offline)"] --> B["🧮 Feasibility + costing<br/>loss warning"]
    B --> C["👥 Fair allocation<br/>leader approves"]
    C --> D["📈 Members report by voice"]
    D --> E{"⏱️ Behind schedule?"}
    E -- yes --> F["🔁 Reassignment proposal<br/>leader approves"] --> D
    E -- no --> G["📒 Deterministic ledger"]
    G --> H["🗳️ Group approval<br/>+ dispute window"]
    H --> I["💸 Pay via leader's UPI app<br/>recorded · member hears receipt"]
```

## Non-negotiables (repeat them everywhere)

1. **Money maths is deterministic code, never an LLM.** The LLM may extract and explain, never compute or decide.
2. **AI proposes, humans approve.** Anything that changes work, money, a buyer commitment or personal data needs an explicit human tap.
3. **The group approves every payout** (organiser boundary), and every member can **see and hear** her own record.
4. **Works with no internet.** Core loop runs on-device; cloud adds capability, never availability.
5. **Kuralvi never holds money**; payments happen in the leader's UPI app and are recorded. **Every mock is labelled** in the UI and README (UPI, WhatsApp, OTP, LokOS where simulated).
6. **One loop, done well**, beats fourteen modules done badly.

> The core tradeoff is: we accept the engineering cost of running speech and a small language model on low-end phones (and maintaining a mirrored deterministic engine on device and server) in exchange for a system that keeps working — and stays trustworthy about money — in villages where connectivity and literacy cannot be assumed.
