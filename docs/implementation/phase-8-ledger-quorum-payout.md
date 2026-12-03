# Phase 8 — Ledger, Disputes, Quorum & Simulated Payout (`M5`)

**Goal:** Deliver end-to-end deterministic payout ledger computation on device, dispute resolution, server-authoritative hash verification (`LEDGER_MISMATCH`), two-person + member-acknowledgement quorum (`QUORUM_NOT_MET`), and online-only `SIMULATED_UPI` payout release (`FR-07..10`, `M5`).

---

## 1. Server Implementation (`server/app/`)

### Payouts Boundary (`server/app/payouts/simulated_upi.py`)
- **`SimulatedUpiAdapter`**:
  - Generates deterministic fake `SIM_UPI_*` references with configurable `failure_rate`, `timeout_seconds = 10.0`, and up to **3 retries** sharing the exact same `idempotency_key` (`{ledger_id}:{rule_version}`).
  - Transitions batch status through `queued -> processing -> done | partial | failed`.
  - Never stores real VPAs and embeds `"Simulated — no real money moved."` in every response and transaction record.

### Ledger & Release Service (`server/app/ledger/`)
- **`POST /v1/ledgers/{id}/verify`** (idempotent): compares `device_result_hash` with `server_result_hash`, persists both versions, increments `ledger_mismatch_total` on mismatch, and returns `409 LEDGER_MISMATCH`.
- **`auto_recompute_order_ledger_if_exists`** hooked into `server/app/sync/service.py` after `progress_entry`, `ledger`, `ledger_line`, `payout_rule`, and `bom_line` ops apply.
- **`GET /v1/orders/{id}/ledger`** & **`GET /v1/ledgers/{id}/lines/{member_id}`**: role-scoped (`T-SEC-1`: members can read only their own lines; `403` for another member).
- **`POST /v1/ledgers/{id}/release`**: online-only atomic transaction checking:
  1. Idempotent replay on `ledger_id:rule_version`
  2. `verified == True` (else `409 LEDGER_MISMATCH`)
  3. Zero open disputes, dispute window closed, leader approval, distinct second approver (`T-Q-1`), and member acks `>= ceil(0.5 * members_with_lines)` with open disputes withdrawing acks (`T-Q-2`), else `409 QUORUM_NOT_MET` with `details.missing` (e.g., `["approver", "member_acks: 0/1"]`).
  4. Executes `SimulatedUpiAdapter`, persists `PayoutBatch`/`PayoutTxn`, transitions `Ledger.status = "paid"`, and appends immutable audit entry.
- **Dashboard Read Models (`W06` / `W07`)**: `GET /v1/dashboard/ledgers` (pool waterfall inputs, quorum counts, payout batch table) and `GET /v1/payout-batches/{id}`.

### Observability (`server/app/observability.py`)
- Added `ledger_mismatch_total`, `ledger_verify_latency_ms`, `payout_release_total{result}`, and `payout_txn_fail_total`.

---

## 2. Shared API Client (`packages/kuralvi_api`)
- Added `ledger_dto.dart` (`OrderLedgerDto`, `LedgerVerifyDto`, `QuorumStatusDto`, `PayoutBatchDto`, `PayoutTxnDto`) and `ledger_api_client.dart` (`LedgerPayoutGateway`, `DioLedgerPayoutClient`), exported via `kuralvi_api.dart`.

---

## 3. Mobile Device Implementation (`apps/mobile`)
- **Database, `OpWriter` & `RoleScopedRepository`**:
  - Added ledger-line updates, approval uniqueness `(ledgerId, profileId, roleAtApproval)`, `withdrawMemberAckForDispute`, `markLedgerVerifiedFromServer`, `saveSimulatedPayoutBatch`, `markPayoutReceiptSpoken`, and role-scoped `getPayoutTxnsForMember` (`T-SEC-1`).
- **Agent Tools (`apps/mobile/lib/core/agent/tools.dart`)**:
  - `computeLedgerTool` aligned with server BOM/snapshot/deductions/rule math (recomputing existing draft/published ledgers and rejecting disallowed/unapproved deductions).
  - `publishLedgerTool` reading `Group.settingsJson['dispute_window_seconds']` (demo 2 min / prod 48 h).
  - `openDisputeTool` (`voice_transcript`, self-only check, withdraws prior `member_ack`).
  - `resolveDisputeTool` (`accept` appends progress adjustment and recomputes **only** the disputed member's line + totals while resetting `verified = false`; `reject` requires a non-empty note).
  - `recordApprovalTool` permitting `Role.member` (`member_ack`), `Role.leader`, and `Role.approver` with `T-Q-1` distinct-approver check.
  - `AgentToolExecutor.isPaceAnomaly` flagging entries exceeding `2x` daily rate or allocated capacity.
- **Screens (`L08`, `L09`, `M06–M09`) & Router (`apps/mobile/lib/app/router.dart`)**:
  - `L08LedgerDisputesScreen` (`/l/orders/:id/ledger`): pool card, `"Σ members = ₹..."`, `"Phone = Server ✓"` / `"Recheck needed"`, pace-anomaly badge, dispute accept/reject-with-note.
  - `L09PayoutApprovalScreen` (`/l/orders/:id/payout`): Approver Mode, `QuorumChecklist`, offline `"Connect to release"` guard, online `SIMULATED_UPI` release.
  - `M06MyEarningsScreen` (`/m/earnings`): auto-speaks deterministic explanation when Published; renders & speaks simulated UPI receipt via `speakNumbers` and records `receiptSpokenAt`.
  - `M07WhyAmountScreen` (`/m/earnings/:lineId`), `M08DisputeScreen` (`/m/earnings/:lineId/dispute`), `M09AgreePayoutScreen` (`/m/earnings/:ledgerId/agree`).

---

## 4. Tests
- `server/tests/test_ledger_payout_api.py` (`T-LED-1..8`, mismatch blocking, sync auto-recompute, `T-Q-1`, `T-Q-2`, `T-SEC-1`, `T-SEC-2`, `T-PAY-1`, `SimulatedUpiAdapter` 3x retries, W06/W07 read models).
- `packages/kuralvi_api/test/kuralvi_api_test.dart` (`DioLedgerPayoutClient` verify, release, and `QUORUM_NOT_MET` mapping).
- `apps/mobile/test/features/phase8_ledger_payout_test.dart` (`M5` full loop + deduction/pace checks + `200%` text scale across all 6 Phase 8 screens).
