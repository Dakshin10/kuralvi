# 13 — Screens: Leader App (Android)

Reference: CollectiveOS app mockup screens **1–6, 11** (green). Leader shell bottom nav (5 tabs, as mockup): **Home · Orders · Members · Payments · More**. Voice entry = the big **"Speak to your SHG Assistant"** card on Home + a small mic FAB on Orders/Members/Payments. Every screen: 🔊 read-aloud, sync dot, Tamil default.

Demo seed (`04` §7): **Thendral Women SHG, Ariyalur**; leader **Meena R.**; members incl. Meena K., Lakshmi S., Revathi V., Kalyani A., Selvi P. (second approver), Kavitha (behind schedule). Order **ORD-0108 Jute Bags (Handicraft), 500 units, ₹70/unit to members, deadline 20 Dec**.

---

### L01 — Dashboard (Leader view) · mockup screen 1
```
┌──────────────────────────────┐
│ ☰   [logo] Kuralvi        🔔● │  green app bar
├──────────────────────────────┤
│ வணக்கம், Meena! 👋  [illustr.]│
│ Thendral Women SHG           │
│ Ariyalur, Tamil Nadu         │
│ ┌────────────┐┌────────────┐ │
│ │Active Orders││Total Members│ │
│ │     4      ││     15     │ │
│ ├────────────┤├────────────┤ │
│ │Pending Pay ││This Month's│ │
│ │ ₹28,450 🔴 ││Revenue     │ │
│ │            ││ ₹1,50,000  │ │
│ └────────────┘└────────────┘ │
│ ┌──────────────────────────┐ │
│ │        ( 🎙️ )  red mic    │ │  hero voice card
│ │  Speak to your SHG       │ │
│ │  Assistant               │ │
│ │ Create order, assign     │ │
│ │ work, check progress…    │ │
│ └──────────────────────────┘ │
│ ⚠ Needs you (agent inbox)    │  ← added: delay alerts, approvals,
│  🔴 Kavitha behind 15 units › │     disputes; hidden when empty
│  🟢 Payout ORD-0104 ready  ›  │
├──────────────────────────────┤
│ 🏠Home 📋Orders 👥Members 💳Payments ☰More │
└──────────────────────────────┘
```
- KPI tiles tap-through: Active Orders → L12, Members → L10, Pending Payments → L09, Revenue → L19 summary.
- Voice on open (once/day): "4 orders active. One member behind. ₹28,450 to pay."
- **FR-01, FR-05, FR-10.**

### L02 — Voice Input (Listening) · mockup screen 2
Full-screen green gradient; title "SHG Assistant" + ✕; large pulsing mic; "Listening…"; live waveform; live transcript bubble at bottom (`"நமக்கு 500 பை ஆர்டர் வந்திருக்கு. 20 நாள்ல முடிக்கணும்…"`). Auto-stop after 1.2 s silence; tap mic to stop; "Type instead" link. Shown as a modal route from any mic.

### L03 — AI Understanding & Approval · mockup screen 3
Chat-style sheet:
```
┌──────────────────────────────┐
│ (avatar) SHG Assistant     ✕ │
│        ┌───────────────────┐ │
│        │ நமக்கு 500 பை      │ │  user bubble (transcript)
│        │ ஆர்டர் வந்திருக்கு… │ │
│        └───────────────────┘ │
│ I understood your order:     │
│  🛍 Product   Jute Bags (Handicraft) ✎│
│  ≋  Quantity  500 units        ✎│
│  📅 Deadline  20 days (20 Dec) ✎│
│  ₹  Buyer price  — (ask)       │  ← asks if missing
│  🏷 Client   TN Handicrafts ▾   │
│ ┌──────────────────────────┐ │
│ │ Shall I create this order │🔊│
│ │ and prepare a work        │ │
│ │ allocation for 15 members?│ │
│ └──────────────────────────┘ │
│ [ ✓ Yes, create and assign ] │
│ [ ✎ Edit details ]           │
└──────────────────────────────┘
```
- Missing/low-confidence fields show amber + a spoken question; source badge 🎙️/✎/☁️.
- "Yes" → feasibility & costing check runs; if THIN/LOSS, **L04 sheet appears before allocation**; otherwise straight to L05 with the proposal.
- **FR-01, FR-02.**

