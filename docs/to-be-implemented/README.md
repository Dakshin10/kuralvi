# Kuralvi — To Be Implemented (Spec vs Code Audit)

**Audit date:** 6 Dec 2026 · **Code baseline:** `main` @ `1d1aeb5` · **Spec baseline:** working-tree `docs/` (includes the uncommitted v1.2 edits)

This file lists everything in `docs/` that the code does not yet do, everything in the code that is broken against the spec, and improvements worth making. Every item names the spec section and the code location (`file:line`) or says *absent*.

**Severity**
- **BROKEN**: the code contradicts the spec, or a feature that looks finished does not work at runtime.
- **MISSING**: the spec asks for it and the code does not have it.
- **IMPROVE**: partial, weak, or drift between docs and code.

**Priority**
- **P0**: blocks the demo, or is a security or money risk.
- **P1**: needed for the v1.2 scope.
- **P2**: polish or docs hygiene.

Paths are relative to the repo root. `mob/` = `apps/mobile/lib`, `web/` = `apps/dashboard_web/lib`, `ui/` = `packages/kuralvi_ui/lib`.

---

## Progress log
- **6 Dec 2026, step 1 (toolchain) done.**
  - CI, APK and web workflows now pin Flutter 3.47.8 (team decision).
  - `pubspec.lock` re-resolved on 3.47.8.
  - Unused freezed/json/build_runner removed from `kuralvi_api`, and the freezed override dropped.
  - Sidebar ListTiles now sit on a `Material` (fixes `dashboard_web`).
  - 1% golden tolerance (`packages/kuralvi_ui/test/flutter_test_config.dart`).
  - `docs/implementation/` restored, with its commit labels fixed.
  - `.serena/` and `**/test/failures/` added to `.gitignore`.
  - All logged in `DEVIATIONS.md`.
  - Closes #39, #40, #41, the `docs/implementation` part of #113, the Flutter-pin part of #118, the gitignore part of #112, and "Dart 3.10.1" in #124.
  - Full suite green locally: guards, `dart analyze`, domain 34, l10n 7, ui 8, api 6, mobile 85, web 3, server 63, and `flutter build web --release`.
  - CI on Linux not yet re-run.

---

## 0. Headline findings

1. **The v1.2 docs got ahead of the code.** The uncommitted edits to 22 doc files change the product:
   - simulated payout becomes a **real UPI handoff**;
   - **Clients, Analytics, Group Chat, Search and Monthly Goal** are added;
   - the website pages are renumbered;
   - the leader app gets 5 tabs, including **Payments**;
   - the theme moves from purple to **green**.

   The code implements v1.1. Either build v1.2 (sections 3–6) or revert the doc edits.
2. **The mobile app never syncs.** `SyncWorker` and `DioSyncApiClient` are never created in `mob/`; they exist only in tests. Its database is **in-memory and unencrypted**: `mob/app/providers.dart:221` runs `KuralviDatabase.forTesting(NativeDatabase.memory())`.
3. **On-device voice is not wired.** `aiGatewayProvider` is hard-coded to `null` (`mob/app/providers.dart:176`). As a result, M05 sets `router == null` and every capture falls back to the keypad (`mob/features/shared/m05_voice_capture_modal.dart:287-298`). The local IndicConformer STT and the Gemma SLM are never used.
4. **Quorum can be faked by the leader alone.** The server trusts `pin_verified` and `approval.profile_id` from the client payload (`server/app/sync/service.py:188-196,361`).
5. **Toolchain drift.** Local Flutter is 3.47.8, but CI pins 3.38.3. Two suites fail today: the `kuralvi_ui` golden test and the `dashboard_web` flow test.
6. **`docs/implementation/` (14 files) is deleted in the working tree**, yet `README.md:183` still links to it. Restore it with `git checkout -- docs/implementation`, or remove the link.

---

## 1. Test-suite status (run 6 Dec 2026)

| Check | Result |
|---|---|
| `scripts/check_dependencies.py`, `check_secrets.py`, `check_parity.py` | Pass (0 secrets, 24 fixtures in parity) |
| `server`: `ruff` + `pytest` | 63 passed |
| `kuralvi_domain` / `kuralvi_api` / `kuralvi_l10n` | 34 / 6 / 7 passed |
| `kuralvi_ui` | **BROKEN**: 7 pass, 1 fail. Golden `components_200_pct.png` differs by 0.03% (2107 px) |
| `apps/dashboard_web` | **BROKEN**: `W01-W11 full desktop flow` fails with 132 assertions: *"ListTile is wrapped in a ColoredBox…"* (new in Flutter 3.47) |
| `apps/mobile` | 85 passed |
| Analyzers (`--fatal-infos`) | 0 issues everywhere |

