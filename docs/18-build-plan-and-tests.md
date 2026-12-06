# 18 — Build Plan & Tests

Supersedes the schedule in `../KURALVI_HYBRID_BUILD_PLAN.md` where they differ. **Prototype deadline ~15 Dec is unverified — confirm on HackCulture.**

## 1. Team split (4 people)

| Owner | Area | Docs |
|---|---|---|
| **A — Mobile app** | Flutter app shell, Drift DB, op-log, sync worker, navigation, leader + member screens (12, 13), UPI intent | 03, 04, 09, 11–13 |
| **B — Voice & AI** | sherpa-onnx STT, rules grammar, flutter_gemma SLM, TTS, number verbaliser, benchmark | 06, 07 |
| **C — Backend & domain** | FastAPI, Postgres, sync API, Python domain mirror, golden fixtures, payments, clients, analytics, chat, search APIs | 03 §6, 04, 05, 16, 17 |
| **D — Website + design + pitch** | Flutter Web website (W01–W08), `kuralvi_ui` green design system shared with app, field calls, demo video, deck | 14, 15, 20, 24, 26 |

Domain engine (`domain/` Dart) is pair-owned by A + C because it must match Python.

## 2. Milestones (each has a demoable acceptance gate)

| Dates | Milestone | Acceptance gate (concrete, testable) |
|---|---|---|
| **2–3 Dec** | M0 Foundations | Repo + CI green; Flutter app boots to S01; Drift schema migrates; FastAPI `/healthz`; `shared/fixtures/golden` with 8 ledger fixtures committed; 50-phrase Tamil set recorded |
| **4–5 Dec** | M1 Deterministic core | Dart + Python pass all golden fixtures (CI parity job); allocation property test (1,000 cases) Σ = qty; costing tests T-COST-1..3 |
| **6–7 Dec** | M2 Local voice | On target phone: tap → transcript → rules parse → ConfirmCard for create_order & report_progress; benchmark table filled for ≥2 STT configs |
| **8–9 Dec** | M3 Agent loop | Proposals + ApprovalGate; monitor → delay alert → reassignment proposal → approve → allocation v2; TTS read-backs; case memory |
| **10–11 Dec** | M4 Offline + sync | Airplane mode: full loop on 2 phones; reconnect → server has all ops, no duplicates on replay; 4 sync states visible; conflict screen works |
| **12 Dec** | M5 Money & approval | Ledger publish → dispute → resolve → recompute → server verify; quorum gate; **UPI intent (app) + QR (web) → payment recorded, partial + balance**; member hears receipt |
| **13 Dec** | M6 Website + cloud | W02 Home, W03 Clients & Orders (+ details panel, create order), W05 Payments & Ledger working on real API; W07 Analytics + W08 AI Assistant if on schedule; W06 chat P1; cloud escalation with consent toggle; Groq primary→secondary model fallback; 429 handling |
| **14 Dec** | M7 Field + hardening | 2–3 SHG members try voice (record findings); fix top 5 issues; cheap-phone run; crash-free |
| **15 Dec** | M8 Submit | ≤3-min demo video, README (setup, disclosures, benchmark), architecture diagram, repo link on HackCulture |
| 16–26 Dec | Finale prep | Rehearse ×5; backup video; Q&A drill (`20`); polish |

## 3. Tests-first catalogue

### Domain (Dart + Python, from golden fixtures)
| ID | Behaviour |
|---|---|
| T-LED-1 | 500 × ₹70 = ₹35,000; Σ lines = pool; residual 0 |
| T-LED-2 | Partial acceptance (one member 110/120 accepted) |
| T-LED-3 | Advance deduction only with approval id; net ≥ 0 |
| T-LED-4 | Zero-unit member gets no line (or ₹0 line, per rule) |
| T-LED-5 | Reassignment mid-order pays by accepted units, not allocation |
| T-LED-6 | Dispute accepted (+5 units) → recompute changes only her line + totals |
| T-LED-7 | Percentage group fund with rounding residual → explicit rounding line |
| T-LED-8 | Canonical JSON hash identical Dart vs Python |
| T-ALLOC-1..5 | See `03` §5.2 |
| T-RE-1..3 | See `03` §5.4 |
| T-COST-1..3 | See `03` §4 |
| T-FC-1 | Forecast with 0 progress after 2 days → "no report" flag, not infinite ETA |
| T-Q-1 | Quorum false if approver == leader |
| T-Q-2 | Dispute withdraws member ack |

### NLU / voice
| ID | Behaviour |
|---|---|
| T-NLU-1 | Tamil number words: ஐநூறு→500, இருபது→20, ஐநூற்று இருபது→520 |
| T-NLU-2 | Code-mixed "500 bags 20 naal" → quantity 500, days 20 |
| T-NLU-3 | SLM output containing a number not in transcript → slot dropped |
| T-NLU-4 | Missing deadline → clarification question for that slot only |
| T-NLU-5 | Buyer price vs member rate ambiguity → asks |
| T-VOICE-1 | `speak_numbers(840000 paise)` → "எட்டாயிரத்து நானூறு ரூபாய்" |

### Sync / API / security
| ID | Behaviour |
|---|---|
| T-SYNC-1 | Same op pushed twice → second `duplicate`, state unchanged |
| T-SYNC-2 | Stale base_version → `STALE_VERSION` with current |
| T-SYNC-3 | 3 members' progress offline on 3 phones → all applied, commutative |
| T-SYNC-4 | Pull cursor never skips (server_seq monotonic) |
| T-SEC-1 | Member token GET another member's ledger line → 403 |
| T-SEC-2 | Payment without quorum → 409 `QUORUM_NOT_MET` with missing list |
| T-SEC-3 | 3 wrong PINs → lockout |
| T-PAY-1 | Same Pay tap sent twice → one payment record (idempotency key) |
| T-PAY-2 | Payment before quorum → 409 `QUORUM_NOT_MET` |
| T-PAY-3 | Partial ₹2,000 of ₹3,500 → status Partial, balance ₹1,500; overpayment → `OVERPAYMENT` |
| T-PAY-4 | UPI URI contains pa, pn, am (2 decimals), cu=INR, tn with order code |
| T-WEB-1 | Website numbers (owed, profit, progress) equal app numbers for the seed (same `kuralvi_domain`) |
| T-AN-1 | Contributions endpoint 403 for member role |

### End-to-end (manual script, recorded)
E2E-1 the full demo loop (`20`) on the target phone in airplane mode with final sync.

## 4. Definition of done
- [ ] All Must FRs (`01` §3) demonstrable
- [ ] CI: Dart tests, pytest, fixtures parity all green
- [ ] Benchmark table with real numbers in README
- [ ] Disclosures page + README section
- [ ] Field findings (even 2–3 conversations) written in `docs/field-notes.md`
- [ ] Demo video + backup video
- [ ] One product name everywhere: **Kuralvi**

## 5. Cut list (if behind schedule, cut in this order)
1. Web W09 Inventory, W10 audit UI, W06 chat, global search (keep APIs)
1b. Analytics → only KPI row + 1 chart
2. Cloud TTS (keep Android TTS)
3. Local SLM (rules-only is acceptable; say so)
4. Announcements
5. Lyzr integration (keep LangGraph + Groq chat, or remove panel)
**Never cut:** offline voice progress, deterministic ledger + tests, group approval, sync states, website Home + Clients & Orders + Payments.