### L04 — Feasibility & Profit check (sheet)
Capacity line ("15 members can finish in ~17 days ✓"), cost per unit breakdown, buyer price, margin chip **OK / THIN / LOSS**, suggested price, actions *Accept / Ask buyer ₹X / Edit costs*. Same numbers as the website Profitability card. **FR-02.**

### L05 — Order: Allocation tab · mockup screen 4
```
┌──────────────────────────────┐
│ ← ORD-0108                  ⋮ │
│ [bag img] Jute Bags (Handicraft)│
│ Qty: 500 · Deadline: 20 Dec  │
│ [Allocation●] [Progress] [Details]│
│ Work Allocation (15 Members) │
│ ████████████████ 500/500 assigned ✓│
│ (MK) Meena K.        40 units │
│ (LS) Lakshmi S.      40 units │
│ (RV) Revathi V.      35 units │
│ (KA) Kalyani A.      35 units │
│ (SP) Selvi P.        30 units │
│  … 10 more                    │
│ [ ➤ Notify Members ]          │  = Approve allocation (PIN) + notify
└──────────────────────────────┘
```
- First visit after creation shows the **proposal** state: banner "Suggested by Kuralvi (capacity & past work)" + per-row reason on tap + stepper edit; total turns red if ≠ 500.
- "Notify Members" = approve + send (FCM + in-app; ✓✓ delivered ticks per row afterwards).
- **FR-03.**

### L06 — Order: Progress tab · mockup screen 5
Production Progress `205 / 500 units 41%` bar; rows: avatar, name, `done / assigned`, %; sort "behind first"; **Delay Alert card** (amber): "Kavitha is behind by 15 units. Reassign to available members?" → **View Suggestion** → L07.
- Leader can also record progress for a member here (assisted, labelled).
- **FR-04, FR-05.**

### L07 — Reassignment suggestion (sheet)
"Move 15 units from Kavitha → Meena K. +8 (2 free days), Revathi V. +7 · New finish 19 Dec ✓" · Approve (PIN) / Edit / Ask buyer for +3 days / Not now. **FR-06.**

### L08 — Order: Details tab
Client info (name, location, phone, email), client notes, deadline chip, profitability (cost, price, expected profit, margin %), **order pipeline** New → In Progress → Completed → Delivered → Paid (buyer), timeline, *Mark delivered* / *Record buyer payment* / *Close order & prepare payments*.

### L09 — Payments · mockup screen 6 (tabs: This Order · All Payments · Ledger)
```
┌──────────────────────────────┐
│ ☰ Payments                   │
│ [This Order●] [All Payments] [Ledger]│
│ ┌ 🛍 ORD-0108 – Jute Bags ─┐ │
│ │ Total Payout   ₹35,000   │ │
│ │ Paid            ₹6,550   │ │
│ │ Pending        ₹28,450 🔴│ │
│ └──────────────────────────┘ │
│ ✅ Ledger checked · ✅ Selvi approved · ✅ 9/15 members agreed │ ← approval strip
│ Member Payments              │
│ (MK) Meena K.  60 units ₹4,200 [Paid ✓]  │
│ (LS) Lakshmi S. 40 units ₹2,800 [Pay Now]│
│ (RV) Revathi V. 35 units ₹2,450 [Pay Now]│
│ [ 💳 Pay All Pending (₹28,450) ]│
└──────────────────────────────┘
```
- **Before group approval:** approval strip shows what is missing (⬜ second approver, ⬜ members 6/8) and Pay buttons are disabled with the spoken reason. Leader/approver approve here (PIN).
- **Pay Now (one member):** opens L09a.
- **Pay All Pending:** steps through members one by one (UPI apps allow one payee per transaction); progress "3 of 12 paid".
- **Partial:** amount field editable → status *Partial (₹2,000)*, button becomes *Pay Balance (₹1,500)*.
- **All Payments tab:** all orders' payouts by member; **Ledger tab:** transaction list (date, txn id, member, order, amount, method, status, receipt).
- **FR-07, FR-10, FR-20.**

