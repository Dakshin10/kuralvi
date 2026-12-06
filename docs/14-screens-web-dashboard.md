# 14 — Screens: Website (Leader / Bookkeeper / Café)

Reference: CollectiveOS web mockups — **Dashboard, Clients & Orders (with Order Details panel), Payments (with Pay via UPI + success modal), Analytics & Reports** (green). Built in **Flutter Web** (`apps/dashboard_web`, shares `kuralvi_domain`, `kuralvi_ui`, `kuralvi_api`). Desktop 1440 px; 1024 px collapses the sidebar to icons and side panels become full-screen sheets; < 768 px shows "Use the Kuralvi app on your phone" with links.

## Global shell

```
┌──────────────┬──────────────────────────────────────────────────────────────┐
│ [logo]       │ (👥) Thendral Women SHG ▾   [🔍 Search clients, orders… Ctrl+K]  │
│ Kuralvi      │      Ariyalur, Tamil Nadu   ● Online · 13/15 phones synced 🔔● (MR) Meena R. ▾│
│ SHG Business │──────────────────────────────────────────────────────────────│
│ Assistant    │                                                              │
│ ──────────── │   <page>                                                     │
│ 🏠 Home      │                                                              │
│ 📋 Clients & │                                                              │
│    Orders    │                                                              │
│ 👥 Work &    │                                                              │
│    Members   │                                                              │
│ 📊 Progress  │                                                              │
│    Tracker   │                                                              │
│ 💳 Payments &│                                                              │
│    Ledger    │                                                              │
│ 💬 Group Chat│                                                              │
│ 📦 Inventory │                                                              │
│ 📈 Analytics │                                                              │
│    & Reports │                                                              │
│ ✨ AI        │                                                              │
│    Assistant │                                                              │
│ ──────────── │                                                              │
│ 📶 Phones:   │                                                              │
│ 13/15 synced │                                                              │
│ ⚙ Settings   │                                                              │
│ [illustration│                                                              │
│ "Empowering  │                                                              │
│  Women       │                                                              │
│  Collectives"│                                                              │
└──────────────┴──────────────────────────────────────────────────────────────┘
```
- **Sidebar:** dark green, active item = light-green pill (one accent everywhere, not coral on some pages).
- **Top bar:** SHG switcher (single SHG in MVP; federation roadmap), global search (orders, clients, members, transactions; Ctrl+K), **connection/sync chip**, notifications, profile menu (language EN | தமிழ், switch role, logout).
- The mockup's sidebar "Offline Mode — Active" card is reinterpreted: the website itself needs internet, so the card shows **the group's phones'** sync state ("13/15 phones synced · last 10:24").
- Badges: Group Chat unread count, Orders "3 Active".

---

### W01 — Login
Phone → OTP (simulated banner) → pick SHG (if many) → role. Café operator sees an "Assisted mode" ribbon.

### W02 — Home / Dashboard
```
Vanakkam, Meena! 👋                                          [📅 Tue, 26 Nov]
Here's how Thendral Women SHG is doing today.
┌Active Orders 8 ›──────┐┌Total Members 15 ›┐┌Pending Payments ₹42,000 ›┐┌This Month's Revenue ₹2,35,000 ›┐
│4 in progress · 3 due soon││All active       ││6 members · 2 orders       ││↑ +18% vs last month            │
┌ Production & Revenue Trend (Last 6 Months) ─────────────┐┌ This Month's Goal ───────────┐
│ bars = units produced · line = revenue (₹) · dual axis  ││ 8,000 units                  │
│ Jun … Nov                                               ││ ████████████░ 6,800 (85%)    │
│                                                         │├ ✨ AI Coordinator ──────────┤
│                                                         ││ "On track! At current pace  │
│                                                         ││  the goal completes 28 Nov" ›│
└─────────────────────────────────────────────────────────┘└──────────────────────────────┘
┌ Orders Due Soon  View All → ────┐┌ Pending Payments  View All → ───┐┌ Recent Activity  View All → ──┐
│ Client & Order | Qty | Deadline | Status ││ Member | Amount | For Order | [Pay now] ││ ✓ Lakshmi completed 30 units · 14m │
│ Chennai Textiles · Cotton tote | 500 | 29 Nov | Due soon ││ Lakshmi | ₹7,000 | Chennai Textiles ││ + New order from Chennai Textiles  │
│ Madurai Exports | 200 | 24 Nov | ⚠ Overdue  ││ …                               ││ ↔ Work reassigned 50 units         │
└──────────────────────────────────┘└─────────────────────────────────┘│ ₹ Payment ₹10,500 to Jaya          │
```
- KPI tiles link to their pages. AI insight = deterministic forecast, phrased by Groq when online (template fallback).
- "Pay now" opens the W05 Pay panel; disabled with tooltip if that order's ledger isn't group-approved yet.
- Polls `/v1/dashboard/summary` every 15 s.