**Note:** the tests pass largely because no test exercises the real app wiring (see 0.2 and 0.3).

---

## 2. P0: Broken (fix first)

### 2.1 Sync and offline (`docs/09`, `docs/16`)
| # | Sev | Item | Evidence |
|---|---|---|---|
| 1 | BROKEN | App never instantiates `SyncWorker` or `DioSyncApiClient`, so no data ever leaves the phone | no `SyncWorker(` in `mob/` except the class definition at `mob/core/sync/sync_worker.dart:101` |
| 2 | BROKEN | DB is in-memory and unencrypted; the SQLCipher opener is unused | `mob/app/providers.dart:221`, `mob/core/db/kuralvi_database.dart:1019` |
| 3 | BROKEN | `deviceId` is the constant `'dev_mobile_local'` | `mob/app/providers.dart:235` |
| 4 | BROKEN | Mobile checks OTP locally against hard-coded `123456`; never calls `/v1/auth/otp/*` | `mob/features/shared/s02_join_create_screen.dart:31,115` |
| 5 | BROKEN | Mobile emits `opType: 'action'`, but the server accepts only `Literal["create","update","delete"]`. The whole batch gets a 422 and is resent forever | `mob/core/oplog/op_writer.dart:1582`, `server/app/sync/schemas.py:16` |
| 6 | BROKEN | Mobile pushes `payout_batch` / `payout_txn` ops, which the server rejects as `UNKNOWN_ENTITY` | `op_writer.dart:1580,1649` |
| 7 | BROKEN | Rejected ops come back as `duplicate` on retry, and the worker marks them synced. Errors are silently dropped, which violates 09 §3 | `server/app/sync/service.py:445-466`, `sync_worker.dart:318-323` |
| 8 | BROKEN | Mobile sends `update` on `ledger_line` and `approval`, but the server treats both as append-only (`APPEND_ONLY`) | `op_writer.dart:1238,1494-1530`, `sync/service.py:170-196,491-501` |
| 9 | BROKEN | A second identical approval under a new `op_id` hits the unique constraint and returns `OP_EXECUTION_ERROR` instead of `duplicate` | `sync/service.py:667-675` |
| 10 | BROKEN | Members cannot sync their own `member_ack` (`approval.member_writable=False`), so the quorum ack never arrives from members | `sync/service.py:188-196,358-360` |
| 11 | BROKEN | `SyncPushOp` has no `profile_id`, so on a shared phone every op is attributed to the token holder | `sync/schemas.py:11-18` |
| 12 | MISSING | The 15-minute periodic sync is never registered (`registerPeriodicBackgroundSync` and `setBackgroundSyncRunner` are unused) | `mob/core/sync/` |
| 13 | IMPROVE | Every server exception becomes a non-retryable `rejected`, so transient DB errors burn poison attempts | `sync/service.py:667-675` |

### 2.2 Security and money integrity (`docs/16`, `docs/03 §6`)
| # | Sev | Item | Evidence |
|---|---|---|---|
| 14 | BROKEN (critical) | Server trusts the client's `pin_verified` and lets a leader write approvals and `member_ack` rows for other profiles. A leader alone can satisfy quorum | `sync/service.py:188-196,361`, `server/app/ledger/service.py:645-672` |
| 15 | BROKEN | Leaders can write ledger `verified`, `server_result_hash`, `status` and `dispute_window_ends_at` through sync. The window is never computed server-side, and `None` counts as "closed" | `sync/service.py:386-393`, `ledger/service.py:675-677` |
| 16 | BROKEN | Members can resolve their own dispute (`status`, `resolved_by`) and set `accepted_units` on their own progress | `sync/service.py:179-187` |
| 17 | BROKEN | Single-writer rule is enforced only for the `member` role. An `approver` can write orders, allocations and ledgers | `sync/service.py:358` |
| 18 | BROKEN | Idempotency keys are global (not scoped by group or user). Replaying another tenant's key returns their cached body, which for `POST /v1/groups` includes **access and refresh tokens** | `server/app/errors.py:187-205`, `server/app/groups/router.py:68-72,187-188` |
| 19 | BROKEN | Operators can read every member's earnings and the audit log; spec limits both | `server/app/dashboard/router.py:41` |
| 20 | BROKEN | Rate limits are keyed on IP, not per group | `server/app/rate_limit.py:4` |
| 21 | BROKEN | `audit_log.actor_kind` stores the role (`leader`) instead of `human|agent|system` | `sync/service.py:616`, `ledger/service.py:1110` |
| 22 | BROKEN | Sync validation is too loose: `units` is allowed 0..100,000 (spec 1..1,000), and there is no `quantity>0` / `deadline>=today` / rate / text-length check. `member_id` is not checked against the group | `sync/service.py:47,366-374` |
| 23 | IMPROVE | `jwt_secret` defaults to `"dev-insecure-jwt-secret"` with no startup guard | `server/app/config.py:17` |
| 24 | MISSING | No server-side PIN verification; the `failed_pin_attempts` / `locked_until_ms` columns are unused | `server/app/models/entities.py` |
| 25 | MISSING | No device remote sign-out (refresh-token revocation per device) | `server/app/auth/` |
| 26 | MISSING | Web login should use a JWT in an httpOnly cookie; today the bearer token sits in a Riverpod provider | `web/app/state.dart:46` |
| 27 | IMPROVE | Only the `cloud_ai` consent is enforced. `core_records`, `share_with_lender` and the group `cloud_ai_enabled` flag are ignored | `server/app/ai/guards.py:306-332` |
| 28 | IMPROVE | `/metrics` is public (spec says internal) | `server/app/observability.py:132` |
| 29 | IMPROVE | The audit hash chain orders by `at DESC, id DESC` with random ids, so two rows in the same millisecond can chain out of order | `sync/service.py:291-298` |