### L09a — Pay via UPI (bottom sheet)
Member name (Tamil + English), amount, member UPI ID (masked, copy), "Open in your UPI app" → Android UPI intent (`upi://pay?pa=…&pn=…&am=…&tn=ORD-0108`) → returns → **confirm status**: app reads intent response if provided (`Status=SUCCESS&txnRef=…`); if not provided, leader confirms "Paid" and enters/pastes UTR (optional). Receipt saved; member gets "₹2,800 paid by Meena" message read aloud. Labelled: "Payment happens in your UPI app. Kuralvi only records it." *(Prototype fallback if intent blocked: mark as paid with "Demo/simulated" tag.)*

### L10 — Members (tab)
Search; rows: avatar (initials, coloured), name (Tamil + English), skills chips, current load bar, last report, phone sync state; "+ Add member" (QR invite). Tap → L11.

### L11 — Member detail
Profile, UPI ID (member-confirmed), daily capacity per product, availability calendar, current tasks, history, earnings (leader view), consent status, reset PIN, contributions summary (no ranking).

### L12 — Orders (tab)
Segments Active · Completed · Drafts; cards: order id, product thumb, client, qty, rate, deadline chip ("20 days left"), status chip (New / In Progress / Completed / Delivered / Paid / Overdue), progress bar. "+ New order" (voice or form).

### L13 — Assisted entry (bookkeeper / café)
Pick member → consent line spoken → record progress/dispute on her behalf → labelled "Recorded by Selvi for Lakshmi". Meeting mode: grid of members × today's units.

### L14 — Offline / Sync center · mockup screen 11
Full-screen state when offline is first detected (then a badge):
```
┌──────────────────────────────┐
│         (📶 ✕ icon)           │
│        You're Offline        │
│ The app is working in offline│
│ mode. You can still:         │
│ ✅ Create and update orders   │
│ ✅ Assign and track work      │
│ ✅ Record production          │
│ ✅ Calculate payments         │
│ Your data will sync          │
│ automatically when the       │
│ internet is back.            │
│ [ Continue ]                 │
└──────────────────────────────┘
```
Sync center (More → Sync): counts 📱 / ⏳ / ☁️✓ / ✓✓, waiting items, conflicts to resolve, phones not synced 2+ days, "Sync now". **Note:** *Pay via UPI* needs internet on the phone (UPI itself is online) — offline it shows "Connect to pay".

### L15 — Group chat / Announcements
Group thread (text + voice notes, Tamil TTS play button), pinned announcements, "Send announcement" (voice → text → edit). Messages queue offline and deliver on sync (not real-time). **FR-22.**

### L16 — More
Clients · Inventory (roadmap) · Analytics summary · Rules & approvers (L17) · Sync center · Activity log (L18) · Settings · Help · Switch profile · Disclosures.

### L17 — Group rules & approvers
Payout rule (piece-rate default), group fund %, dispute window, member agreement %, second approver; versioned; applies to new orders.

### L18 — Activity log
"🤖 Kuralvi suggested … · ✅ Meena approved 10:05"; filters; read-only.

### L19 — Monthly summary (from Revenue tile)
This month: revenue, units, orders on time, members paid, goal progress (e.g. 6,800 / 8,000 units), AI one-line insight ("On track to finish the goal by 28 Nov"). Full analytics live on the website.

---

## Empty / error states
| Situation | UI |
|---|---|
| No orders | Hero mic card + "Say your first order" example |
| Allocation infeasible | Red banner: "Short by 60 units — extend deadline, add members, or share with another SHG" |
| UPI app missing / intent blocked | "Show QR instead" or "Mark as paid (enter reference)" |
| Cloud AI unavailable | chip "Offline voice mode" — voice still works |
| Ledger mismatch | Payments tab banner "Recheck needed — 2 phones not synced" |
