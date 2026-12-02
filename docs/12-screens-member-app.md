# 12 — Screens: Shared + Member App

Frame: 360 × 800 dp (entry-level Android). Tokens from `15`. Every screen: 🔊 read-aloud in app bar, sync badge, Tamil default with English toggle. Wireframes use ASCII; text shown in English with Tamil in quotes where it is the spoken/primary string.

**Template for each screen:** Purpose · Layout · Content · Actions · Voice · States · Maps to FR.

---

## Shared screens (S)

### S01 — Language
- **Purpose:** choose language before anything else.
- **Layout:**
```
┌──────────────────────────────┐
│        [Kuralvi logo]        │
│   🔊 "மொழியைத் தேர்வு செய்யவும்" │
│ ┌──────────────────────────┐ │
│ │        தமிழ்              │ │  ← 72 dp tall cards
│ └──────────────────────────┘ │
│ ┌──────────────────────────┐ │
│ │        English           │ │
│ └──────────────────────────┘ │
│   (more languages: coming)   │
└──────────────────────────────┘
```
- **Voice:** prompt plays automatically; user can say "தமிழ்".
- **States:** n/a. **FR:** NFR language.

### S02 — Join or create group
Two big cards: "Join my group (scan QR / code)" and "Start a new group (leader)". Code entry = 6 large digit boxes. Offline join: QR contains group bootstrap bundle so a member can join from the leader's phone with no internet.

### S03 — Add profile on this phone
Fields (each with mic): Name (spoken → shown → confirm), Role (Member / Leader / Approver / Helper), 4-digit PIN ×2 (big keypad). Optional "Record your name" so the app says it correctly. **FR-12.**

### S04 — Voice consent
```
┌──────────────────────────────┐
│ ← Consent              🔊    │
│  [illustration: woman+phone] │
│  "Kuralvi will keep a record │
│   of your work and earnings  │
│   for your group. Only you   │
│   and approved leaders can   │
│   see your earnings. We do   │
│   not keep your voice."      │
│  ☐ Use online AI when        │
│    internet is available     │  ← separate, optional
│ ┌──────────┐  ┌───────────┐  │
│ │ ✗ வேண்டாம் │  │ ✓ ஆம்      │  │
│ └──────────┘  └───────────┘  │
│   or say "ஆம்" after the tone │
└──────────────────────────────┘
```
- Text plays fully before buttons enable. Stores `consents` rows (core_records, cloud_ai). Assisted mode records witness. **FR-14.**

### S05 — Model download
Shows detected tier ("Your phone: 4 GB — Standard voice pack, 180 MB"), Wi-Fi-only toggle (on), progress bar, "Use without voice for now" link. Café side-load option.

### S06 — Mic test
"Say வணக்கம்" → shows transcript + ✓. If fail twice: tips (move closer, quiet place) and keypad fallback note.

### S07 — Settings & Sync status
Language · Read-aloud speed (slow/normal) · Text size · Online AI consent toggle · Model tier + re-download · **Sync**: last synced time, items waiting (n), "Sync now" button · Profile PIN change · About/mocks disclosure ("UPI payouts are simulated in this version").

### S08 — Help
Three 20-second audio+animation clips: "How to report work", "How to see earnings", "How to raise a problem". Contact leader button (tel: link).

---

## Member screens (M)

### M01 — Who is using the phone? (profile picker)
```
┌──────────────────────────────┐
│ 🔊 "யார் பயன்படுத்துகிறீர்கள்?"  │
│ ┌──────┐ ┌──────┐ ┌──────┐   │
│ │ (M)  │ │ (R)  │ │ (+)  │   │  ← 96 dp avatar tiles, name below
│ │Meena │ │Revathi││ Add  │   │
│ └──────┘ └──────┘ └──────┘   │
│                              │
│   [ PIN: ● ● ○ ○ ]           │
│   1 2 3 / 4 5 6 / 7 8 9 / 0 ⌫│  ← 64 dp keys
└──────────────────────────────┘
```
- 3 wrong PINs → 30 s wait, spoken. Leader can reset a member PIN.
- **FR-12.**

### M03 — Member Home: "My Work Today" (mockup: *Vanakkam, Meena*)
```
┌──────────────────────────────┐
│ (M) வணக்கம், மீனா 👋   🔔 🔊 ●│  ← sync dot
│ Member · Mullai SHG          │
├──────────────────────────────┤
│ இன்றைய வேலை / My Work Today   │
│ ┌──────────────────────────┐ │
│ │ 🧵 Cloth Bag Order        │ │
│ │ Assigned 200 · Done 120   │ │
│ │ ███████████░░░░  60%      │ │
│ │ Due 20 Dec · 8 days left  │ │
│ │ Today's target: 10 bags   │ │
│ └──────────────────────────┘ │
│ ┌────────────┐ ┌───────────┐ │
│ │ 🎙️ Report  │ │ ₹ My      │ │
│ │  Progress  │ │ Earnings  │ │
│ │            │ │ ₹8,400    │ │
│ ├────────────┤ ├───────────┤ │
│ │ 📄 My      │ │ 💬 Messages│ │
│ │ Records    │ │ 2 new     │ │
│ └────────────┘ └───────────┘ │
│ [Approval needed card — only │
│  if ledger published]        │
├──────────────────────────────┤
│ 🏠Home  🧵Work  (🎙️)  ₹  ☰More │
└──────────────────────────────┘
```
- **Content:** greeting with name; active order card(s) (max 2, then "see all"); today's target = remaining ÷ days left; 4 tiles as mockup; contextual cards: "Agree to payout", "Task changed (reassignment)".
- **Actions:** tap card → M04; mic FAB → M05 (report intent).
- **Voice:** on open (first time each day) speaks: "மீனா, இன்று 10 பைகள் செய்ய வேண்டும். 120 முடிந்தது."
- **States:** no order → illustration + "No work yet. Your leader will send it here."; offline → sync dot grey + "Saved on phone".
- **FR-03, FR-04, FR-08.**