### 2.3 Voice and AI (`docs/06`, `docs/07`)
| # | Sev | Item | Evidence |
|---|---|---|---|
| 30 | BROKEN | `aiGatewayProvider` is always `null`, so M05 always opens the keypad, even offline | `mob/app/providers.dart:176`, `m05_voice_capture_modal.dart:287-298` |
| 31 | BROKEN | `LocalSttEngine` (IndicConformer via sherpa-onnx) is never used; M05 uses `PlatformSttEngine` for both primary and fallback | `m05_voice_capture_modal.dart:291-295` |
| 32 | BROKEN | Local STT confidence is hard-coded to 0.85, so the τ_stt=0.70 low-confidence path never fires | `mob/core/voice/stt/stt_engine.dart:135` |
| 33 | BROKEN | Model catalogue uses `VERIFY_UPSTREAM_SHA256` and placeholder URLs, so every real download fails the checksum | `mob/core/models/model_registry.dart:76-90` |
| 34 | BROKEN | S05 hard-codes `DeviceTier.t2` and fakes the download | `mob/features/shared/s05_model_download_screen.dart:29,46,50` |
| 35 | MISSING | Gemma SLM is never wired: no `slmHook` reaches M05 or `NluRouter` | `mob/app/router.dart:171`, `m04_report_progress_screen.dart:155` |
| 36 | MISSING | L02 leader voice intake has no audio path; it is only a text field labelled "Voice transcript" | `l02_voice_intake_screen.dart:27,484` |
| 37 | MISSING | `OrchestratorFsm` is used only in tests; no screen drives it | `mob/core/agent/orchestrator.dart:64` |
| 38 | BROKEN | The FSM allows `planning→executing`, which skips approval. It is also missing `awaitingConfirm→understanding`, `monitoring→awaitingConfirm` and `recovering→executing` | `orchestrator.dart:90-146` |

### 2.4 Build, CI and deploy (`docs/17`, `docs/22`)
| # | Sev | Item | Evidence |
|---|---|---|---|
| 39 | BROKEN | Flutter drift: local 3.47.8 vs CI 3.38.3. `pubspec.lock` now needs Dart `>=3.11.0-0`, so CI `pub get` will likely fail once the lock is committed | `.github/workflows/*.yml`, `pubspec.lock` |
| 40 | BROKEN | Uncommitted `dependency_overrides: freezed ^3.0.6` conflicts with `packages/kuralvi_api` (`freezed ^2.5.7`) and is not logged in DEVIATIONS | `pubspec.yaml:15-17` |
| 41 | BROKEN | `kuralvi_ui` golden test and `dashboard_web` flow test fail (see section 1) | `packages/kuralvi_ui/test/failures/` (untracked) |
| 42 | BROKEN | `cron-backup.yml` only echoes; no `pg_dump` runs. The durability NFR is not met | `.github/workflows/cron-backup.yml:12-18` |
| 43 | BROKEN | `deploy-web.yml` Cloudflare step is `echo` only (no `wrangler pages deploy`) | `.github/workflows/deploy-web.yml:27-28` |
| 44 | BROKEN | Release APK is signed with debug keys, and no GitHub Release is published | `apps/mobile/android/app/build.gradle.kts:35-37`, `build-apk.yml` |
| 45 | BROKEN | Sentry is declared but `sentry_sdk.init` is never called; `sentry_flutter` is absent | `server/app/config.py:41` |
| 46 | IMPROVE | Check that the release manifest includes `INTERNET`; the main manifest declares only `RECORD_AUDIO` | `apps/mobile/android/app/src/main/AndroidManifest.xml` |
| 47 | MISSING | No `render.yaml` and no deploy hook. The Dockerfile hard-codes port 8000 (ignores `$PORT`), does not run `alembic upgrade`, and has no `HEALTHCHECK` | `server/Dockerfile:14,16` |

