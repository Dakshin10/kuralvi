# 25 — Planning Status: What's Done, What Only You Can Do

**Status (2 Dec 2026, v1.2): design planning is complete for both the Android app and the website.** Remaining items need real-world input (people, phones, organisers), not more documents.

## 1. Completeness check (skill checklists)

| Area (from the three skills) | Status | Doc |
|---|---|---|
| Context & goals, users, success metrics | ✅ | 01 |
| Functional requirements (IDs) + scope cut | ✅ | 01 |
| Non-functional requirements (quantified) | ✅ | 01 §5 |
| Capacity estimates / anti-FAANG check | ✅ | 01 §6 |
| Council stress-test (5 advisors + verdict) | ✅ | 00 |
| High-level design + diagrams | ✅ | 02 |
| Low-level design: modules, state machines, algorithms, invariants | ✅ | 03 |
| Data model, indexes, idempotency, retention | ✅ | 04 |
| API contracts, errors, validation | ✅ | 05 |
| AI models: local + cloud, routing, benchmark protocol | ✅ | 06, 23 |
| Agent design (goal, tools, memory, recovery, approval) | ✅ | 07 |
| Tech stack (Flutter + Python + Groq), justified | ✅ | 08 |
| Offline sync deep dive | ✅ | 09 |
| User flows | ✅ | 10 |
| Navigation + routes + deep links | ✅ | 11 |
| Every screen: layout, content, voice, states | ✅ | 12, 13, 14 |
| Design system (tokens, Tamil type, components, a11y) | ✅ | 15 |
| Security, privacy, DPDP, mocks disclosure | ✅ | 16 |
| Failure modes, observability, deploy, rollback | ✅ | 17 |
| Build plan + tests-first catalogue + cut list | ✅ | 18 |
| ADRs, assumptions, open questions | ✅ | 19 |
| Demo script + judging map + Q&A | ✅ | 20 |
| Build prompts for Claude Code | ✅ | 21 |
| Free-tier infrastructure | ✅ | 22 |
| Groq integration | ✅ | 23 |
| Repo / project structure | ✅ | 24 |
| App + website scope matrix, mockup mapping | ✅ | 26 |
| Website pages (Home, Clients & Orders, Payments, Analytics, AI Assistant, Chat) | ✅ | 14 |

## 2. Not plannable on paper — your actions

| # | Action | Why it matters | By |
|---|---|---|---|
| 1 | **Confirm deadline, submission format and IP terms** (HackCulture dashboard / tech4bharath@rvce.edu.in) | The whole schedule depends on it | 3 Dec |
| 2 | **Confirm team roster = 4 students** | Organiser rule | 3 Dec |
| 3 | **Create accounts** (Groq, Neon, Render, Cloudflare, Firebase, Sentry) — checklist in `22` §4 | Free tiers need sign-up; Groq key goes in Render env only | 3 Dec |
| 4 | **Record the 50-phrase Tamil set** with 2–3 real SHG members (or women relatives as a first proxy) | Benchmark + few-shot examples + field evidence | 4–6 Dec |
| 5 | **Borrow the cheapest Android phone** you can (note RAM/model) | Proves "works on entry-level phones" | 6 Dec |
| 6 | **Run the benchmark** (`06` §5) and lock the STT/SLM picks (ADR-06/07) | Judges score measured AI quality | 7 Dec |
| 7 | **Check model licences** you redistribute (IndicConformer, Gemma terms, any TTS) | Avoid IP issues at demo | 7 Dec |
| 8 | **Field validation** — 2–3 SHG conversations; write `docs/field-notes.md` | Organisers explicitly expect field work | by 14 Dec |
| 9 | **Confirm assumptions A1–A10** in `19` | Several defaults (quorum, phone tier) come from them | 3 Dec |
| 10 | **Decide name + colours**: plan uses name *Kuralvi* with the green CollectiveOS look (ADR-15/19) | Deck, app and website must match | 3 Dec |
| 11 | **Test UPI intent** with GPay / PhonePe / Paytm on a real phone paying a personal UPI ID (₹1) | Some apps restrict intent payments; decides intent vs QR vs simulated for the demo | 6 Dec |
| 12 | **Fix mockup details for the deck**: purple allocation screen (3 names vs 15 members); "Secure payment via UPI (NPCI)" wording; leaderboard → "Member contributions" | Avoid over-claiming / shaming | before deck |

## 3. Start building
Open the repo in Claude Code and run prompt **P0** from `21`, then P1 → P13 in order. Each prompt names the docs it depends on and its acceptance tests.
