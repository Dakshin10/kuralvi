# Phase 9B — Flutter Web Dashboard (`M6`)

**Goal:** Deliver the responsive `apps/dashboard_web` console (`W01`–`W11`, `W09` AI Coordinator rail, and vision roadmap pages) sharing `kuralvi_ui`, `kuralvi_l10n`, `kuralvi_domain`, and `kuralvi_api` with mobile (`FR-15`, `M6`).

---

## 1. Server Read Models (`server/app/dashboard/`)
- Added `server/app/dashboard/{schemas,service,router}.py` mounted in `server/app/main.py`:
  - `GET /v1/dashboard/summary` (`leader`, `approver`, `operator`; `403` for `member`): group metadata + `cloud_ai_consented`, 4 KPIs (`active_orders_count`, `group_progress_pct`, `total_earnings_month_paise`, `pending_payments_paise`), deterministic `forecast_order` production progress rows sorted behind-first, `recent_activity` (`audit_log`), open `agent_inbox` proposals, and `last_synced_at_ms`.
  - `GET /v1/dashboard/orders` & `GET /v1/dashboard/orders/{order_id}`: order summary, BOM snapshot, allocation version diffs (`prev_units`, `delta`), daily cumulative series for charts, member forecast, and order audit activity.
  - `GET /v1/dashboard/members`: PII-minimized roster (zero raw phone numbers), daily rates, earned paise, and consent state.
  - `GET /v1/dashboard/audit`, `GET /v1/dashboard/announcements`, and idempotent `POST /v1/dashboard/announcements`.

---

## 2. Shared API Client (`packages/kuralvi_api`)
- Added `dashboard_dto.dart` and `dashboard_api_client.dart` (`DashboardGateway`, `DioDashboardClient`) covering simulated OTP auth, dashboard summary/orders/members/ledgers/audit, and announcements.

---

## 3. Flutter Web Application (`apps/dashboard_web/`)
- **Package Compliance (`docs/24`):** Uses ONLY `kuralvi_domain`, `kuralvi_ui`, `kuralvi_api`, `kuralvi_l10n`, `flutter_riverpod`, `go_router`, `fl_chart`, and `data_table_2` (zero device plugins, zero raw `Color`/`Colors` literals).
- **Layout & Navigation (`layout/dashboard_shell.dart`, `app/router.dart`):**
  - Dark-violet (`KuralviColors.primary900`) left sidebar, zebra-striped (`KuralviColors.primary50`) `DataTable2` tables, top bar with `"Simulated UPI — no real money moved"` banner, `"Assisted mode"` badge for café operators (who cannot open `/finance` or `/approvals`), `Last synced` timestamp, `English | தமிழ்` toggle, and profile menu.
  - **15-second HTTP Polling (`app/state.dart`):** `DashboardSummaryNotifier` polls `/v1/dashboard/summary` every 15 s via `Timer.periodic` (no WebSockets).
- **Screens Implemented:**
  - `W01` (`w01_login_page.dart`): Simulated OTP (`Demo code: 123456`) with leader/operator quick selection.
  - `W02` (`w02_dashboard_page.dart`): 4 KPI tiles, sortable production progress table with risk `StatusChip`, Quick Actions, Agent Inbox, Recent Activity.
  - `W03` & `W04` (`w03_orders_page.dart`, `w04_order_detail_page.dart`): Filterable orders table; 5-tab detail view (`Overview`, `Allocation` v1/v2 diffs & approver, `Progress` `fl_chart` completed violet vs forecast marigold vs deadline red dashed line, `Ledger`, `Activity`).
  - `W05` (`w05_members_page.dart`): Member roster + Cloud AI consent chips (zero phone numbers).
  - `W06` (`w06_finance_page.dart`): Deterministic pool waterfall breakdown, hash verification badge, and `Verify` button (`POST /v1/ledgers/{id}/verify`).
  - `W07` (`w07_approvals_page.dart`): Live `QuorumChecklist`, online-only `Release Payout (Simulated UPI)`, payout batch table with `SIM_UPI_*` refs.
  - `W08`, `W10`, `W11` & Roadmap (`w08_reports_page.dart`, `w10_audit_page.dart`, `w11_settings_page.dart`, `roadmap_page.dart`): CSV summary copy, filterable audit table, complete Disclosures (Simulated OTP, Simulated UPI, Buyer Sandbox, Groq, Lyzr), and `RoadmapBanner` pages (`/inventory`, `/loans`, `/meetings`, `/learning`).
  - `W09` (`layout/w09_ai_coordinator_rail.dart`): Right rail collapsing `< 1024 px` into `w09_fab_toggle` end-drawer; 3 prompt chips, Tamil/English input, citations + timestamps, `"Send to Kavitha's phone for approval"`, offline/consent disabled banner, and exact provider footer (`"Kuralvi AI - Lyzr"`, `"Groq (fallback)"`, or static fallback).
- **Tamil Font Rendering & Build Security:**
  - `flutter build web --release` (Flutter 3.38.3 default CanvasKit + Wasm dry-run clean) renders bundled `NotoSansTamil` / `BalooThambi2` glyphs reliably across desktop browsers; `.github/workflows/deploy-web.yml` runs `scripts/check_secrets.py` over `build/web`.

---

## 4. Tests
- `server/tests/test_dashboard_api.py`: RBAC (`member` 403, `operator` read 200), seeded 15-member 68% progress + Jaya forecast risk, order detail diffs/daily points, PII-free members, audit, and announcements.
- `packages/kuralvi_api/test/kuralvi_api_test.dart`: `DioDashboardClient` round-trips.
- `apps/dashboard_web/test/dashboard_web_test.dart` & `widget_test.dart`: W01–W11 flows across `1440x960` and `800x800` viewports, `demo_world.json` 15-member parity, 15 s polling, EN/தமிழ் toggle, W09 Lyzr/Groq footers & offline disable.
