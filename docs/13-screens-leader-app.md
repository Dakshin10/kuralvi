# 13 — Screens: Leader App (+ Approver & Assisted modes)

Same app as members; leader shell bottom nav: **Home · Orders · (🎙️) · Group · More**.

---

### L00 — Leader setup
Group name (voice/text), village, district, members count estimate, OTP (simulated banner: "Demo code 123456"), then S03 for her own profile, then **L17 rules** quick setup (default dispute window, second approver to pick later).

### L01 — Leader Home (mockup: *Vanakkam, Kavitha*)
```
┌──────────────────────────────┐
│ (K) வணக்கம், கவிதா     🔔 🔊 ●│
│ Group Leader · Mullai SHG    │
├──────────────────────────────┤
│ ┌───────────┐ ┌────────────┐ │
│ │ Active    │ │ Group      │ │
│ │ Orders  3 │ │ Progress   │ │
│ │           │ │ 68% ██████░│ │
│ └───────────┘ └────────────┘ │
│ ┌──────────────────────────┐ │
│ │ Pending Payouts ₹28,450  │ │  ← red/accent figure
│ └──────────────────────────┘ │
│ ⚠ NEEDS YOU (agent inbox)    │
│ ┌──────────────────────────┐ │
│ │🔴 Jaya is 4 days behind   │ │
│ │  Suggested: move 15 bags ›│ │ → L07
│ ├──────────────────────────┤ │
│ │🟣 Payout ready: 2 of 3 ✓ ›│ │ → L09
│ └──────────────────────────┘ │
│ ┌────┐┌────┐┌────┐┌────┐     │
│ │🎙️New││👥Allo││📈Track││🛍Sales│ │  ← mockup grid
│ │Order││cate ││Prog ││Buyers│ │
│ ├────┤├────┤├────┤├────┤     │
│ │📦Inv││🏦Loan││👥Meet││ … │     │  ← roadmap tiles labelled "soon"
│ └────┘└────┘└────┘└────┘     │
│ 🏠Home 📦Orders (🎙️) 👥Group ☰  │
└──────────────────────────────┘
```
- **Agent inbox** = pending proposals + alerts, sorted by urgency; each has the plain-language reason. This is the visible face of the agent.
- **Voice on open:** "3 orders active. One member behind. One payout waiting for approval."
- **FR-05, FR-06, FR-10.**

### L02 — Voice Order Intake (mockup)
```
┌──────────────────────────────┐
│ ← Voice Order Intake     🔊  │
│            ( 🎙️ )            │
│  "செய்தலைப் பற்றி சொல்லுங்கள்" │
│ (Example: 500 பைகள், 20 நாட்கள்)│
├──────────────────────────────┤
│ Understood Order          ✎  │
│  Product   : Cloth Bag       │
│  Quantity  : 500 bags        │
│  Deadline  : 20 days (20 Dec)│
│  Rate/bag  : ₹70  ← for members│
│  Price/bag : ₹100 ← from buyer │
│  Buyer     : (optional)      │
│  Missing ⚠ : none            │
│ [ Create Order ]             │
└──────────────────────────────┘
```
- Fields fill progressively; missing ones show ⚠ and the agent asks for them by voice.
- Low-confidence fields show amber underline + "Did I hear right?".
- Source badge per field: 🎙️ heard / ✎ edited / 🤖 AI-cloud (if escalated).
- **Distinguish buyer price vs member rate** — common confusion; agent asks "இது வாங்குபவர் விலையா, உறுப்பினர் கூலியா?" if ambiguous.
- **FR-01.**

### L03 — Understood Order (confirmation sheet)
Bottom sheet with large read-back (spoken) + ✓ Confirm / ✎ Edit / ✗ Cancel. Confirm → L04.

### L04 — Feasibility & Costing (council-added)
```
┌──────────────────────────────┐
│ ← Can we do this order?  🔊  │
│ CAPACITY                     │
│  15 members · ~32 bags/day   │
│  Est. finish: 17 days ✓      │
│  (deadline 20 days)          │
│ COST PER BAG                 │
│  Cloth+thread+label   ₹24    │
│  Member pay (rate)    ₹70    │
│  Transport/other      ₹6     │
│  Group fund (0%)      ₹0     │
│  ─────────────────────────   │
│  Cost                 ₹100   │
│  Buyer pays           ₹100   │
│  Margin               ₹0  🟠 THIN│
│ ┌──────────────────────────┐ │
│ │🟠 No profit for the group.│ │
│ │ Suggested price ₹110/bag │ │
│ │ (10% margin) = ₹55,000   │ │
│ └──────────────────────────┘ │
│ [Edit costs] [Accept ₹100] [Ask ₹110]│
└──────────────────────────────┘
```
- LOSS state: red card "You will lose ₹10,000"; Accept requires a spoken/typed reason (logged).
- "Ask ₹110" drafts buyer message (proposal; sandbox send).
- BOM editable (item, qty per bag, price) with defaults per product template.
- **FR-02.**

