# 20 — Demo Script & Pitch Mapping

## 1. Judging map (official two dimensions)

| Criterion | Evidence we show | Demo step / slide |
|---|---|---|
| **Technical: architecture** | Hybrid local/cloud diagram; op-log sync; deterministic mirror engine | Slide 5; step 7 |
| **Technical: quality of AI** | Measured Tamil benchmark (WER, slot accuracy, P95 latency on a ₹8–10k phone) | Slide 6; step 1 |
| **Technical: working prototype** | Live airplane-mode loop | Steps 1–7 |
| **Technical: innovation** | Offline Tamil voice agent with approval gate + group quorum | Steps 4, 6 |
| **Entrepreneurial: problem relevance** | PS 8.1 pains + field quotes | Slide 2 |
| **Market** | ~SHG ecosystem (LokOS-scale, crores of members); production-SHG segment | Slide 8 |
| **Business model** | ₹0 for members; SRLM/federation licence per SHG; buyer traceability; credit referral (hypotheses) | Slide 9 |
| **Scalability** | Modular monolith → 1000× path; model tiers; café side-loading | Slide 10 |
| **Job creation** | Leaders earn more via correct pricing; café operators earn per assisted session; CRPs as trainers | Slide 9 |

## 2. Live demo (≈ 4 minutes) — two phones + laptop dashboard

| # | Time | Action | What judges should notice |
|---|---|---|---|
| 0 | 0:00 | Show both phones **in airplane mode** | "No internet from here on." |
| 1 | 0:15 | Leader (Meena) taps "Speak to your SHG Assistant": "ஐநூறு பை ஆர்டர், இருபது நாளில், பைக்கு நூறு ரூபாய்" | Transcript + Understood Order card + spoken read-back |
| 2 | 0:45 | Feasibility & costing → **🟠 thin margin / 🔴 loss** warning, suggested ₹110 | Solves the 30–40% underpricing pain |
| 3 | 1:15 | Allocation proposal with reasons → Approve (PIN) | AI proposes, human approves |
| 4 | 1:40 | Member phone (Lakshmi): "நான் இன்று 20 பை முடிச்சுட்டேன்" → saved 📱 ; fast-forward seed → **Kavitha behind by 15** → Delay Alert → View Suggestion → approve | Agent monitors and recovers |
| 5 | 2:20 | Close order → ledger → Lakshmi taps "Why?" and **hears** her ₹ amount explained | Every member sees and hears her record |
| 6 | 2:50 | Payments tab: approval strip (leader ✓, Selvi ✓, members 9/15 ✓) → Pay buttons unlock | Group approves every payout |
| 7 | 3:15 | Turn airplane mode **off** → states animate 📱→⏳→☁️✓; laptop dashboard updates; ledger "Phone = Server ✓"; on the **website** Payments page: Pay via UPI → QR → scan with phone → payment recorded → Lakshmi's phone says "₹2,800 paid" | Offline-first, verified money, real UPI handoff |
| 8 | 3:40 | Website tour (20 s): Home KPIs → Clients & Orders details panel (profitability, pipeline) → Analytics → Generate report | Business depth for entrepreneurial score |
| 9 | 4:00 | One line: "The phone part ran on a 4 GB phone without internet; the website gives leaders and federations the full picture." | Close |

Backup: recorded video of the same script; seed reset command.

## 3. Deck outline (10–12 slides)
1. Title — Kuralvi: every member paid fairly, in her own voice.
2. Problem (PS 8.1) + 2 field quotes + the 30–40% underpricing stat (cite organiser brief).
3. Who we serve (leader, member, approver, café operator) + device reality.
4. The loop (one diagram, from README).
5. Architecture: phone-first hybrid (from `02` D.2) + "money is code, never AI".
6. AI quality: benchmark table (real numbers).
7. Trust: approval gate, group quorum, audit, disclosures.
8. Market & competition: LokOS / eSARAS / generic ledgers vs Kuralvi's "middle of the order".
9. Business model + jobs (hypotheses labelled).
10. Roadmap: 14 modules, IVR, P2P sync, ONDC/GeM, credit history.
11. Pilot plan: 1 partner, 50–100 SHGs, metrics.
12. Team + ask.

## 4. Q&A drill (likely questions from founders/investors/industry)

| Question | Answer (short) |
|---|---|
| Why not just use LokOS? | LokOS digitises SHG savings/loans; it doesn't run a production order. We'd sync group/member data with it (roadmap). |
| What if the AI mishears 50 as 15? | It never saves without read-back; numbers must appear in the transcript; members can dispute; money is computed by code. |
| Who pays? | Members never. Hypothesis: SRLMs/federations per active SHG; buyers for fair-pay traceability. Validating in pilot. |
| What stops the leader cheating? | Second approver ≠ leader, member acknowledgement quorum, member hears own line, append-only audit. |
| Feature phones? | IVR + assisted mode via bookkeeper/JanAI Café (roadmap + L13 today). |
| Why local models — cloud is cheaper? | No connectivity at the moment of work; privacy; zero per-query cost at scale. Cloud used when available. |
| How accurate is Tamil ASR? | Show benchmark slide; explain confirmation loop. |
| Scale? | Single Postgres handles 1000× pilot; phones do the heavy compute. |
| Is UPI real? | No — simulated and labelled; real version uses an RBI-regulated payment aggregator; we never hold funds. |
| Field validation? | Present notes from the conversations held (only claim what was done). |