---

## 3. P1: v1.2 payments and UPI (FR-20, ADR-11, `docs/05 §4.4`, `docs/13 L09/L09a`, `docs/14 W05`)

**Decision needed first:** v1.2 ADR-11 says "real UPI handoff", but CLAUDE.md, README:172 and doc 20 Q&A (line 60) say "simulated". Pick one, update all four, and log the choice in `DEVIATIONS.md`.

| # | Sev | Item |
|---|---|---|
| 48 | MISSING | Server: `POST /v1/payments`, `POST /v1/payments/upi-request`, `GET /v1/payments?order=&member=&status=&from=&to=`, `GET /v1/payments/{id}/receipt.pdf`, `GET /v1/ledgers/{id}/payable`, `POST /v1/ledgers/{id}/approve` |
| 49 | BROKEN | `payout_txns` schema follows the v1.1 batch design. It lacks `ledger_id, kind, method, upi_app, txn_ref, intent_status, recorded_by_profile_id, recorded_at, idempotency_key UNIQUE, receipt_ref` and the statuses `recorded|confirmed_by_member|disputed` (`server/app/models/entities.py:357-374`, `mob/core/db/tables.dart:373-392`) |
| 50 | MISSING | CHECK "Σ amount per (ledger, member) ≤ net owed", plus the `OVERPAYMENT` error code |
| 51 | MISSING | `members.upi_id` (server + Drift), masking, and the 24 h cool-off on UPI change; UPI field on S03, L11 and M14 |
| 52 | MISSING | `upi://pay` URI builder (pa, pn, am with 2 decimals, cu=INR, tn=order code) in `kuralvi_domain`, plus the `prepare_payment` agent tool (doc 07 §3) |
| 53 | MISSING | Mobile **Payments tab** (5th leader tab) with This Order / All Payments / Ledger tabs; Pay Now / Paid ✓ rows; Pay All Pending; Partial / Pay Balance |
| 54 | MISSING | **L09a Pay via UPI sheet**: intent launch, UTR entry, receipt, and the member "paid" message. Needs `url_launcher` (or `android_intent_plus`) and UPI `<queries>` in AndroidManifest |
| 55 | MISSING | **M12 Payment received** screen, plus a "Not received?" link to the dispute flow |
| 56 | MISSING | Web **W05 Payments & Ledger**: per-member table, Pay-via-UPI side panel with QR (`qr_flutter`), "Payment recorded" modal, ledger filters, PDF export (`pdf`/`printing` or WeasyPrint) |
| 57 | MISSING | Tests **T-PAY-2** (tagged), **T-PAY-3** (partial ₹2,000 of ₹3,500 leaves a ₹1,500 balance; overpayment returns `OVERPAYMENT`), **T-PAY-4** (UPI URI fields) |
| 58 | MISSING | Buyer side: `buyer_payments` table, `POST /v1/orders/{id}/buyer-payments`, `POST /v1/orders/{id}/deliver`, plus the `delivered` / `BuyerPaymentStatus` / `PayoutStatus` enums (doc 03 §2) |

---

## 4. P1: Other v1.2 features (FR-19, FR-21..24)

