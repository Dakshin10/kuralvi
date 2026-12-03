# Phase 7B (M3 & M7 Leader/Assisted UI) — Leader Operations, Allocation, Reassignment & Café Operator Shell

**Commit:** `ca4f8ea` (`feat(agent,mobile): implement Phase 6 orchestrator/monitor and Phase 7A-7B onboarding, member, and leader workflows`)

## 1. Objective
Deliver the non-money leader screens (`L00–L07`, `L10–L18`), second-approver `L09` placeholder entry (`Approver Mode`), and JanAI Café `operator` shell subset (`docs/13`, `docs/11` §3–5, `docs/10` F1/F2/F4, `docs/16` §2), fully backed by Phase 4 (`OpWriter`, `PinAuthService`, `ConsentService`, `ConflictHandler`, `AuditChain`) and Phase 6 (`AgentToolExecutor`, `ApprovalGate`, `OrderMonitor`, `RulesNluGrammar`).

## 2. Core Data, Navigation & Component Updates
- **Database & `OpWriter` (`apps/mobile/lib/core/db/kuralvi_database.dart`, `apps/mobile/lib/core/oplog/op_writer.dart`):**
  - Added group update, availability insert, BOM line insert, and idempotent payout rule update/upsert helpers plus group-level read queries for proposals, availabilities, progress entries, and announcement receipts.
  - Extended `OpWriter.updateOrderDetails` (`newOrderValuePaise`), `updateGroupSettings`, `updateMemberProfile`, `createAvailability`, `createBomLine`, and `createAnnouncementWithReceipts`.
- **Provider, Shell & Router Wiring (`apps/mobile/lib/app/`):**
  - Added `OrderIntakeDraft` / `draftIntakeProvider`, `cloudAiAvailableProvider`, `demoTimeOffsetDaysProvider`, `approvalGateProvider`, `agentToolExecutorProvider`, `orderMonitorProvider`, and `conflictHandlerProvider`.
  - Restricted `LeaderShell` tabs for `Role.operator` to `Home` (read-only `L01`), `Assisted` (`L13`), `Sync` (`L14`), and `More` (`L16`), while blocking order costing, approvals, and payout routes in `roleGuardRedirect`.
  - Kept `/debug/sim` callbacks (`timeTravelDays`, `makeJayaBehind`, `resetDemo`) strictly inside `if (kDebugMode)` (`router.dart`).
- **UI & Timezone Hardening:**
  - Added `Key('confirm_ok_btn')` to `ConfirmCard` (`packages/kuralvi_ui/lib/src/widgets/confirm_card.dart`).
  - Normalized `YYYY-MM-DD` deadline/work-date parsing to UTC midnight across `proposals.dart`, `tools.dart`, `l05_allocation_screen.dart`, and `m03_home_screen.dart` to eliminate local-timezone off-by-one day calculations (e.g. `20` days remaining instead of `19` in IST).
  - Updated `L02VoiceIntakeScreen` so re-parsing transcripts on low-confidence checks does not overwrite `memberRatePaisePerUnit` once a single unit price is resolved as buyer price.

## 3. Screens Added (`apps/mobile/lib/features/leader/`)
- `L00LeaderSetupScreen`: Group creation (name, village, district, rules quick setup) with explicit `"Demo code 123456"` simulated OTP banner.
- `L01LeaderHomeScreen`: 4 KPI cards, spoken open summary, clear `"Soon"` labels on Phase 8/9 roadmap tiles, and urgency-sorted `"Needs you"` inbox humanizing member IDs (e.g. `"Jaya is 7 days behind — Suggested reassignment"`).
- `L02VoiceIntakeScreen` & `L03UnderstoodOrderScreen`: Progressive intake with `voice`/`edited`/`cloud` badges, amber low-confidence underline (`"Did I hear right?"`), buyer-price vs member-rate disambiguation, and `ConfirmCard` draft save.
- `L04FeasibilityCostingScreen`: Capacity check, editable BOM rows + integer-paise costing (`OK`/`THIN`/`LOSS`), suggested 10%-margin buyer quote proposal marked `[SANDBOX]`, mandatory logged reason dialog on `LOSS` acceptance, and PIN confirm.
- `L05AllocationScreen`: `Auto Suggestion` vs `Manual` stepper modes, fairness hint, infeasibility banner (`"Allocation infeasible: short by 60 bags..."`), red total mismatch guard blocking approval, PIN confirmation, and per-row delivery checkmarks (`done_all_rounded`).
- `L06OrderDetailScreen` & `L07DelayReassignmentScreen`: Sortable member progress table (`"Behind first"`), timeline, non-blaming delay/reason display, `[Approve]` (creating allocation v2), `[Edit]`, `[Ask buyer +3 days]` (`[SANDBOX]` buyer extension proposal), and `[Not now]`.
- `L10GroupListScreen` & `L11MemberDetailScreen`: Empty state (`"No members yet"` + inline group QR), per-member capacity/availability calendar (non-medical reason codes only), consent log, and leader-triggered PIN reset (`PinAuthService.resetMemberPin`).
- `L12OrdersListScreen`, `L14SyncCenterScreen`, `L15AnnouncementsScreen`, `L16MoreScreen`, `L17RulesApproversScreen`, `L18ActivityFeedScreen`: Tabbed order status list, `ConflictHandler` side-by-side sync diff/resolution, offline-queued audio announcements with heard receipts, versioned payout rule updates (`rule_version` bump), and filterable hash-chain-verified audit feed (`verifyAuditChain`).
- `L13AssistedEntryScreen`: JanAI Café / leader assisted progress entry enforcing spoken Tamil consent (`"ஆம்"`) or witnessed present checkbox, witness attribution (`"Recorded by Selvi for Meena"`), single-member mode, and meeting batch grid.

## 4. Verification & Traceability
- Updated `docs/TRACEABILITY.md` for `FR-01`, `FR-02`, `FR-03`, `FR-05`, `FR-06`, `FR-10`, `FR-11`, `FR-12`, `FR-13`, `FR-17`, and `FR-18`.
- Covered by `apps/mobile/test/features/phase7b_leader_test.dart` (**8 tests passed**):
  - All `L00–L07` & `L10–L18` routes at `200%` text scale (`360x800`) without overflow.
  - Full F1 -> L03 -> L04 (`THIN` + Sandbox ask & `LOSS` mandatory reason) -> L05 (mismatch block + PIN approve + delivery ticks).
  - Full F4 Day 8 delay alert on `L01` -> `L07` Sandbox `+3d` -> Approve -> allocation `v2`.
  - Infeasible capacity (`"Allocation infeasible: short by 60 bags"`).
  - `L13` assisted consent + witness audit + `"Recorded by Selvi for Meena"`.
  - `L10` empty state + QR, `L11` PIN reset & availability, `L14` conflict resolution, `L17` rule versioning, `L18` audit filter, `M03` Approver Mode -> `L09`, and `Operator` shell isolation.
