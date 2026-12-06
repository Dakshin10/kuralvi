# 11 — Navigation (App + Website)

One Android app with **role-based shells** (leader / member / approver / operator) and one **website** for leader, bookkeeper and café operator. Navigation follows the CollectiveOS mockups.

## 1. Global rules (app)
- **Bottom navigation, 5 items.** Leader: Home · Orders · Members · Payments · More. Member: Home · My Work · (🎙️ Speak) · Earnings · More.
- **Voice entry:** leader — hero "Speak to your SHG Assistant" card on Home + mic FAB on Orders/Members/Payments; member — centre mic tab.
- **Max depth 3** from a tab; deeper = bottom sheet.
- **Back** returns to previous; on a tab root → Home; on Home → "Exit?" (spoken).
- **🔊 Read-aloud** in every app bar; **sync dot** on every screen.
- **PIN re-prompt** before approvals, payments, disputes, profile switch.
- **Offline screen** (L14 / M13) shown once when connectivity drops, then a badge.

## 2. Member shell

```mermaid
graph TD
    ROOT((Member)) --> H["🏠 Home — M03"]
    ROOT --> W["🛍 My Work — M06"]
    ROOT --> S(("🎙️ Speak — M04/M05"))
    ROOT --> E["₹ Earnings — M07"]
    ROOT --> MO["☰ More — M14"]
    H --> M06b[My Work]
    H --> M04[Report Progress]
    H --> M07b[My Earnings]
    H --> M11[Messages / Group chat]
    W --> M04
    E --> M08["Why this amount?"]
    M08 --> M09[Raise a problem]
    E --> M10[Agree to payment]
    E --> M12[Payment received]
    MO --> M11
    MO --> S07[Settings & sync]
    MO --> S08[Help]
    MO --> M01[Switch profile]
```

Routes (go_router):
```
/m/home  M03 · /m/work  M06 · /m/work/:orderId/report  M04 · /m/speak  M05 (modal)
/m/earnings  M07 · /m/earnings/:lineId/why  M08 · /m/earnings/:lineId/dispute  M09
/m/earnings/:ledgerId/agree  M10 · /m/payments/:txnId  M12 · /m/messages  M11
/m/more  M14 · /settings  S07 · /help  S08 · /offline  M13
```

## 3. Leader shell

```mermaid
graph TD
    ROOT((Leader)) --> H["🏠 Home — L01"]
    ROOT --> O["📋 Orders — L12"]
    ROOT --> MB["👥 Members — L10"]
    ROOT --> P["💳 Payments — L09"]
    ROOT --> MO["☰ More — L16"]
    H -->|Speak card / FAB| V["L02 Listening"] --> U["L03 AI understanding & approval"]
    U --> F["L04 Feasibility & profit (sheet)"]
    U --> AL
    F --> AL["Order ORD-x · Allocation tab — L05"]
    O --> OD["Order ORD-x"]
    OD --> AL
    OD --> PR["Progress tab — L06"]
    OD --> DT["Details tab — L08"]
    PR --> RS["L07 Reassignment (sheet)"]
    H -->|Needs you| RS
    H -->|Needs you| P
    P --> PT["This Order / All Payments / Ledger tabs"]
    PT --> UPI["L09a Pay via UPI (sheet)"]
    MB --> L11[Member detail]
    MB --> L13[Assisted entry]
    MO --> CL[Clients]
    MO --> L15[Group chat & announcements]
    MO --> L19[Monthly summary]
    MO --> L17[Rules & approvers]
    MO --> L14[Sync center]
    MO --> L18[Activity log]
    MO --> S07[Settings]
```

Routes:
```
/l/home  L01 · /l/speak  L02 (modal) · /l/speak/confirm  L03
/l/orders  L12 · /l/orders/:id?tab=allocation|progress|details  L05/L06/L08
/l/orders/:id/feasibility  L04 (sheet) · /l/orders/:id/reassign  L07 (sheet)
/l/members  L10 · /l/members/:id  L11 · /l/members/assist  L13
/l/payments?tab=order|all|ledger  L09 · /l/payments/pay/:memberId  L09a
/l/more  L16 · /l/clients · /l/chat  L15 · /l/summary  L19 · /l/rules  L17 · /l/sync  L14 · /l/activity  L18
```

