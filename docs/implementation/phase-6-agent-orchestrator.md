# Phase 6 (M3 Agent Core) — Orchestrator FSM, Typed Tools, Proposals & Monitor

**Commit:** `ca4f8ea` (`feat(agent,mobile): implement Phase 6 orchestrator/monitor and Phase 7A-7B onboarding, member, and leader workflows`)

## 1. Objective
Implement the deterministic, offline-capable M3 agent layer (`docs/07`, `docs/03`, `docs/19` ADR-09/10/23): a 10-state finite state machine (`OrchestratorFsm`), all 16 typed domain tools writing exclusively via `OpWriter`, PIN-gated expiring proposals (`ApprovalGate`), bounded per-order conversational memory (`CaseMemoryService`), bilingual recovery prompts (`AgentRecovery`), proactive order delay monitoring (`OrderMonitor`), and debug-only demo simulation controls (`DemoSimulationService`).

## 2. Tech & Architecture Added
- **Dependency alignment (`docs/08-tech-stack.md`):** Zero new pub/PyPI packages required; builds on existing `workmanager` (`WorkmanagerMonitorScheduler`), `kuralvi_domain`, `OpWriter`, `PinAuthService`, and Drift SQLCipher tables (`proposals`, `delay_alerts`, `case_memories`, `audit_logs`).
- **Cloud Safety Enforcement:** `AgentToolExecutor.cloudToolSchemaManifest()` strictly excludes every money tool (`cost_order`, `compute_ledger`, `publish_ledger`, `open_dispute`, `resolve_dispute`, `record_approval`, `request_release`) and rejects LLM invocations (`actor.fromLlm == true`) targeting money tools.

## 3. Modules & Features Added
- **Orchestrator Finite State Machine (`apps/mobile/lib/core/agent/orchestrator.dart`):**
  - Implements the exact 10 `OrchestratorState` states (`idle`, `listening`, `understanding`, `clarifying`, `planning`, `awaitingConfirm`, `executing`, `speaking`, `monitoring`, `recovering`) with explicit legal transition enforcement (`DomainErrorCode.validation` on invalid transitions).
  - Guarantees no database mutations occur until explicit human confirmation triggers `executing`.
- **16 Typed Domain Tools (`apps/mobile/lib/core/agent/tools.dart`):**
  - Implements `create_order_draft`, `check_feasibility`, `cost_order`, `confirm_order`, `propose_allocation`, `record_progress`, `monitor_order`, `propose_reassignment`, `draft_buyer_extension`, `compute_ledger`, `publish_ledger`, `explain_line`, `open_dispute`, `resolve_dispute`, `record_approval`, and server-only `request_release`.
  - Enforces RBAC per role (`member`, `leader`, `approver`, `operator`), including witnessed `operator` assisted progress entry (`witnessConsentId`), schema key checks against `shared/schemas/tools/*.json`, UTC ISO calendar deadline math, and exclusive writes through `OpWriter`.
- **Expiring Proposals & PIN Approval Gate (`apps/mobile/lib/core/agent/proposals.dart`):**
  - `AllocationProposalRecord` (24 h expiry), `ReassignmentProposalRecord` (12 h expiry), and `BuyerExtensionProposalRecord` (12 h expiry) with deterministic `computeOrderProposalFingerprint`.
  - `ApprovalGate.approve(...)` enforces role authorization, PIN verification (`PinAuthService`), expiry transitions, and automatic `superseded` marking + proposal regeneration (`staleVersion`) whenever underlying order/progress/allocation state changes; audits every decision with `actor_kind` (`human|agent|system`) and `proposal_id`.
- **Case Memory & Bilingual Recovery (`apps/mobile/lib/core/agent/case_memory.dart`, `recovery.dart`):**
  - `CaseMemoryService` caps per-order conversational turns at `maxTurns = 200`, folding older turns into a single deterministic `summary` turn without any LLM call.
  - `AgentRecovery.fromDomainError(...)` maps typed `DomainError` codes (`infeasible`, `validation`, `staleVersion`, `notAuthorised`, `ledgerMismatch`, etc.) to plain-language spoken and displayed Tamil + English prompts.
- **Proactive Monitor & Demo Simulation (`apps/mobile/lib/core/agent/monitor.dart`, `apps/mobile/lib/core/demo/simulation_service.dart`):**
  - `OrderMonitor` evaluates active orders on app open (`runOnAppOpen`), on every progress save (`onProgressSaved`), and schedules a rescheduled one-time `Workmanager` task (`kMonitorOneOffTaskName` at `08:00` local time per `ADR-23`, never `registerPeriodicTask`).
  - `DemoSimulationService` (`kDebugMode` only, wired to `/debug/sim`) supports day time-travel, flagging Jaya behind schedule (`daysLate: 7`), and resetting Mullai SHG demo state.

## 4. Verification
- Covered by `apps/mobile/test/core/agent/phase6_agent_test.dart`:
  - Orchestrator FSM state transitions and pre-confirmation zero-write guarantee.
  - End-to-end offline M3 loop: order intake -> allocation -> progress -> monitor delay detection -> reassignment proposal -> v2 approval + audit chain.
  - Stale proposal superseding & automatic regeneration on progress change, plus 12 h expiry enforcement.
  - Cloud schema manifest money-tool exclusion, `T-FC-1` & `T-RE-1..3` parity, `<= 200`-turn case memory compaction, and recovery prompts.