### M04 — Report Progress (mockup: *Report Progress* with Voice | Type)
```
┌──────────────────────────────┐
│ ← Report Progress        🔊  │
│ [ Voice ● ] [ Type ]         │  ← segmented
│                              │
│          ( 🎙️ )              │  ← 120 dp mic, pulsing when listening
│  "பணியைப் பற்றி சொல்லுங்கள்"   │
│  (Example: "இன்று 30 பைகள்    │
│   முடித்தேன்")                │
├──────────────────────────────┤
│ You said:                    │
│ "இன்று 30 பைகள் முடித்தேன்"  ✎ │
│ ┌──────────────────────────┐ │
│ │  30 bags · Today 9 Dec    │ │  ← parsed confirmation, big numerals
│ └──────────────────────────┘ │
│ [ ✗ Change ]  [ ✓ Save Progress ]│
└──────────────────────────────┘
```
- **Type tab:** order picker (if >1) + giant stepper (−/+ 1, +5, +10) + numeric keypad; date chips Today / Yesterday.
- **After save:** toast with state icon (📱/☁️✓) + spoken "சேமிக்கப்பட்டது. 150 / 200."
- **Validation:** units > remaining → "You have only 50 left. Did you mean 30?" (no block, confirm).
- **History list** below (by date) with state icons; long-press an entry → "Correct this" (creates adjustment op).
- **FR-04, FR-11.**

### M05 — Voice capture (shared modal component)
Fullscreen dim overlay; waveform/level meter; live partial transcript if engine supports; big Stop; auto-stop on 1.2 s silence; "Having trouble? Type instead". Used by M04, M08, L02, L13.

### M06 — My Earnings (mockup: *My Earnings*)
```
┌──────────────────────────────┐
│ ← My Earnings            🔊  │
│ ┌──────────────────────────┐ │
│ │ Total Earned       💰    │ │  ← purple gradient card
│ │ ₹8,400                   │ │
│ │ for Cloth Bag order      │ │
│ │ Status: Waiting approval │ │  ← chip: Estimated / Published / Approved / Paid (Simulated UPI)
│ └──────────────────────────┘ │
│ Order Summary                │
│  Rate per accepted unit  ₹70 │
│  Units accepted          120 │
│  Earned so far        ₹8,400 │
│  Expected (on 200)   ₹14,000 │
│  [ ❓ Why this amount? ]      │
│ Payment History              │
│ ┌ Paid ₹6,550 · 15 Jan  ›  ┐ │
│ └──────────────────────────┘ │
│ [ 👍 I agree ]  [ ⚠ Problem ] │  ← only when ledger published
└──────────────────────────────┘
```
- **Status meanings:** *Estimated* (order in progress, live = accepted × rate); *Published* (ledger final, window open); *Approved*; *Paid — Simulated UPI*.
- **Voice:** auto-speaks deterministic explanation (03 §6.4) when Published.
- **Privacy:** shows only her own lines. **FR-07, FR-08.**

### M07 — Why this amount? (line detail)
Line-by-line receipt, each row with 🔊: units × rate = gross; − advance (with date + who approved); + bonus (rule); = net. "Hear in simple words" (LLM paraphrase **only if online + consent**, labelled "AI explanation"; numbers still from ledger). Link: "This is wrong" → M08.

### M08 — Raise a problem (dispute)
Reason tiles (icon + label): "Count is wrong", "Rate is wrong", "Deduction is wrong", "Other". Then mic: "I made 125, not 120." Parsed claimed units shown → confirm with PIN. Status timeline: Raised → Leader checking → Accepted / Rejected (+ note read aloud). Dispute withdraws her agreement. **FR-09.**

### M09 — Agree to payout
Shows her net amount big + "Hear again". Two buttons: "👍 சரி, ஒப்புக்கொள்கிறேன் (I agree)" → PIN → ack; "⚠ Problem" → M08. Shows group progress: "9 of 15 members agreed". **FR-10.**

### M10 — Messages
Announcements list; each item has ▶ play (TTS or recorded audio) + text; unheard dot; delivered/heard receipts sent back. **FR-17.**

### M11 — My Records (roadmap, read-only)
Savings and loan balance placeholders with "Coming soon — will connect to your SHG records (LokOS)" label. Present to match mockup; clearly marked.

### M12 — More
Profile (name, role, PIN change) · Switch profile · Settings (S07) · Help (S08) · About & disclosures.

---

## Accessibility checklist (every member screen)
- [ ] Every number has an adjacent 🔊 or is spoken on open.
- [ ] Primary action reachable with the thumb (bottom 40% of screen).
- [ ] Icons always paired with a word.
- [ ] Works at 200% text size without clipping (cards grow, no fixed heights).
- [ ] Colour never the only signal (status chips have icons + words).
- [ ] TalkBack labels in Tamil.
