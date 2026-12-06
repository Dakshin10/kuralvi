# 03 — Low-Level Design (LLD)

Method (system-design-interview LLD framework): for each non-trivial module define **state, behaviour, invariants**, then **correctness tests before code**. Prefer composition; keep pure functions for all money/time logic.

## 1. Module map

Paths follow `24-project-structure.md` (`apps/mobile/lib/…`; `domain/` lives in `packages/kuralvi_domain` so the web dashboard reuses it).

```
apps/mobile/lib/├── app/                      # bootstrap, DI, router, theme, l10n
├── core/
│   ├── db/                   # Drift tables, DAOs, migrations
│   ├── oplog/                # Op model, OpWriter, idempotency
│   ├── sync/                 # SyncWorker, conflict handler
│   ├── auth/                 # profiles, PIN, JWT store
│   └── audit/                # AuditWriter (append-only)
├── voice/
│   ├── recorder.dart         # mic, VAD, 16 kHz mono PCM
│   ├── stt/                  # SttEngine (interface) → LocalStt, CloudStt
│   ├── tts/                  # TtsEngine → AndroidTts, CloudTts
│   └── speak_numbers.dart    # Tamil number/currency verbaliser
├── nlu/
│   ├── grammar/              # rules: intents + slot regex (ta/en/code-mixed)
│   ├── slm/                  # LocalSlm (flutter_gemma/LiteRT-LM), JSON schema guard
│   ├── cloud_nlu.dart
│   └── nlu_router.dart       # tiered routing (02 §D.4)
├── agent/
│   ├── orchestrator.dart     # FSM: understand→plan→approve→execute→monitor
│   ├── tools/                # typed tools (07)
│   ├── proposals.dart        # Proposal<T> model + approval gate
│   └── case_memory.dart
├── (domain → packages/kuralvi_domain)  # PURE Dart, shared with dashboard_web, 100% unit-tested
│   ├── money.dart            # Paise value type
│   ├── capacity.dart
│   ├── costing.dart
│   ├── allocation.dart
│   ├── forecast.dart
│   ├── reassignment.dart
│   └── ledger.dart
└── features/                 # screens per role (12, 13)
    ├── member/ leader/ assisted/ shared/

server/app/
├── main.py  config.py  deps.py
├── auth/  groups/  sync/  domain/ (python mirror)  ai/  speech/  payouts/  dashboard/  audit/
└── tests/fixtures/golden/    # SHARED with mobile/test/golden (git submodule or copied by script)
```

## 2. Core value types

```dart
/// All money is integer paise. No doubles anywhere in domain/.
final class Paise { final int v; const Paise(this.v); /* +, -, *int, compare */ }

enum Role { leader, member, approver, operator }
enum OrderStatus { draft, confirmed, allocated, inProgress, completed, delivered, cancelled }   // production pipeline
enum BuyerPaymentStatus { unpaid, advance, partial, paid }                                      // pipeline "Paid" step
enum PayoutStatus { notReady, ledgerReady, approved, partiallyPaid, paid }                       // member payouts
enum MemberPaymentStatus { pending, partial, paid }
enum SyncState { savedLocally, queued, synced, delivered }   // 09
```

Invariants:
- `Paise` never constructed from `double`; rounding only in `ledger.dart` via documented rule (§6.3).
- Quantities are non-negative `int`. Dates are local `DateOnly` (group timezone IST).

## 3. Order lifecycle (state machine)

```mermaid
stateDiagram-v2
    [*] --> draft: voice/form intake
    draft --> confirmed: leader confirms read-back
    draft --> cancelled
    confirmed --> allocated: allocation proposal approved
    allocated --> inProgress: first progress entry
    inProgress --> inProgress: progress / reassignment approved
    inProgress --> completed: Σ accepted ≥ quantity OR leader closes
    completed --> ledgerReady: ledger computed + server verified
    ledgerReady --> ledgerReady: dispute resolved → recompute
    ledgerReady --> approved: quorum reached & no open disputes
    approved --> paid: payout transfer success (simulated)
    approved --> approved: transfer retry
    confirmed --> cancelled
    allocated --> cancelled
```

UI pipeline (mockup) = `New(confirmed/allocated) → In Progress → Completed → Delivered → Paid(buyer)`; member payout status runs in parallel (`PayoutStatus`).

Transition guard rules (enforced in `domain/` and re-checked on server):
- `→ allocated` requires Σ allocation = order quantity.
- `→ approved` requires ledger `verified=true` (server recompute matched), `open_disputes=0`, approvals satisfy quorum (§6.6).
- Member payment records (`payout_txns`) may be created only when `PayoutStatus ≥ approved`; Σ paid per member ≤ net owed; partial allowed.
- Recording a UPI payment is a human action (leader/approver PIN), never an agent action.

