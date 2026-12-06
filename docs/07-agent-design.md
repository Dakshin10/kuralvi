# 07 — Agent Design

Organiser bar for Agentic AI: *pursues a goal over many steps, acts in external systems, keeps memory of the case, recovers when something fails, and seeks human approval before any action involving money, legal commitment or personal data.* This doc maps each of those to concrete design.

| Organiser expectation | Kuralvi mechanism |
|---|---|
| Multi-step goal | Goal = "deliver order X on time and pay everyone correctly"; orchestrator FSM runs from intake to payout over days |
| Acts in external systems | Sync API, notifications (sandbox SMS/WhatsApp), UPI payment handoff to the leader's UPI app (recorded after human confirmation), buyer extension message (drafted) |
| Case memory | `case_memory` table per order + full entity state; agent re-reads it on every monitor tick |
| Recovers from failure | STT/NLU fallback chain; tool retries; sync conflict resolution; delay → reassignment loop |
| Human approval | `Proposal` + `ApprovalGate`; quorum for payouts |

## 1. One agent, many skills (not nine services)
The product plan's nine "agents" are implemented as **tool groups** under one orchestrator, which keeps behaviour auditable and the code small.

| Product-plan agent | Implemented as |
|---|---|
| Voice & language | `voice/` + `nlu/` pipeline |
| Order intake | tools `parse_order`, `create_order_draft`, `confirm_order` |
| Costing & quote | `check_feasibility`, `cost_order`, `draft_quote` |
| Allocation | `propose_allocation` |
| Progress | `record_progress`, `get_progress` |
| Delay & risk | `monitor_order`, `propose_reassignment`, `draft_buyer_extension` |
| Quality *(roadmap)* | `record_qc` |
| Ledger & payout | `compute_ledger`, `publish_ledger`, `explain_line`, `open_dispute`, `resolve_dispute`, `record_approval`, `prepare_payment` |
| Growth *(roadmap)* | — |

## 2. Orchestrator (on-device, Dart FSM)

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Listening: mic tap / wake from screen
    Listening --> Understanding: end of speech
    Understanding --> Clarifying: missing/low-confidence slot
    Clarifying --> Understanding: user answers
    Understanding --> Planning: intent complete
    Planning --> AwaitingConfirm: read-back / proposal shown
    AwaitingConfirm --> Executing: user confirms (+PIN if money)
    AwaitingConfirm --> Understanding: user edits
    AwaitingConfirm --> Idle: user cancels
    Executing --> Speaking: tool result
    Speaking --> Idle
    Idle --> Monitoring: progress saved / daily tick
    Monitoring --> AwaitingConfirm: risk found → proposal
    Monitoring --> Idle: no risk
    Executing --> Recovering: tool error
    Recovering --> Executing: retry ok
    Recovering --> Idle: surface error + spoken apology
```

Server side mirrors **Monitoring** (daily job per active order) so the web dashboard and leader both see the same alerts even if the leader's phone is offline.

## 3. Tool contracts (typed, validated, logged)

Every tool: pure input → `Result`; writes only through `OpWriter`; returns either `Done` (read/low-risk) or `Proposal` (needs approval).

| Tool | Input | Output | Approval |
|---|---|---|---|
| `create_order_draft` | product, quantity, deadline, price, buyer? | Order(draft) | Confirm read-back |
| `check_feasibility` | order_id | capacity, est_days, feasible, shortfall | — |
| `cost_order` | order_id, bom[] | unit_cost, margin, LOSS/THIN/OK, suggested_price | — |
| `confirm_order` | order_id | Order(confirmed) | Leader tap |
| `propose_allocation` | order_id | Proposal<Allocation> | **Leader** |
| `record_progress` | order_id, member_id, units, date | ProgressEntry | Self read-back (operator: + member consent) |
| `monitor_order` | order_id | Risk report (+ alerts) | — |
| `propose_reassignment` | order_id | Proposal<Reassignment> | **Leader** |
| `draft_buyer_extension` | order_id, days | Proposal<Message> | **Leader** (sends via sandbox) |
| `compute_ledger` | order_id | Ledger(draft) | — (deterministic) |
| `publish_ledger` | ledger_id | Ledger(published), window start | **Leader** |
| `explain_line` | ledger_line_id, lang | text + audio | — |
| `open_dispute` | ledger_line_id, reason, claimed_units? | Dispute | Member PIN |
| `resolve_dispute` | dispute_id, accept/reject, note | updated ledger | **Leader** + recompute |
| `record_approval` | ledger_id, role, decision | Approval | PIN |
| `prepare_payment` | ledger_id, member_id, amount | UPI URI/QR (no money moves) | Quorum (server-checked); recording the payment is a human tap + PIN |

JSON schemas for tool inputs live in `shared/schemas/tools/*.json` and are used by (a) the local SLM output guard, (b) the cloud LLM tool-calling definition, (c) server validation — one contract, three consumers.

## 4. Memory
- **Case memory (per order):** compact turn log (user utterance transcript, extracted intent, tool calls, outcomes). Max 200 turns; older turns summarised deterministically ("Day 1–7: 230/500 bags, 1 reassignment").
- **Group memory:** members, capacities, past orders' pace (feeds forecast + rotation).
- **No long-term memory of conversations outside orders** (privacy).

## 5. Recovery matrix

| Failure | Detection | Recovery |
|---|---|---|
| STT empty/low conf | conf < τ | "மறுபடியும் சொல்லுங்கள்" (say again) → after 2 tries show keypad |
| Number not in transcript | guard | drop slot, ask that slot |
| SLM OOM / load fail | exception | disable SLM for session, rules only, log metric |
| Cloud timeout | 8 s | use local result or ask; never block UI |
| Tool validation error | `VALIDATION` | speak the specific problem ("deadline is in the past") |
| Stale proposal | data changed since creation | mark superseded, regenerate, tell leader "updated with new progress" |
| Sync rejected | `STALE_VERSION` | show both values, leader picks; audit both |
| Ledger mismatch | hashes differ | block release, show "Recheck needed", auto-open diff view on web |
| Payout txn fail | provider error | retry ×3 with backoff, same idempotency key; then "pending transfer" status read to member |

## 6. Safety rules (enforced in code, not prompts)
1. No tool that moves money is callable by an LLM. `prepare_payment` only builds a UPI request after server-checked quorum; the payment itself happens in the leader's UPI app and is recorded by a human.
2. LLM output never reaches the DB without schema validation + transcript number cross-check.
3. Proposals expire (allocation 24 h, reassignment 12 h) to avoid approving stale plans.
4. Prompt-injection surface: the only free text the LLM sees is the user's own transcript and our records; web chat tools are read-only.
5. All agent actions are labelled `actor_kind='agent'` in the audit log; humans see "Suggested by Kuralvi, approved by Meena at 10:05".

## 7. Cloud coordinator (web — LangGraph + Groq; Lyzr optional)
- Use case on dashboard: "How is our order progressing?", "Suggest a plan to meet the deadline", "Summarise this month's earnings" (as in mockup).
- Default backend: **LangGraph** in `server/app/ai/chat.py` using **Groq** tool calling. Optional: a **Lyzr** agent (sponsor) calling the same read-only tools as HTTP actions, behind `LYZR_ENABLED`. Same tool schemas either way.
- "Suggest a plan" returns a `Proposal` that appears on the leader's phone for approval — the chat can never apply it.
