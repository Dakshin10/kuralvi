# 10 — User Flows

Screen IDs: **M** = member app (`12`), **L** = leader app (`13`), **W** = web (`14`), **S** = shared.

## F0. First run & onboarding (shared phone)

```mermaid
flowchart TD
    A([Install / open]) --> B["S01 Language: தமிழ் / English<br/>(spoken prompt)"]
    B --> C{"Phone already has a group?"}
    C -- no --> D["S02 Join or create group"]
    D -- create --> E["L00 Leader setup: group name, village<br/>phone + OTP (simulated)"]
    D -- join --> F["Scan leader's QR / enter 6-digit group code"]
    E --> G["S03 Add profile on this phone<br/>name (spoken), role, 4-digit PIN"]
    F --> G
    G --> H["S04 Voice consent (heard, then 'ஆம்')"]
    H --> I["S05 Model download (Wi-Fi)<br/>tier detected"]
    I --> J["S06 Mic test: say 'வணக்கம்'"]
    J --> K{Role}
    K -- leader --> L1[L01 Leader Home]
    K -- member --> M1[M03 Member Home]
    C -- yes --> P["M01 Who is using the phone?<br/>profile tiles + PIN"]
    P --> K
```

## F1. Voice order intake → feasibility → confirm (leader)

```mermaid
flowchart TD
    A[L01 Home] -->|"🎙️ New order"| B[L02 Voice Order Intake]
    B --> C["Speak: '500 பை, 20 நாள், பைக்கு 100 ரூபாய்'"]
    C --> D{All slots OK?}
    D -- missing --> E["Agent asks: 'எத்தனை நாளில்?'"] --> C
    D -- yes --> F["L03 Understood Order card<br/>(read aloud)"]
    F -- edit --> G[Edit field by voice/tap] --> F
    F -- ✓ --> H[L04 Feasibility & Costing]
    H --> I{Margin}
    I -- LOSS --> J["🔴 Loss warning + suggested price<br/>'Ask buyer ₹X or reduce cost'"]
    J --> K{Leader}
    K -- renegotiate --> F
    K -- accept anyway --> L["Confirm with reason (logged)"]
    I -- OK/THIN --> L2[Confirm order]
    L --> M[L05 Allocation]
    L2 --> M
```

## F2. Allocation approval (leader) → task delivery (members)

```mermaid
sequenceDiagram
    participant L as Leader (L05)
    participant A as Agent
    participant DB as Phone DB
    participant S as Sync
    participant M as Member phone (M03)
    L->>A: open allocation
    A->>A: propose_allocation (deterministic)
    A-->>L: rows with reasons + "Matches capacity ✓"
    L->>L: adjust a row (optional) → Σ must equal quantity
    L->>A: Approve (PIN)
    A->>DB: allocation v1 + ops + audit
    DB->>S: push
    S-->>M: pull → new task
    M->>M: notification + spoken "உங்கள் வேலை: 40 பைகள், 20 டிசம்பருக்குள்"
    M-->>S: delivered ack → leader sees ✓✓
```

## F3. Daily progress report (member)

```mermaid
flowchart TD
    A[M03 My Work Today] -->|big mic| B[M05 Voice capture]
    B --> C["'இன்று 30 பைகள் முடித்தேன்'"]
    C --> D["M04 'You said: 30 bags today' card<br/>read aloud"]
    D -- "ஆம் / ✓" --> E["Saved on phone 📱 → ⏳ → ☁️✓"]
    D -- edit --> F["Number pad 0-9 large / say again"] --> D
    E --> G["Progress bar updates; spoken '120 of 200 done'"]
    G --> H{Agent monitor}
    H -- on track --> I["'Good pace' (optional)"]
    H -- behind --> J["Leader gets delay alert (F4)"]
```

Assisted variant: operator selects member → member hears consent line → says "ஆம்" → operator records units → card shows "Recorded by Selvi for Meena".

## F4. Delay detection → reassignment (leader)

```mermaid
flowchart TD
    A[Monitor: Kavitha forecast Dec 24 > deadline Dec 20] --> B["L01 alert card 🔴 '1 member behind'"]
    B --> C[L07 Delay & Reassignment]
    C --> D["Proposal: move 15 units Kavitha → Meena K. +8, Revathi V. +7<br/>reasons shown"]
    D --> E{Leader}
    E -- approve (PIN) --> F[allocation v2; members notified]
    E -- edit --> D
    E -- "ask buyer extension" --> G[Draft message → approve → SANDBOX send]
    E -- dismiss --> H[Alert snoozed 1 day, logged]
```

## F5. Ledger → explanation → dispute (member)

```mermaid
flowchart TD
    A[Order completed] --> B[compute_ledger on device]
    B --> C[Sync → server recompute → verified ✓]
    C --> D[L08 Leader reviews → Publish]
    D --> E["Dispute window opens (48 h)"]
    E --> F["M06 My Earnings: ₹8,400<br/>auto-spoken explanation"]
    F --> G{Member}
    G -- "Why?" --> H[M07 line-by-line + audio]
    G -- agree --> I["M09 'நான் ஒப்புக்கொள்கிறேன்' ack (PIN)"]
    G -- disagree --> J["M08 Dispute: 'I made 125 not 120'"]
    J --> K["L08 leader resolves: accept → recompute → re-verify"]
    K --> F
```

## F6. Group approval → payout

```mermaid
flowchart TD
    A[L09 Payout approval] --> B{Checklist}
    B --> B1["✓ Ledger verified (phone = server)"]
    B --> B2["✓ No open disputes"]
    B --> B3["✓ Window closed"]
    B --> B4["✓ Leader approved"]
    B --> B5["☐ Second approver (Selvi)"]
    B --> B6["☐ Member agreement 9/15 ≥ 8 needed"]
    B5 & B6 --> C{All ✓ ?}
    C -- no --> D["Button disabled + spoken reason"]
    C -- yes --> E["Pay buttons enabled"]
    E --> F["Pay Now / Pay All Pending (L09 app or W05 web)"]
    F --> F2["App: UPI intent → leader's GPay/PhonePe/Paytm<br/>Web: UPI QR → scan with phone"]
    F2 --> F3["Leader confirms paid (+ UTR) → payment recorded"]
    F3 --> G["Member: M12 '₹2,800 paid by Meena' read aloud<br/>(Not received? → dispute)"]
```

## F7. Offline proof (demo)
1. Airplane mode on → record progress for 3 members → all show 📱.
2. Leader's phone shows "3 changes waiting".
3. Airplane mode off → states animate 📱 → ⏳ → ☁️✓ → dashboard (W02) updates live.

## F8b. Website day (leader / bookkeeper at café)
1. W02 Home: KPIs, orders due soon, pending payments, recent activity.
2. W03 Clients & Orders → **Create new order** for a client → profitability shown → allocation suggested → approve (step-up OTP) or send to phone.
3. W04 Progress Tracker: forecast vs deadline; accept reassignment.
4. W05 Payments: approval strip ✓ → **Pay via UPI** → QR → scan with phone → "I've paid" → receipt; export ledger PDF.
5. W07 Analytics → **Generate report** (PDF) for the federation/NGO.

## F8. Web coordinator (leader at café)
W02 → AI Coordinator panel → "Suggest a plan to meet the deadline" → returns reassignment proposal → "Sent to Meena's phone for approval" → leader approves on phone (F4).