## 4. Costing (`costing.dart`) — FR-02

```
unit_material_cost = Σ bom_line.qty_per_unit × bom_line.unit_price
labour_per_unit    = rate_per_unit (piece-rate rule)
overhead_per_unit  = (transport + other_fixed) / quantity
group_fund_per_unit= order_value × group_fund_pct / quantity
unit_cost          = material + labour + overhead + group_fund
offered_per_unit   = order_value / quantity
margin_per_unit    = offered_per_unit − unit_cost
LOSS  if margin_per_unit < 0
THIN  if 0 ≤ margin_per_unit < min_margin_pct × unit_cost   (default 10%)
suggested_price    = ceil_to_rupee(unit_cost × (1 + target_margin_pct))
```
Tests first:
- T-COST-1 ₹50,000/500 bags, materials ₹12,000, other ₹3,000, rate ₹70 → unit_cost ₹100, margin 0 → THIN (fund 0%).
- T-COST-2 offered ₹40,000 same costs → LOSS, shortfall ₹10,000 shown.
- T-COST-3 quantity 0 → validation error, not divide-by-zero.

## 5. Capacity, allocation, forecast, reassignment

### 5.1 Capacity
`capacity_i = daily_rate_i × available_days_i(deadline)` where `available_days` excludes member's blocked dates and group holidays. `group_capacity = Σ capacity_i`. Feasible if `group_capacity ≥ quantity × safety (1.1)`.

### 5.2 Allocation algorithm (deterministic, explainable)
Largest-remainder proportional split with fairness cap:
```
1. eligible = members with capacity_i > 0 and opted-in
2. raw_i   = quantity × capacity_i / Σ capacity
3. cap_i   = min(capacity_i, fairness_cap × quantity)   # default 0.15 for 15 members (no one gets >15%)
4. base_i  = min(floor(raw_i), cap_i)
5. distribute remaining units one by one to members with largest (raw_i − base_i),
   tie-break: fewer units in last 3 orders (rotation), then member_id
6. assert Σ base_i == quantity  else INFEASIBLE(shortfall)
7. reason_i = template("{name}: {daily_rate}/day × {days} days = {capacity}; given {units}")
```
Output: `Proposal<Allocation>` (never auto-applied).
Tests first: T-ALLOC-1 Σ = quantity always (property test, 1,000 random groups); T-ALLOC-2 no member > capacity; T-ALLOC-3 determinism (same input → same output); T-ALLOC-4 infeasible returns shortfall; T-ALLOC-5 rotation tie-break.

*(Roadmap: OR-Tools CP-SAT for multi-stage cutting/stitching splits on server.)*

### 5.3 Forecast & delay detection
```
pace_i      = completed_i / max(1, days_elapsed)          # or EWMA of last 3 days if ≥3 entries
eta_days_i  = ceil((allocated_i − completed_i) / max(pace_i, ε))
finish_i    = today + eta_days_i
risk_i      = finish_i > deadline ? (finish_i − deadline) days late : 0
order_risk  = max(risk_i)
alert if order_risk ≥ 1 day  OR  member has no report for 2 days
```
Monitor runs: on every progress save, and daily at 08:00 local (WorkManager).

### 5.4 Reassignment proposal
```
deficit_i = max(0, remaining_i − pace_i × days_left)        # units i will not finish
donors    = members with spare_j = capacity_left_j − remaining_j > 0, sorted by spare desc
move deficit greedily to donors (≤ spare_j each), whole units
reason    = "Kavitha can finish ~35 of 50 remaining. Move 15: Meena K. +8 (has 2 free days), Revathi V. +7."
```
Tests first: T-RE-1 Σ allocation unchanged after reassignment; T-RE-2 no donor exceeds capacity; T-RE-3 if Σ spare < deficit → propose partial + "ask buyer for extension" message (needs approval).

## 6. Ledger engine (`ledger.dart` + `server/app/domain/ledger.py`)

### 6.1 Rules (agreed before work starts, stored per order, versioned)
```json
{ "rule_type": "piece_rate", "rate_paise": 7000,
  "group_fund_pct": 0, "leader_stipend_paise": 0,
  "bonus": null, "deductions_allowed": ["advance"],
  "rounding": "floor_to_rupee_remainder_to_group_fund" }
```

### 6.2 Computation
```
for each member i:
  gross_i       = accepted_units_i × rate
  deductions_i  = Σ authorised_deductions_i  (only types in deductions_allowed, each with approval_id)
  bonus_i       = rule-defined only
  net_i         = max(0, gross_i − deductions_i + bonus_i)
pool            = order_value − materials − other_expenses − group_fund − leader_stipend
reconcile: Σ gross_i must be ≤ pool; residual = pool − Σ gross_i → group fund line (explicit)
```

