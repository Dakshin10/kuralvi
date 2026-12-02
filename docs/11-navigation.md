# 11 — Navigation

One Android app, **role-based shells** (as in the Kuralvi mockup "Same App"). Profile switch changes the shell. A web dashboard for leader/admin/café.

## 1. Global navigation rules
- **Bottom navigation (4 tabs) + centre mic FAB** on every top-level screen. Mic FAB is context-aware (on L02 it means "speak order"; on M03 "report progress").
- **Max depth 3** from a tab (Tab → list → detail). Anything deeper is a bottom sheet.
- **Back** always returns to the previous screen; system back on a tab root returns to Home tab; on Home it asks "Exit?" (spoken).
- **Every screen has a 🔊 Read-aloud button** in the app bar.
- **Sync badge** in app bar on all screens (dot colour = worst pending state).
- **PIN re-prompt** before any approval, dispute, or profile switch.
- Profile avatar (top-left) → profile switcher sheet (shared phones).

## 2. Member shell

```mermaid
graph TD
    ROOT((Member shell)) --> T1["🏠 Home — M03"]
    ROOT --> T2["🧵 Work — M04"]
    ROOT --> FAB(("🎙️ Speak — M05"))
    ROOT --> T3["₹ Earnings — M06"]
    ROOT --> T4["☰ More — M12"]
    T1 --> M04a[M04 Report Progress]
    T1 --> M10[M10 Messages]
    T2 --> M04b[M04 Progress history per order]
    T3 --> M07["M07 Line detail / Why?"]
    M07 --> M08[M08 Dispute]
    T3 --> M09["M09 Agree to payout"]
    T3 --> M11["M11 My Records (savings/loan) — roadmap, read-only"]
    T4 --> M10
    T4 --> S07[S07 Settings & Sync status]
    T4 --> S08[S08 Help — hear how to use]
    T4 --> M01[M01 Switch profile]
```

Routes (go_router):
```
/m/home                         M03
/m/work                         M04 (list) · /m/work/:orderId/report  M04 report
/m/speak                        M05 (modal, fullscreen)
/m/earnings                     M06 · /m/earnings/:lineId  M07 · /m/earnings/:lineId/dispute  M08
/m/earnings/:ledgerId/agree     M09
/m/messages                     M10 · /m/records  M11
/m/more                         M12 · /settings  S07 · /help  S08
```

## 3. Leader shell

```mermaid
graph TD
    ROOT((Leader shell)) --> T1["🏠 Home — L01"]
    ROOT --> T2["📦 Orders — L12"]
    ROOT --> FAB(("🎙️ New order / command — L02"))
    ROOT --> T3["👥 Group — L10"]
    ROOT --> T4["☰ More — L16"]
    T1 --> L07[L07 Delay & Reassignment]
    T1 --> L09[L09 Payout approval]
    T1 --> L06[L06 Order detail]
    FAB --> L03[L03 Understood Order]
    L03 --> L04[L04 Feasibility & Costing]
    L04 --> L05[L05 Allocation]
    T2 --> L06
    L06 --> L05
    L06 --> L07
    L06 --> L08[L08 Ledger review & disputes]
    L08 --> L09
    T3 --> L11[L11 Member detail]
    T3 --> L13[L13 Assisted entry]
    T4 --> L14[L14 Sync Center]
    T4 --> L15[L15 Announcements]
    T4 --> L17[L17 Group rules & approvers]
    T4 --> S07[S07 Settings: language, cloud AI consent, model tier]
    T4 --> AUD[L18 Activity / audit]
```

Routes:
```
/l/home                         L01
/l/intake                       L02 (fullscreen) → /l/intake/confirm  L03
/l/orders                       L12 · /l/orders/:id  L06
/l/orders/:id/costing           L04 · /l/orders/:id/allocation  L05
/l/orders/:id/delay             L07 · /l/orders/:id/ledger  L08 · /l/orders/:id/payout  L09
/l/group                        L10 · /l/group/:memberId  L11 · /l/group/assist  L13
/l/more                         L16 · /l/sync  L14 · /l/announce  L15 · /l/rules  L17 · /l/activity  L18
```

## 4. Second approver
Member shell + an **"Approvals"** card on M03 and a badge on Earnings tab; tapping opens L09 in *approver mode* (approve/reject only, no edit).

## 5. Assisted / café operator
Leader shell subset: Home (L01 read-only), Group → L13 Assisted entry (pick member → consent → record), Sync Center. No approvals, no payout.

## 6. Web dashboard (sidebar, as mockup)

```
Dashboard          /                      W02
Orders & Production /orders  /orders/:id  W03 W04
Members & Group    /members /members/:id  W05
Finance & Ledger   /finance  /finance/:ledgerId  W06
Approvals          /approvals             W07
Inventory          /inventory             (roadmap placeholder)
Loans & Support    /loans                 (roadmap placeholder)
Meetings & Decisions /meetings            (roadmap placeholder)
Learning           /learning              (roadmap placeholder)
Reports            /reports               W08
Activity (Audit)   /audit                 W10
Settings           /settings              W11
— right rail —     AI Coordinator panel   W09 (collapsible on every page)
— top bar —        English | தமிழ் toggle, profile menu, sync time
Login              /login                 W01
```
Roadmap pages show a labelled "Coming soon — shown for vision" state so judges don't mistake them for working features.

## 7. Deep links & notifications

| Notification | Deep link | Audience |
|---|---|---|
| New task assigned | `kuralvi://m/work/:orderId` | Member |
| Reminder to report (7 pm, if none today) | `kuralvi://m/speak?intent=report` | Member |
| Delay alert | `kuralvi://l/orders/:id/delay` | Leader |
| Proposal waiting | `kuralvi://l/orders/:id/allocation` | Leader |
| Ledger published | `kuralvi://m/earnings` | Member |
| Approval needed | `kuralvi://l/orders/:id/payout` | Leader, approver |
| Paid (simulated) | `kuralvi://m/earnings` | Member |

Notifications are local (scheduled by WorkManager after pull), so they also work for content that arrived via café Wi-Fi.

## 8. Voice navigation (global intents)
"வீடு / home" → Home · "என் சம்பளம் / my earnings" → M06 · "புது ஆர்டர்" → L02 · "படிச்சு காட்டு" → read current screen · "பின்னால் / back" → back. Unknown → "I can help with orders, work and earnings."