### W03 — Clients & Orders
Header "Clients & Orders · Manage clients, track orders, and ensure timely delivery" + **[+ Create new order]**.
KPI row: Active Orders · Clients · Completed (this month) · Revenue (this month).
Tabs **Orders | Clients**.
- **Orders table:** Order ID · Client (name + city) · Product (thumb + name + category) · Quantity · Rate (₹/unit to members) · Deadline (+ "20 days left") · Status chip (New / In Progress / Completed / Delivered / Paid / Overdue) · ›. Filters: All orders ▾, All status ▾, deadline range, search. Pagination.
- **Selected row → Order Details side panel (right, ~480 px):**
  - Header: ORD-0108 · status chip · product image · title · description.
  - **Client Information** (name, location, phone, email) + **Deadline card** (date + "20 days left").
  - **Client Notes** strip.
  - **Assigned Members (n)**: Member · Allocated · Completed · Progress % · [✎ Edit Allocation] (editor; leader approval required).
  - **Overall Progress** `205 / 500 bags 41%`.
  - **Profitability:** Total cost (est.) · Order price · Expected profit · Margin chip (OK / THIN / LOSS) — from `kuralvi_domain.costing`.
  - **Order Pipeline:** New → In Progress → Completed → Delivered → Paid (buyer) stepper; actions *Mark delivered*, *Record buyer payment*.
- **Create new order dialog:** client (pick/create), product, quantity, deadline, buyer price, member rate, BOM lines (product-template defaults) → live profitability → *Create & suggest allocation*. Optional "🎙️ Dictate" (browser mic → Groq Whisper; online).
- **Clients tab:** Name · City · Contact · Orders · Revenue · Last order · Notes; client page with order + buyer-payment history.

### W04 — Work & Members · Progress Tracker
- **Members:** name (Tamil + English), role, skills, daily capacity, current load, last report, phone sync, UPI ID ✓, consent ✓. Member page: history, pace chart, earnings (leader/approver), availability calendar.
- **Work & Schedule:** timeline (orders × members), blocked dates.
- **Progress Tracker:** per-order daily stacked chart, forecast vs deadline line, delay alerts with **reassignment proposals** (approve here with step-up OTP, or "Send to Meena's phone").