### 6.3 Rounding
All values already in paise; rates are whole paise. If a percentage rule creates fractions: floor each member to the rupee, residual paise → explicit "Rounding to group fund" line. Never hidden.

### 6.4 Explanation (deterministic template, LLM may only paraphrase)
`"நீங்கள் {units} பைகள் செய்தீர்கள். ஒரு பைக்கு ₹{rate}. மொத்தம் ₹{gross}. முன்பணம் ₹{advance} கழிக்கப்பட்டது. உங்களுக்கு ₹{net}."`
(You made {units} bags. ₹{rate} per bag. Total ₹{gross}. Advance ₹{advance} deducted. You get ₹{net}.)

### 6.5 Dual implementation guard
- Golden fixtures: `fixtures/golden/ledger_*.json` = `{input, expected_lines, expected_totals}`.
- CI runs fixtures against **Dart** and **Python**; both must match byte-for-byte on totals.
- At runtime the server recomputes from synced inputs and sets `ledger.verified = (hash_device == hash_server)`. Mismatch → payout blocked + alert.

Required fixtures: reconciled example (500 × ₹70 = ₹35,000); partial acceptance; rejected units; advance deduction; zero-unit member; reassignment mid-order; dispute correction (+5 units); percentage group fund with rounding residual.

### 6.6 Group approval quorum (default, configurable per group)
```
payout_release_allowed =
     ledger.verified
 AND open_disputes == 0
 AND dispute_window_closed           (default 48 h; demo 2 min)
 AND approved_by(leader)
 AND approved_by(second_approver ≠ leader)
 AND member_acks ≥ ceil(0.5 × members_with_lines)   # "I heard my amount and agree"
```
A member's dispute automatically withdraws her ack. Silence ≠ agreement (ack is explicit).

## 7. Proposal & approval gate (`agent/proposals.dart`)

```dart
sealed class Proposal<T> {
  final String id; final String kind; final T payload;
  final List<String> reasons;           // plain language, Tamil + English
  final Set<Role> approverRoles; final DateTime expiresAt;
  ProposalStatus status;                // pending|approved|rejected|expired|superseded
}
```
- Created only by tools; **executed only by `ApprovalGate.approve(proposalId, approverProfileId, pinVerified)`**.
- Superseded when underlying data changes (e.g., new progress after reassignment proposal was made) → regenerated.
- Every state change → audit row.

## 8. Op-log write path (`core/oplog`)

```
OpWriter.write(entity, entityId, opType, payload):
  BEGIN TRANSACTION
    apply change to entity table (version += 1)
    insert op_log(op_id=uuidv7, device_id, profile_id, entity, entity_id,
                  base_version, op_type, payload_json, created_at, state='savedLocally')
    insert audit_log(...)
  COMMIT  (fsync)
  notify SyncWorker
```
Invariant: an entity change without an op row is impossible (single code path).

## 9. Voice pipeline (device)

```mermaid
sequenceDiagram
    participant U as User
    participant UI as Mic UI
    participant R as Recorder+VAD
    participant S as LocalStt
    participant N as NluRouter
    participant O as Orchestrator
    participant T as TTS
    U->>UI: tap mic
    UI->>R: start (16 kHz mono)
    R-->>UI: live level meter
    U->>UI: speaks, stops (or VAD 1.2 s silence)
    R->>S: PCM buffer (≤ 15 s)
    S-->>N: text + confidence
    N->>N: rules → SLM → (cloud)
    N-->>O: Intent{type, slots, confidence}
    O->>UI: confirmation card
    O->>T: speak read-back
    U->>UI: "ஆம்" / tap ✓  (or edit)
    UI->>O: confirm → execute tool → save
    O->>T: "சேமிக்கப்பட்டது" (saved)
```

## 10. Error handling conventions
- Domain returns `Result<T, DomainError>`; no exceptions for business rules.
- `DomainError` codes: `INFEASIBLE`, `VALIDATION`, `STALE_VERSION`, `NOT_AUTHORISED`, `LEDGER_MISMATCH`, `QUORUM_NOT_MET`.
- UI maps each code to a Tamil + English message and a spoken line.

## 11. Patterns used (and why)
| Pattern | Where | Why |
|---|---|---|
| Strategy | `SttEngine`, `TtsEngine`, `NluEngine` | Swap local/cloud without touching callers |
| Chain of responsibility | `NluRouter` tiers | Cheap first, expensive last |
| Command | Ops in op-log | Replayable, idempotent sync |
| State machine | Order lifecycle, orchestrator | Illegal transitions impossible |
| Repository | DAOs | Keep Drift out of domain |
| Pure functions | `domain/` | Testable, mirrorable in Python |

## 12. Test plan per module (write these first)
See `18-build-plan-and-tests.md` §3 for the full list and acceptance gates.