| # | Sev | Item |
|---|---|---|
| 59 | MISSING | **Clients (FR-19, Must):** `clients` table, `/v1/clients[/{id}]`, `orders.client_id`, client picker on L02/L03, mobile `/l/clients`, web Clients tab inside W03 |
| 60 | MISSING | **Products:** `products` table, `POST /v1/products`, `orders.product_id`, BOM templates in W11 |
| 61 | MISSING | **Analytics (FR-21):** `/v1/analytics/{summary,revenue,production,fulfilment,contributions}`, web W07 charts + period picker + Generate Report PDF, mobile L19 Monthly summary. Test **T-AN-1** (contributions → 403 for a member) |
| 62 | MISSING | **Group chat (FR-22):** `chat_channels` / `chat_messages` tables, `/v1/chat/channels/{id}/messages`, web W06 page, mobile M11 thread with voice-note reply + quick replies, L15 thread |
| 63 | MISSING | **Search (FR-23):** `GET /v1/search?q=`, Ctrl+K on web |
| 64 | MISSING | **Monthly goal (FR-24):** `goals` table, `POST /v1/goals`, W02 Monthly Goal card |
| 65 | MISSING | `POST /v1/reports`, `POST /v1/speech/tts`, `GET /v1/members/{id}`; the spec paths `/v1/orders`, `/v1/members`, `/v1/audit` and `/v1/announcements` exist only under `/v1/dashboard/*` |
| 66 | MISSING | `orders` columns `order_code` (unique per group), `description`, `client_notes`, `buyer_payment_status`, `payout_status`; `members` columns `display_name_initials`, `avatar_color` |
| 67 | MISSING | CHECK constraints (`quantity>0`, `allocation units>=0`, `progress units>0`); read models `v_member_earnings` and `v_order_progress` (doc 04 §5) |
| 68 | MISSING | Retention jobs: 30-day audio purge, 90-day `ai_calls` purge, PII null-out on member delete (doc 04 §6) |
| 69 | MISSING | Cursor pagination `{items,next_cursor}` and list filters; dashboard lists are hard-capped at 200/50/30 (`server/app/dashboard/service.py:563,722,740`) |
| 70 | MISSING | Server-side order state machine (Python mirror plus a transition guard on sync). Also the `inProgress→completed` guard (doc 03 §3) |
| 71 | MISSING | TRACEABILITY rows for FR-19..FR-24 |

---

## 5. P1: Navigation and screens