### L05 — Allocation (mockup: *Allocation (500 bags)*, Auto Suggestion | Manual)
```
┌──────────────────────────────┐
│ ← Allocation (500 bags)  🔊  │
│ [Auto Suggestion ●] [Manual] │
│ Suggested (capacity & past work)│
│  👤 Meena     40  (2/day×20) ›│
│  👤 Revathi   35             ›│
│  👤 Jaya      25  (busy 3 days)│
│  … 12 more (expand)          │
│ ─────────────────────────────│
│  Total                 500 ✓ │
│ ┌──────────────────────────┐ │
│ │✅ Matches group capacity  │ │
│ │ (15 members, 20 days)    │ │
│ └──────────────────────────┘ │
│ [ Approve Allocation ] (PIN) │
└──────────────────────────────┘
```
- Tap row → reason sheet + stepper to adjust; total turns red if ≠ 500 and Approve disables with spoken reason.
- Fairness hint: "Revathi got the most last 2 orders — rotated down by 2".
- Mockup note: mockup rows show 200/175/125 for three names; in the build, rows are **per member** (15 rows) or tier groups clearly labelled "5 members × 40".
- After approve: members notified; delivery ticks ✓✓ appear per row. **FR-03.**

### L06 — Order detail
Header (product, qty, deadline, status chip, days left); progress bar 340/500; **per-member table** (assigned / done / % / forecast / state icon) sortable by "behind first"; timeline of events (created, allocated, reassigned, ledger…); actions: Allocation, Delay, Ledger, Close order.

### L07 — Delay & Reassignment
```
┌──────────────────────────────┐
│ ← Jaya is behind         🔊  │
│ Forecast: 24 Dec (4 days late)│
│ Pace: 2.5/day · Left: 50     │
│ ┌ Suggestion ───────────────┐│
│ │ Move 15 bags from Jaya:    ││
│ │  → Meena  +8 (2 free days) ││
│ │  → Revathi +7 (ahead)      ││
│ │ New finish: 19 Dec ✓       ││
│ └───────────────────────────┘│
│ [Approve] [Edit] [Ask buyer +3 days] [Not now]│
└──────────────────────────────┘
```
- No blame language; reason codes only if member chose to share (e.g., "busy").
- **FR-05, FR-06.**

### L08 — Ledger review & disputes
Pool card (order value − materials − other − fund = pool) with reconciliation tick "Σ members = ₹35,000 ✓"; verification badge "Phone = Server ✓" / "Waiting for 2 phones to sync"; member lines list; dispute section (open first) with claim vs record, audio of member's words (transcript), Accept (→ recompute) / Reject (note required, spoken to member). Publish button starts dispute window. **FR-07, FR-09.**

### L09 — Payout approval (group approval)
```
┌──────────────────────────────┐
│ ← Approve payout ₹35,000 🔊  │
│ ✅ Ledger checked (phone=server)│
│ ✅ No open problems           │
│ ✅ Problem window closed      │
│ ✅ Leader: Kavitha  10:05     │
│ ⬜ 2nd approver: Selvi        │
│ ⬜ Members agreed: 9/15 (need 8)│ ← ✅
│ ─────────────────────────────│
│ Pays to 15 members via       │
│ UPI (SIMULATED — no real money)│
│ [ Release payout ] (disabled)│
│ "Waiting for Selvi"          │
└──────────────────────────────┘
```
- Approver mode: same screen, only "Approve / Reject with reason".
- Release requires online; otherwise "Will release when online" is **not** offered (money is never queued blind) — shows "Connect to release".
- **FR-10.**

### L10 — Group (members list)
Search; member rows: avatar, name, skills chips, current load bar, last report "today/2 days ago", sync state of her phone; FAB "+ Add member" (S03 flow / QR invite).

### L11 — Member detail
Profile, capacity per product (editable), availability calendar (block dates with reason codes), current tasks, history (orders, pace), earnings summary (leader view), consent status, reset PIN.

### L12 — Orders list
Tabs: Active · Completed · Drafts. Card per order with progress, due chip, risk dot. "+ New order" (voice or form).

### L13 — Assisted entry (bookkeeper / JanAI Café)
Pick member → consent line spoken to member → member says "ஆம்" (or operator ticks "member present, agreed" + witness) → record progress/dispute on her behalf → card labelled "Recorded by Selvi for Meena". Batch mode for weekly meeting: grid of members × today's units. **FR-13.**

### L14 — Sync Center
Counts by state (📱 n / ⏳ n / ☁️✓ n / ✓✓ n); list of waiting items; rejected items needing action (conflict diff: "Your phone: 40 / Server: 35 — choose"); "Sync now"; members whose phones haven't synced in 2+ days. **FR-11.**

### L15 — Announcements
Compose by voice (transcribed, editable) or record audio; preview TTS; send → queued; per-member delivered/heard ticks.

### L16 — More
Rules & approvers (L17) · Announcements · Sync Center · Activity (L18) · Settings · Help · Switch profile · Disclosures.

### L17 — Group rules & approvers
Payout rule template (piece-rate default, rate), group fund %, leader stipend, dispute window, member agreement %, second approver picker. Changes require leader PIN + are versioned; rules apply to **new** orders only (shown clearly).

### L18 — Activity (audit)
Chronological feed: "🤖 Kuralvi suggested … · ✅ Kavitha approved 10:05" filterable by order/member/type. Read-only.

---

## Leader-side empty / error states
| Situation | UI |
|---|---|
| No members yet | Group tab shows "Add your first member" with QR |
| Allocation infeasible | Red banner "Short by 60 bags — extend deadline, add members, or share with another SHG" |
| Cloud AI unavailable | Small chip "Offline mode — voice still works" |
| Ledger mismatch | L08 banner "Recheck needed" + list of phones not yet synced |
