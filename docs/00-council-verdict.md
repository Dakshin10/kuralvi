# 00 — Council Verdict (SAAD Phase 1)

## 1.1 Framing

| | |
|---|---|
| **Core idea** | A voice-first, offline-first agentic assistant that runs an SHG's bulk order end to end — intake, costing, allocation, progress, delay recovery, ledger, group-approved payout. |
| **Target users** | SHG leader (runs orders, handles money); SHG members (artisans, often low literacy, shared/entry-level Android); bookkeeper / CRP; JanAI Café operator (assisted path). |
| **Problem** | Bulk orders across 10–15 home-based members are split verbally, tracked in notebooks, quality checked late, priced by guess (30–40% underpricing), and paid by estimate → lost margin, missed deadlines, rejected batches, distrust, attrition. |
| **Success** | Members earn more and on time; on-time delivery up; payout disputes down; zero orders accepted at a loss. Hackathon: shortlisted → win Theme 8 → pitch at GAVS. |
| **Constraints** | ~13 build days; team of 4 students; Tamil first; entry-level Android (target 4 GB RAM); intermittent connectivity; disclosed mocks allowed; must be *agentic* (multi-step, memory, recovery, approval). |

## 1.2 The five advisors

### 🔴 Architect — Technical feasibility
- **Feasible today?** Yes. On-device Tamil ASR exists as ~130 MB int8 ONNX packs; 1B-class LLMs run on 4 GB phones; Android has offline Tamil TTS.
- **Hardest problem:** reliable Tamil speech → *correct structured numbers* (quantity, days, rate, member names) on a low-end phone, in noisy homes, with code-mixing ("500 bags, 20 naal").
- **Breaks at 10×:** nothing technical at pilot scale; the real risk is *sync conflicts* once many phones edit the same order.
- **Debt risk from day one:** duplicating the payout engine on device (Dart) and server (Python) → drift. Mitigate with shared golden test fixtures.
- **Perf bottleneck:** cold-loading the local LLM (seconds) and RAM pressure with STT + LLM + Flutter simultaneously.
- **VERDICT:** Technical viability **HIGH** if the LLM is optional on the critical path.

### 🟡 Strategist — Market & product
- **Real problem?** Yes; it is the organisers' own field-derived statement.
- **Competitors:** LokOS (govt SHG bookkeeping — savings/loans, not production orders), eSARAS/ONDC/GeM (selling, not producing), Khatabook/myBillBook (generic ledgers), VastraApp (paid textile SaaS), other PS 8.1 teams (e.g. "Sahakari AI").
- **Better at:** the *middle* of the order lifecycle (split → track → recover → pay) by voice, offline, with group-visible fairness.
- **Revenue:** members pay ₹0; SRLMs/federations/NGOs license per active SHG; buyers pay for traceable fair-pay supply; banks pay for production-history-based credit.
- **Adoption driver:** first payout done live in a group meeting; *bringing orders* beats *tracking orders*.
- **MVP:** voice order → allocation → progress → delay → ledger → group approval. Everything else is roadmap.
- **VERDICT:** Market viability **MEDIUM-HIGH** (payer must be validated).

### 🔵 Security analyst
- **Top attack vectors:** (1) leader manipulates ledger or progress to capture money; (2) shared phone → member impersonation; (3) prompt injection / LLM hallucinating an amount.
- **Sensitive data:** names, phone numbers, earnings, bank/UPI handles, voice recordings.
- **Compliance:** DPDP Act 2023 (consent in her language, purpose limitation, right to erase); RBI rules (never hold funds).
- **If DB breached:** income data of low-income women exposed → encrypt at rest, minimise fields, no raw audio stored.
- **VERDICT:** Security risk **MEDIUM** — controllable with two-person approval, audit log, PINs, and LLM never touching money.

### 🟢 UX advocate
- **10-second test:** member must see *today's task* and *what she earned* without reading.
- **Biggest frustration:** ASR mishearing a number and silently saving it. → Always read back, always editable.
- **Accessibility gaps:** low literacy, low vision, small screens, noisy rooms, shared phones.
- **Emotional journey:** suspicion ("is the app cheating me?") → trust (hears her own line explained) → ownership (approves payout).
- **Most-needed pattern:** one giant mic + confirmation card + "Why?" button.
- **VERDICT:** UX viability **STRONG** if voice confirmation is never skipped.

### ⚫ Devil's advocate
- **Most likely death in 6 months:** groups don't get bulk orders often enough for a habit to form.
- **Wrong assumption:** that leaders *want* transparency. Some benefit from opacity.
- **Overlooked:** member phones are often the husband's/son's; she may not hold it during the day.
- **Worst case:** a wrong payout amount erodes trust permanently, in public.
- **Better existing solution:** notebook + trusted bookkeeper works "well enough" for small groups.
- **Competitor reaction:** LokOS adds an "order" module.
- **VERDICT:** **Modify it** — add order sourcing (buyer link) to the story, make member access work via shared phone + IVR roadmap, and make group approval real.

## 1.3 Peer review

- **Strongest point:** Devil's advocate on *order frequency* and *leader incentives* — these are business risks no tech solves.
- **Missed by Architect:** shared-phone identity (PIN profiles) is a security *and* UX requirement.
- **Missed by Strategist:** JanAI Café assisted path is a co-organiser expectation and a distribution channel.
- **Missed by all:** field evidence. The organisers explicitly expect teams to test the statement in the field.

## 1.4 Chairman synthesis

```
╔══════════════════════════════════════════════════════════════╗
║              🧠  SAAD COUNCIL VERDICT                        ║
╠══════════════════════════════════════════════════════════════╣
║  PROJECT: Kuralvi                                            ║
╠══════════════════════════════════════════════════════════════╣
║  ✅ AGREE: real, field-derived problem; voice + offline is   ║
║  the differentiator; money must be deterministic + approved. ║
╠══════════════════════════════════════════════════════════════╣
║  ⚔️  CLASH: Strategist wants the full 14-module platform in   ║
║  the pitch; Architect wants one loop only. → Demo one loop,  ║
║  pitch the 14 as roadmap.                                    ║
╠══════════════════════════════════════════════════════════════╣
║  🕳️  BLIND SPOTS: shared phones; leader incentives; order     ║
║  frequency; JanAI Café path; no field evidence yet.          ║
╠══════════════════════════════════════════════════════════════╣
║  🎯 RECOMMENDATION: Build the single loop fully offline on a ║
║  4 GB phone, with group approval and a loss warning. Treat   ║
║  the local LLM as an accelerator, not a dependency.          ║
╠══════════════════════════════════════════════════════════════╣
║  ⚡ FIRST THING: record 50 real Tamil order/progress phrases  ║
║  from 2–3 SHG members and benchmark 2 STT models on them.    ║
╠══════════════════════════════════════════════════════════════╣
║  📊 Viability: HIGH · Decision: PROCEED WITH CHANGES ·        ║
║     Confidence: 75%                                          ║
╚══════════════════════════════════════════════════════════════╝
```

### Changes adopted from the council (traced into other docs)
| Change | Where |
|---|---|
| Shared-phone profile picker + PIN | `12` M01, `16` |
| Group approval with member acknowledgement | `03` §6, `13` L09, `12` M09 |
| Costing + loss warning in demo | `03` §4, `13` L04, `20` |
| JanAI Café assisted mode | `13` L13, `01` FR-13 |
| Golden fixtures shared by Dart and Python ledgers | `03` §6.5, `18` |
| LLM optional on critical path (rules grammar fallback) | `06` §4, `07` §3 |
| Field validation day | `18` |
