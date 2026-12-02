# 14 — Screens: Web Dashboard (Leader / Admin / Café)

Built in **Flutter Web** (same repo, shares `kuralvi_domain`, `kuralvi_ui`, `kuralvi_api` packages — see `24`). Layout from the Kuralvi mockup: **left sidebar (dark purple) · main canvas (light) · right AI Coordinator rail · top bar** with English | தமிழ் toggle and profile. Desktop 1440 px; tablet 1024 px collapses sidebar to icons and the AI rail to a floating button.

```
┌──────────┬──────────────────────────────────────────────┬───────────────┐
│ Kuralvi  │  Mullai SHG Dashboard        [EN|தமிழ்] (K)▾ │               │
│ ──────── │                                              │  AI           │
│ Dashboard│  <page content>                              │  Coordinator  │
│ Orders   │                                              │  Beta         │
│ Members  │                                              │               │
│ Finance  │                                              │  chips +      │
│ Approvals│                                              │  input        │
│ Inventory│                                              │               │
│ Loans    │                                              │               │
│ Meetings │                                              │               │
│ Learning │                                              │               │
│ Reports  │                                              │               │
│ Activity │                                              │               │
│ Settings │  Last synced 2 min ago · Simulated UPI       │               │
└──────────┴──────────────────────────────────────────────┴───────────────┘
```

---

### W01 — Login
Phone number → OTP (simulated banner in demo) → choose group (if many). Café operator login shows "Assisted mode" badge throughout.

### W02 — Dashboard (mockup)
- **KPI row:** Active Orders `3` · Group Progress `68%` (bar) · Total Earnings (This Month) `₹35,000` · Pending Payments `₹28,450` (accent) · **+ New Order** button.
- **Production Progress – Cloth Bag Order:** big bar `340 / 500 bags (68%)`, deadline; table Member / Assigned / Completed / Progress bar / % / Forecast / Risk; "View all members →".
- **Quick Actions:** Take New Order · Record Payment *(buyer payment, manual record)* · Add Expense · Send Announcement.
- **Recent Activity:** feed from audit log (payment recorded, progress updated, order created) with time.
- **Agent Inbox** (added vs mockup): pending proposals with "Approve on phone" note (approvals of money stay on the phone with PIN; web can approve allocation if leader logged in with step-up OTP — configurable).
- **Live update:** polls `/v1/dashboard/summary` every 15 s (no websockets needed at this scale).

### W03 — Orders & Production (list)
Filter: status, due date, product. Columns: Order, Buyer, Qty, Done %, Due, Risk, Margin chip (OK/THIN/LOSS), Status. Row → W04.

### W04 — Order detail
Tabs: **Overview** (costing snapshot, timeline) · **Allocation** (versions v1, v2 with diff + who approved) · **Progress** (daily stacked chart by member; forecast line vs deadline) · **Ledger** (lines, verification hash status, disputes) · **Activity**.
Actions: Export PDF summary, Draft buyer update.

### W05 — Members & Group
Table: name, role, skills, daily capacity, current load, last report, phone sync status, consent ✓. Member page: history, pace chart, earnings (leader-only), availability calendar.

### W06 — Finance & Ledger
- **Order ledgers** list with status chips (Draft / Published / Approved / Paid-Simulated).
- **Ledger view:** pool waterfall (Order value → − Materials → − Other → − Fund → = Pool), member lines, Σ check, verification badge (device hash = server hash), dispute panel.
- **Expenses** entered (materials bills, transport) — inputs to costing/pool.
- **Buyer payments** recorded (advance / balance) — manual entries in MVP.

### W07 — Approvals
Quorum checklist per ledger (same as L09) with live counts of member acknowledgements; shows who is missing; release button (leader, online) → payout batch status table (per member: amount, status, simulated ref, receipt heard?).

### W08 — Reports
Order summary PDF; monthly group summary (orders, on-time %, total paid, avg earnings/member); export CSV. Federation/funder template marked roadmap.

### W09 — AI Coordinator panel (mockup "AI Coordinator (Lyzr) Beta")
- Chips: "How is our current order progressing?" · "Suggest a plan to meet the deadline." · "Summarize this month's earnings."
- Input: "Ask in Tamil or English".
- Answers cite data ("from Order #12, updated 2 min ago"); actionable answers render a **proposal card** with "Send to Kavitha's phone for approval".
- Disabled state when offline / no consent: "AI coordinator needs internet."
- Footer label: "Kuralvi AI · Groq" (show "Powered by Lyzr" only if the Lyzr flag is actually on).

### W10 — Activity (Audit)
Filterable table: time, actor (human/agent/system), action, entity, before→after, proposal link; hash-chain integrity indicator ("Log intact ✓"). Export CSV.

### W11 — Settings
Group profile, rules (read-only mirror of L17; edit requires phone PIN flow or web step-up), approvers, language default, cloud AI consent summary, API/demo mode banners, **Disclosures page** listing every simulated integration.

### Roadmap pages (Inventory, Loans & Support, Meetings & Decisions, Learning)
Static vision page with mockup illustration and a clear **"Roadmap — not part of this prototype"** banner (avoids judges thinking features are faked).

## Component inventory (web)
Flutter widgets: `NavigationRail`/custom sidebar · KPI stat tile · progress bar (labelled) · data table (sortable, sticky header) · status chip (icon + text) · waterfall chart · stacked bar/line chart · timeline · proposal card · quorum checklist · chat rail · toast · empty state · roadmap banner · language toggle.