## 4. Approver & operator
- **Second approver:** member shell + "Approvals" card on Home + Payments tab in approve-only mode.
- **Café / bookkeeper operator:** leader shell subset — Home (read-only), Members → Assisted entry, Sync center; no approvals or payments.

## 5. Website navigation

```mermaid
graph LR
    LOGIN[W01 Login] --> HOME[W02 Home / Dashboard]
    HOME --- CO[W03 Clients & Orders]
    HOME --- WM[W04 Work & Members / Progress Tracker]
    HOME --- PAY[W05 Payments & Ledger]
    HOME --- CHAT[W06 Group Chat]
    HOME --- INV[W09 Inventory — roadmap]
    HOME --- AN[W07 Analytics & Reports]
    HOME --- AI[W08 AI Assistant]
    HOME --- SET[W11 Settings]
    CO --> ODP["Order Details side panel"]
    ODP --> ALLOC["Edit allocation dialog"]
    PAY --> UPIP["Pay via UPI side panel"] --> OK["Payment recorded modal"]
    HOME --> ACT[W10 Activity]
```

| Sidebar item | Route | Page |
|---|---|---|
| Home | `/` (logged in) | W02 |
| Clients & Orders | `/orders`, `/orders/:id` (panel), `/clients`, `/clients/:id` | W03 |
| Work & Members | `/members`, `/members/:id`, `/schedule` | W04 |
| Progress Tracker | `/progress`, `/progress/:orderId` | W04 |
| Payments & Ledger | `/payments?order=`, `/payments/ledger` | W05 |
| Group Chat | `/chat`, `/chat/:channel` | W06 |
| Inventory | `/inventory` | W09 (roadmap) |
| Analytics & Reports | `/analytics?range=` | W07 |
| AI Assistant | `/assistant` | W08 |
| Settings | `/settings/*` | W11 |
| Activity | `/activity` | W10 |
| Login | `/login` | W01 |
| Public page | `/welcome` | W12 (P2) |

Top bar: SHG switcher · global search (Ctrl+K → results grouped Orders / Clients / Members / Transactions) · sync chip · notifications · profile menu (language, role switch, logout).
Deep-linkable panels: `/orders/ORD-0108` opens the list with the Order Details panel open; `/payments?order=ORD-0108&pay=mem_lakshmi` opens the Pay panel.

## 6. Cross-surface links
| Event | App | Website |
|---|---|---|
| Delay alert | push → `/l/orders/:id?tab=progress` | toast + Progress Tracker badge |
| Proposal created on web ("Send to phone") | push → proposal sheet | "Waiting for Meena's approval" chip |
| Member agreed / disputed | Payments tab updates | Payments approval strip updates |
| Payment recorded (either surface) | member push "₹2,800 paid" → M12 | ledger row + receipt |

## 7. Notifications & deep links (app)
| Notification | Deep link | To |
|---|---|---|
| New task | `kuralvi://m/work/:orderId` | Member |
| Daily reminder 7 pm | `kuralvi://m/speak?intent=report` | Member |
| Delay alert | `kuralvi://l/orders/:id?tab=progress` | Leader |
| Proposal waiting | `kuralvi://l/orders/:id/reassign` | Leader |
| Ledger published | `kuralvi://m/earnings` | Member |
| Approval needed | `kuralvi://l/payments?tab=order` | Leader, approver |
| Payment recorded | `kuralvi://m/payments/:txnId` | Member |
| New chat message | `kuralvi://m/messages` / `kuralvi://l/chat` | All |

## 8. Voice navigation (app)
"வீடு / home" → Home · "என் வேலை" → My Work · "என் சம்பளம்" → Earnings · "புது ஆர்டர்" → L02 · "பணம் கொடு / pay" → Payments · "படிச்சு காட்டு" → read screen · "பின்னால்" → back.