### W05 — Payments & Ledger
```
Payments · Member earnings, payouts and transaction records
┌₹12,84,320 Lifetime Earnings┐┌₹1,76,500 This Month (Dec)┐┌₹42,350 Pending Amount┐┌₹1,34,150 Paid This Month┐
┌ [bag] Order #ORD-1047 · In Progress · Cotton Tote Bags – 500 units   Completed 500/500 ██████ 100% ┐
│ 📅 Deadline 20 Dec (5 days left)   🏛 Client: GreenBasket Exports          [Order ▾ selector]     │
├ Approval: ✅ Ledger checked (phones = server) ✅ Meena ✅ Selvi ✅ 9/15 members agreed ─────────────┤ ← added
┌ Member Payments (10 Members)                [⬇ Export (PDF)] [⚡ Pay all pending (₹42,350)] ┐
│ ☐ | Member Name | Assigned | Completed | Rate | Amount Owed | Status | Action                 │
│ ☑ | மீனா (Meena) | 60 | 60 | ₹70 | ₹4,200 | ✓ Paid | [View Receipt]                      │
│ ☐ | லட்சுமி (Lakshmi) | 70 | 70 | ₹70 | ₹4,900 | ⏱ Pending | [⚡ Pay via UPI]             │
│ ☐ | காமாட்சி (Kamatchi) | 50 | 50 | ₹70 | ₹3,500 | ◷ Partial (₹2,000) | [Pay Balance (₹1,500)] │
│ Total | 500 | 500 | ₹70 | ₹35,000 | Paid ₹23,150 · Pending ₹42,350                       │
└───────────────────────────────────────────────────────────────────────────────────────────┘
┌ Transaction Ledger                                                              [⬇ Export] ┐
│ 🔍 member/order/txn id | All Orders ▾ | All Members ▾ | All Status ▾ | 📅 date range        │
│ Date & Time | Transaction ID | Member | Order | Amount | Method | Status | Receipt ⬇        │
└────────────────────────────────────────────────────────────────────────────────────────────┘
```
- **Pay via UPI side panel:** member (Tamil + English), SHG, amount, member UPI ID (copy), choose app (GPay / PhonePe / Paytm / any) → desktop shows a **UPI QR** (`upi://pay?…`) to scan with the leader's phone; mobile browser opens the UPI intent → *"I've paid"* → optional UTR → **Payment recorded ✓** modal (amount, member, reference, date/time, paid via, View receipt, Done). Footer: "Payment happens in your UPI app · Kuralvi records it."
- Pay buttons disabled until group approval completes; tooltip lists what's missing.
- **Pay all pending** walks through members one QR at a time with a counter.
- Partial payments supported; receipt PDF per transaction; member notified on her phone.

### W06 — Group Chat
Channels (Group · per-order · Leaders); thread with text + voice notes (play), pinned announcements, "Send announcement". Messages sync to phones (not real-time; 15 s polling). Unread badge.

### W07 — Analytics & Reports
Header + period picker (Last 30 days ▾, custom) + **[Generate Report]** (PDF/CSV).
- KPI row with deltas: Total Revenue · Total Units Completed · Orders Fulfilled (8 of 9, 88.9%) · Member Earnings (Total).
- **Revenue Over Time** (stacked area by product, tooltip per day; By Product / By Client).
- **Weekly Production Output** (stacked bars by member, top 4 + Others).
- **Member contributions** (leader/approver only): Member · Earnings · Units · On-time rate; sortable; **no rank medals** (mockup leaderboard reworded — `26` §3).
- **Order Fulfilment Metrics:** on-time rate, average order cycle time, on time / in progress / delayed counts.
- Server-computed from synced data; "Data as of 10:24 (13/15 phones synced)".

### W08 — AI Assistant
Full-page coordinator: chips ("How is our current order progressing?", "Suggest a plan to meet the deadline", "Summarise this month's earnings", "Which client orders the most?"); input "Ask in Tamil or English"; optional browser mic. Groq + read-only tools; plans return as proposal cards (approve here with step-up OTP or on the phone). Answers show data timestamp.

### W09 — Inventory (P2, roadmap banner unless built)
Materials stock, issued to members, finished goods.

### W10 — Activity / Audit
Feed/table (actor human/agent/system), hash-chain "Log intact ✓", export.

### W11 — Settings
Group profile, roles, approvers & rules, client/product templates (BOM defaults), language default, cloud-AI consent summary, **Disclosures** (UPI handoff, simulated OTP/SMS), API status.

### W12 — Public landing page (P2)
Static page at `/` before login: what Kuralvi is, APK download, partner contact.

## Web component inventory (`kuralvi_ui`)
App shell (sidebar, top bar, SHG switcher, search palette) · KPI tile with delta · chart cards (`fl_chart`: dual-axis bar+line, stacked area, stacked bar) · data table (`data_table_2`: selection, sort, sticky header, pagination) · status chip · Tamil-initial avatar · side panel · modal · pipeline stepper · progress bar · approval strip · UPI QR panel (`qr_flutter`) · receipt PDF (`pdf` + `printing`) · toast · empty state · RoadmapBanner.
