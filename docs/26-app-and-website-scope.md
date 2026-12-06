# 26 — App + Website: Scope & Feature Parity

**Change (v1.2, 2 Dec 2026):** Kuralvi ships as **two first-class products** — an **Android app** (leader + member, voice-first, offline) and a **website** (leader / bookkeeper / café operator, data-rich, desktop). The reference is the CollectiveOS mockup set (11 app screens + Dashboard, Clients & Orders, Payments, Analytics & Reports pages). The earlier Kuralvi purple mockup stays as a secondary reference.

Both are built with **Flutter** from one Dart workspace (`24`) and share the domain engine, API client, translations and design system, so the numbers on the phone and the website always match.

## 1. Who uses which

| Person | Android app | Website |
|---|---|---|
| Group leader | Daily: voice orders, approvals, alerts, pay members | Weekly / at café: clients, orders, payments, ledger, analytics, reports |
| Member | Daily: my work, report progress, earnings, messages | — (no website account in MVP) |
| Second approver / bookkeeper | Approvals, assisted entry | Ledger, payments, exports, reports |
| JanAI Café operator | Assisted entry | Assisted entry for many members, printing reports |
| Federation / NGO (roadmap) | — | Multi-SHG view (SHG switcher) |

## 2. Module × surface matrix

Priority: **P0** = must be in the hackathon demo · **P1** = build if on schedule · **P2** = visible roadmap screen (labelled).

| Module | App (leader) | App (member) | Website | Priority |
|---|---|---|---|---|
| Dashboard / Home (KPIs, voice entry) | ✅ Screen 1 | ✅ Screen 7 | ✅ Dashboard | P0 |
| Voice assistant (Tamil) | ✅ Screens 2–3 | ✅ Screen 8 | ⚪ AI Assistant chat (text; mic optional in browser) | P0 app / P1 web |
| Clients (buyers) | ⚪ pick/create client in order | — | ✅ Clients tab | P1 |
| Orders + order pipeline | ✅ Order detail tabs | — | ✅ Clients & Orders + detail panel | P0 |
| Costing & profitability | ✅ feasibility card | — | ✅ Profitability card | P0 |
| Work allocation | ✅ Screen 4 | ✅ My Work (Screen 9) | ✅ Edit allocation | P0 |
| Progress & delay alert | ✅ Screen 5 | ✅ Report progress | ✅ Progress tracker | P0 |
| Reassignment suggestion | ✅ "View suggestion" | notification | ✅ | P0 |
| Payments (payouts) + UPI | ✅ Screen 6 | ✅ Earnings (Screen 10) | ✅ Payments page + Pay via UPI panel | P0 |
| Transaction ledger + receipts | ✅ Ledger tab | ✅ payment history | ✅ Transaction ledger + export | P0 |
| Group approval (quorum) | ✅ | ✅ agree/dispute | ✅ approvals status | P0 |
| Disputes | ✅ | ✅ | ✅ | P0 |
| Offline mode + sync status | ✅ Screen 11 | ✅ | ⚪ shows online/sync status; web needs internet | P0 |
| Members & work schedule | ✅ Members tab | — | ✅ Members / Work & Schedule | P1 |
| Group chat / messages | ✅ | ✅ Messages | ✅ Group Chat | P1 |
| Analytics & reports | ⚪ summary cards | ⚪ "This month +12%" | ✅ Analytics & Reports + Generate report | P1 |
| Monthly goal + AI coordinator insight | ⚪ | — | ✅ | P1 |
| Inventory (materials, finished goods) | ⚪ | — | ⚪ | P2 |
| Global search (Ctrl+K) | — | — | ✅ | P1 |
| SHG switcher (multi-group) | — | — | ⚪ (single SHG in demo) | P2 |
| Loans, learning, meetings | ⚪ tiles | ⚪ My Records | ⚪ | P2 |
| Public landing page | — | — | ⚪ one static page at `/` before login | P2 |

✅ full · ⚪ partial / labelled roadmap

## 3. What the website must NOT do (by design)
- **No member payout without group approval.** "Pay now" / "Pay all pending" buttons are enabled only after the ledger is approved (`03` §6.6). Before that they read "Waiting for approval (2 of 3)".
- **No money held by Kuralvi.** "Pay via UPI" hands off to the leader's own UPI app (phone) or shows a UPI QR (website); Kuralvi records the transaction (`16` §5).
- **No offline promise on web.** The website needs internet; it shows the sync state of the group's phones and "Last synced" times instead.
- **No public ranking of members.** Leaderboards from the mockup are shown as **"Member contributions"** to leader/approver only, sortable, without rank medals (product plan: scores are for support, never to shame).

## 4. Mockup → Kuralvi mapping (naming)
| Mockup label | Kuralvi |
|---|---|
| CollectiveOS / SHG Business Assistant | **Kuralvi** — "SHG Business Assistant" as subtitle |
| "Speak to your SHG Assistant" | Same (Tamil: "உங்கள் உதவியாளரிடம் பேசுங்கள்") |
| Pay via GPay / PhonePe / Paytm | UPI intent handoff (app) / UPI QR (web) — labelled "Your UPI app" |
| "Secure payment via UPI (NPCI)" | "Paid from your UPI app · Kuralvi records it" (avoid implying NPCI integration) |
| Analytics "Member Performance Leaderboard" | "Member contributions" (leader-only) |
| Thendral / Mullai Women SHG | Demo seed group: **Thendral Women SHG**, Ariyalur (matches new mockups) |