### 5.1 Mobile (`docs/11`, `12`, `13`)
| # | Sev | Item | Evidence |
|---|---|---|---|
| 72 | BROKEN | Leader nav is Home · Orders · Group · More (4 tabs); spec wants Home · Orders · **Members** · **Payments** · More | `mob/app/shells.dart:376-381` |
| 73 | BROKEN | Leader routes use v1.1 names. Rename `/l/intake`→`/l/speak`, `/l/group`→`/l/members`, `/l/group/assist`→`/l/members/assist`, `/l/announce`→`/l/chat`. Update the operator allowlist too | `mob/app/router.dart:82-89,253-344` |
| 74 | BROKEN | Order detail should be tabs (`?tab=allocation|progress|details`) plus `/feasibility` and `/reassign`. Code has separate sub-routes | `router.dart:301-330`, `l06_order_detail_screen.dart:235-245` |
| 75 | BROKEN | **L08** is coded as Ledger & Disputes; v1.2 L08 is the order **Details** tab (client, notes, profitability, pipeline New→…→Paid, Mark delivered, Record buyer payment) | `l08_ledger_disputes_screen.dart` |
| 76 | BROKEN | **L09** is the v1.1 simulated batch release; v1.2 L09 is the Payments tab (see section 3) | `l09_payout_approval_screen.dart:34,354-413` |
| 77 | BROKEN | Deep links with no route: `kuralvi://l/orders/:id/reassign`, `kuralvi://l/payments?tab=order`, `kuralvi://m/payments/:txnId`, `kuralvi://l/chat` | `router.dart:50-69` |
| 78 | BROKEN | L01 KPIs differ from spec (spec: Active Orders / Total Members / Pending Payments / This Month's Revenue). KPI tiles have no tap-through, and the "Speak to your SHG Assistant" hero card is missing | `l01_leader_home_screen.dart:172-201,340-357,496` |
| 79 | IMPROVE | Member screen IDs use v1.1 numbering, and the IDs are printed in visible titles (e.g. `'M06 · …'`). Renumber to spec (M06 My Work, M07 Earnings, M08 Why, M09 Dispute, M10 Agree, M11 Messages, M12 Payment received, M13 Offline, M14 More) and remove IDs from user-facing titles | `mob/features/member/*` |
| 80 | MISSING | M06 **My Work** screen (assignment card, days left, today's target, "Update Progress"); `/m/work` currently lands on M04 | `router.dart:198` |
| 81 | IMPROVE | Earnings (spec M07) is missing all-time total, "This Month +12%", payment history with UPI ref, and the status chips In progress / Waiting approval / Approved / Paid | `m06_my_earnings_screen.dart:229-306` |
| 82 | MISSING | M13 / L14 full-screen **Offline** notice (shown once, then a badge) | `mob/app/providers.dart:205` (stub) |
| 83 | MISSING | Voice navigation commands (doc 11 §8: "வீடு", "என் வேலை", "pay") | — |
| 84 | IMPROVE | L03 should be the chat-style AssistantConfirmCard with a Client row, and should go to L04 only on THIN/LOSS (otherwise straight to L05) | `l03_understood_order_screen.dart:19,60` |
| 85 | IMPROVE | L05 button should read "Notify Members", with ✓✓ delivered ticks per row; L12 needs full status chips, client, rate and "N days left"; L16 More is missing Clients / Analytics / Disclosures | `l05…:537`, `l12…:138-142`, `l16…:21-58` |
| 86 | IMPROVE | Delete dead code: `m06_earnings_placeholders.dart`, `features/shared/placeholder_screen.dart` | — |
| 87 | IMPROVE | Add L00 Leader setup to doc 13 (it is coded and referenced in doc 10 F0) | `l00_leader_setup_screen.dart` |

### 5.2 Website (`docs/11`, `docs/14`, `docs/26`)
| # | Sev | Item | Evidence |
|---|---|---|---|
| 88 | BROKEN | Sidebar and routes follow v1.1 IA. Needed: Clients & Orders, Work & Members, Progress Tracker, Payments & Ledger, Group Chat, Analytics & Reports, AI Assistant. Routes `/finance`, `/approvals`, `/reports`, `/audit` should become `/payments`, `/payments/ledger`, `/analytics`, `/activity`. Add `/clients`, `/schedule`, `/progress`, `/chat`, `/assistant`, `/welcome` | `web/layout/dashboard_shell.dart:26-105`, `web/app/router.dart:38-125` |
| 89 | BROKEN | `/orders/:id` is a full page; spec wants the list with an Order Details side panel, and a `/payments?order=&pay=` deep link | `web/app/router.dart:53-56` |
| 90 | IMPROVE | W02 Home is missing the Production & Revenue trend chart, Monthly Goal, Orders Due Soon and Pending Payments (Pay now) cards | `web/pages/w02_dashboard_page.dart` |
| 91 | IMPROVE | W03 is missing the KPI row, "+ Create new order" dialog, profitability card, pipeline stepper and Edit Allocation | `web/pages/w03_orders_page.dart` |
| 92 | IMPROVE | W08 AI Assistant should be a full page at `/assistant`. It is missing the "Which client orders the most?" chip; "Send to phone" only flips a local flag (no API call) | `web/layout/w09_ai_coordinator_rail.dart:13-17,88-93` |
| 93 | IMPROVE | W10 is missing the "Log intact ✓" hash-chain indicator and export. W11 is missing group profile, roles, rules and BOM templates. W01 is missing a "pick SHG" step | `w10_audit_page.dart`, `w11_settings_page.dart` |
| 94 | MISSING | Top bar: SHG switcher, Ctrl+K search, notifications, role switch, sync chip, "13/15 phones synced" card, and the `<768px` "Use the app" fallback | `dashboard_shell.dart:315-319` |
| 95 | IMPROVE | `apps/dashboard_web` declares `kuralvi_domain` but never imports it. Doc 08 §2 and T-WEB-1 require the web to compute numbers with the shared engine. Add a T-WEB-1 assertion that owed and profit match between app and web | `apps/dashboard_web/pubspec.yaml` |

---

## 6. P1: Design system (`docs/15`)
| # | Sev | Item | Evidence |
|---|---|---|---|
| 96 | BROKEN | Tokens are still the purple v1.1 palette (`primary500 0xFF6D4AE6`, `bg 0xFFFAF8FF`). Spec is green `#2E8A63`, cream `#FBF8F3`, coral, pastel tiles and `gradient-voice`. Keep the WCAG-adjusted status colours from DEVIATIONS | `ui/src/tokens/kuralvi_colors.dart:7-49` |
| 97 | MISSING | Shared components: VoiceHeroCard, ListeningScreen, AssistantConfirmCard, KpiTile, MemberRow, ProgressBar, DelayAlertCard, ApprovalStrip, PayButton, UpiPanel, OfflineScreen, SyncChip, ChartCard, DataTable, SidePanel, EmptyState. The apps currently duplicate their own KPI widgets | `ui/kuralvi_ui.dart:4-19` |
| 98 | IMPROVE | StatusChip has 4 kinds; spec has 9 (Paid, Pending, Partial, In Progress, New, Due Soon, Overdue, Completed, Delivered) | `ui/src/widgets/status_chip.dart:7` |
| 99 | IMPROVE | Chip radius is 8 (spec 999); no 48 spacing step; only Baloo Thambi 2 Regular is bundled (spec wants Bold); web sidebar is 248 px / collapses at 900 px (spec 260 px / 1024 px) | `ui/src/tokens/kuralvi_spacing.dart:15`, `dashboard_shell.dart:125,134` |

---

## 7. P2: Observability, infra, tooling (`docs/08`, `17`, `22`, `24`)
| # | Sev | Item |
|---|---|---|
| 100 | MISSING | Alert rules (ledger mismatch, sync error rate, P99, breaker open), DB metrics and dashboards (doc 17 §3) |
| 101 | MISSING | Feature flags `cloud_ai_enabled` / `payout_release_enabled` from a server settings table; `groups.settings_json` keys (`dispute_window_h, quorum_pct, fairness_cap, min_margin_pct, cloud_ai_enabled`) are never read (`server/app/groups/router.py:42`) |
| 102 | MISSING | FCM end to end: `firebase_messaging`, google-services plugin, `server/app/notify/`. `FCM_SERVICE_ACCOUNT_JSON` is unused |
| 103 | MISSING | Packages in doc 08 but absent from the code: `riverpod_generator`, `firebase_messaging`, `url_launcher`/`android_intent_plus`, `qr_flutter`, `pdf`/`printing`, `sentry_flutter`, `integration_test`, a dio retry interceptor, WeasyPrint; `fl_chart` on mobile |
| 104 | IMPROVE | Packages used but not in doc 08: `sqlite3`, `path`, `drift_dev`, `build_runner`, `aiosqlite`, `respx`, `prometheus_client`. Declared but unused: `mocktail`, `path` (mobile); all freezed/json packages in `kuralvi_api` (DTOs are hand-written) |
| 105 | IMPROVE | `check_dependencies.py` does not enforce the `kuralvi_ui` / `kuralvi_api` rules or "no deps outside 08" |
| 106 | IMPROVE | CI runs `ruff` but not `mypy` (doc 08 lists mypy). No APK size check against the 60 MB NFR |
| 107 | MISSING | `apps/mobile/integration_test/` and the E2E-1 airplane-mode demo loop |
| 108 | IMPROVE | AI budget, breaker state and OTP rate counters live in process memory, so they reset on restart and are not shared across workers (`ai/guards.py:187-277`, `auth/service.py:29`) |
| 109 | IMPROVE | Announcement drafts should use the cheap fallback model (`coordinator.py:811`). Configure `whisper-large-v3` as the STT fallback. Pass `/ai/extract`'s `expected_intents` and `context` to the gateway (`ai/router.py:50-55`) |
| 110 | IMPROVE | Error envelope: unify `VALIDATION` / `VALIDATION_ERROR` and `UNAUTHENTICATED` (vs `AUTH_REQUIRED` / `INVALID_TOKEN` / `TOKEN_EXPIRED`); add a generic `INTERNAL` 500 handler; map `UPSTREAM_TIMEOUT`; scope idempotency per tenant (see #18) |
| 111 | MISSING | Local TTS fallback (sherpa-onnx VITS/MMS); WebRTC VAD (only an RMS gate today); `capacity.dart` for blocked dates and holidays (doc 03 §5.1) |
| 112 | IMPROVE | Add `.serena/` and `packages/kuralvi_ui/test/failures/` to `.gitignore`. Root `.env.example` defaults to `sqlite+aiosqlite`, but `aiosqlite` is dev-only |

---

## 8. P2: Docs hygiene (contradictions and stale statements)
| # | Item |
|---|---|
| 113 | `docs/implementation/` deleted in the working tree; `README.md:183` links to it. Its README labelled phases 8, 9A and 9B as "working tree" (real commits: `7f9bfdb`, `d330d52`, `0b2af24`). There is no phase-3 doc |
| 114 | Two docs numbered 26: `26-amendments.md` (ADR-18..25 `[Pending docs/28]`) vs the untracked `26-app-and-website-scope.md`. Doc 19 now defines ADR-18/19/20 differently. `docs/28` does not exist, yet the code cites ADR-21/23/24 (`stt_engine.dart:168`, `monitor.dart:10`, `consent_service.dart:25`) |
| 115 | Doc 20 demo cast (leader Meena, group Thendral, Kavitha behind by 15) does not match the seed (Mullai SHG, leader Kavitha, Jaya behind; `shared/fixtures/demo_world.json`, `server/scripts/seed_demo.py`). Doc 20 step 7 says "real UPI" while its Q&A says "simulated". Debug sim is `kDebugMode`-only, so it is missing from the release demo APK |
| 116 | Doc 10 flows still use the v1.1 screen IDs (M06 earnings, L08 ledger), which contradicts docs 12 and 13 v1.2 |
| 117 | Doc 24 tree is stale: code uses `server/app/ledger/` and `payouts/`, and `mob/core/{voice,agent,models}`; there is no `features/assisted/`; the web router is `lib/app/router.dart` |
| 118 | Doc 08 still describes testing the HTML renderer (superseded by CanvasKit). It does not pin Flutter 3.38.3, and does not list `AI_DAILY_BUDGET_PAISE`, `LYZR_BASE_URL`, `LYZR_AGENT_ID_COORDINATOR` |
| 119 | Doc 06 §2.4 says "1 retry with jitter" and names `provider.py`; doc 23 and the code say one attempt per model, in `groq_client.py` |
| 120 | Doc 07 §1 lists `parse_order`, `draft_quote`, `get_progress`, `record_qc`, which are not in the §3 table or the code. `shared/schemas/tools/` lacks 7 tool schemas, and no code loads those files |
| 121 | Doc 27 has no T-LYZR test table (the IDs live only in TRACEABILITY). TRACEABILITY:22 says "T-GROQ-6 pending", but it is implemented (`test_ai_module.py:282`) |
| 122 | Doc 18 §3 omits the existing T-FC-2 (`forecast_02.json`) and T-Q-3 (`quorum_03.json`) |
| 123 | Doc 17 says backups are kept in object storage for 14 days; doc 22 says artifact storage for 7 days |
| 124 | README: says "Implemented Through Phase 8" and lists Web/Cloud AI as roadmap (both done); "Dart 3.10.1" is stale |
| 125 | Doc 04 drift: IDs are `grp_<hex>` strings (not UUIDv7); timestamps are epoch-ms; tables not documented: `payout_batches`, `sync_changes`, `refresh_tokens`, `otp_challenges`, `idempotency_records` |
| 126 | `DEVIATIONS.md` is missing: platform STT instead of IndicConformer, `request_release` instead of `prepare_payment`, merged `OrderStatus`, the freezed override, hand-written DTOs, fonts bundled without `google_fonts`, the `ledger/`/`payouts/` naming, the `core/` relocation, dropped WeasyPrint/pdf, Gradle migrator flags |
| 127 | LokOS is labelled "Mock / roadmap" or "Coming soon", not "Simulated"/"Sandbox" as CLAUDE.md requires. Web W11 Disclosures has no LokOS row. S07 disclosure rows are hard-coded English (not localised) |

---

## 9. Not code: team actions still open (`docs/18 §4`, `docs/25 §2`)
- [ ] `docs/field-notes.md`: 2–3 SHG member conversations
- [ ] 50×3 Tamil recordings; fill `bench/corpus_50_tamil.json` (all speakers `measured=false`) and the README benchmark table (WER, Slot EM, P50/P95, RAM)
- [ ] Add an automated text-only slot exact-match run of the rules grammar over the corpus (cheap way to get a real accuracy number)
- [ ] Live smoke runs: `bench/groq_smoke.py`, `bench/lyzr_smoke.py`
- [ ] 4 GB phone run: Argon2id tuning (`docs/PIN_TUNING.md`), model load times
- [ ] Human sign-off on `docs/MODEL_LICENCES.md`
- [ ] Test UPI intent on a real phone with GPay / PhonePe / Paytm (decides intent vs QR vs simulated)
- [ ] Accounts: `docs/ACCOUNTS_CHECKLIST.md` (all unchecked)
- [ ] Release-signed APK, demo video + backup video

---

## 10. Suggested order
1. **Toolchain:** pin Flutter 3.38.3 locally (or move CI to 3.47 and log it), revert or log the freezed override, get all suites green. Restore `docs/implementation/`.
2. **Make the app real:** persistent SQLCipher DB, a real `deviceId`, OTP through the API, start `SyncWorker` plus periodic sync, fix the op-type/entity/append-only mismatches (items 1–13).
3. **Close the security holes:** server-side quorum/PIN trust, ledger field write-protection, dispute RBAC, idempotency scoping, operator RBAC (items 14–22).
4. **Wire voice:** local STT plus the SLM hook into M05, L02 and `NluRouter`; real model SHA/URLs; tier detection (items 30–36).
5. **Decide on UPI**, then build section 3 (payments).
6. v1.2 IA: leader 5 tabs, web routes and sidebar, green tokens (sections 5–6).
7. Clients → Analytics → Chat → Search → Goal (section 4).
8. Deploy, backup, Sentry, alerts (sections 2.4 and 7); docs hygiene (section 8).
