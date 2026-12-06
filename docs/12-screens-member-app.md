# 12 — Screens: Shared + Member App (Android)

Reference: CollectiveOS mockup screens **7–11** (green). Frame 360 × 800 dp. Member shell bottom nav: **Home · My Work · (🎙️) · Earnings · More**. Every screen: 🔊 read-aloud, sync dot, Tamil default, numbers spoken.

---

## Shared screens (S)

### S01 — Language
Two 72 dp cards **தமிழ் / English**, spoken prompt, "more languages coming".

### S02 — Join or create group
"Join my group" (scan leader's QR / 6-digit code — works offline, QR carries bootstrap bundle) · "Start a new group (leader)".

### S03 — Add profile on this phone
Name (spoken → shown → confirm), role, **UPI ID** (members; optional, confirmed by reading back), 4-digit PIN ×2, optional recorded name.

### S04 — Voice consent
Consent text played fully; separate optional toggle "Use online AI when internet is available"; ✗ வேண்டாம் / ✓ ஆம் (or say "ஆம்"). Stores `consents`.

### S05 — Voice pack download
Detected tier, size, Wi-Fi-only, progress; "Use without voice for now"; café side-load.

### S06 — Mic test
"Say வணக்கம்" → transcript ✓; tips + keypad fallback.

### S07 — Settings & sync
Language · read-aloud speed · text size · online AI consent · voice pack · sync (last synced, items waiting, Sync now) · PIN · disclosures.

### S08 — Help
3 short audio+animation clips (report work, see earnings, raise a problem); call leader.

---

## Member screens (M)

### M01 — Who is using the phone?
Avatar tiles (96 dp) + Add; PIN pad (64 dp keys); 3 wrong → 30 s wait.

### M03 — Member Home (Simplified) · mockup screen 7
```
┌──────────────────────────────┐
│   [logo] Kuralvi          🔔 │
├──────────────────────────────┤
│ வணக்கம், Lakshmi! 👋          │
│ Thendral Women SHG           │
│ ┌────────────┐┌────────────┐ │
│ │ 🛍 My Work  ││ 🎙️ Report   │ │  140 dp tiles, pastel
│ │ (40 bags)  ││ Progress   │ │
│ ├────────────┤├────────────┤ │
│ │ ₹ My       ││ 💬 Messages │●│
│ │ Earnings   ││ (2 new)    │ │
│ │ ₹2,800     ││            │ │
│ └────────────┘└────────────┘ │
│ [contextual card: "Agree to  │
│  your payment ₹2,800" /      │
│  "Your task changed: +5"]    │
│ [illustration footer]        │
├──────────────────────────────┤
│ 🏠Home  🛍My Work (🎙️) ₹  ☰More │
└──────────────────────────────┘
```
- Voice on open (once/day): "லக்ஷ்மி, இன்று 4 பைகள் செய்ய வேண்டும். 20 முடிந்தது."
- **FR-03, FR-04, FR-08.**

### M04 — Report Progress · mockup screen 8
Title "Report Progress"; large mic in soft circle; **"Tap and speak"**; transcript card `"நான் இன்று 20 பை முடிச்சுட்டேன்"`; then confirmation card **"20 bags · Today"** with big numerals + 🔊 + [✗ Change] [✓ Save]. Type mode: stepper (−/+1, +5, +10) + keypad, date chips Today/Yesterday. After save: state icon 📱/☁️✓ + spoken "சேமிக்கப்பட்டது. 40-இல் 20." **FR-04.**

### M05 — Voice capture (shared modal)
Same component as leader L02 (listening, waveform, live transcript, stop, "Type instead").

### M06 — My Work · mockup screen 9
```
┌──────────────────────────────┐
│ ← My Work                    │
│ ┌ 🛍 ORD-0108 – Jute Bags ──┐ │
│ │ Your Assignment          │ │
│ │ 40 bags                  │ │  40 sp
│ │ ██████████░░░░░░░░  50%  │ │
│ │ 20 / 40 completed        │ │
│ │ 📅 Deadline              │ │
│ │ 20 Dec (10 days left)    │ │
│ │ Today's target: 2 bags   │ │
│ └──────────────────────────┘ │
│ [ 🎙️ Update Progress ]        │  → M04
│ My history ▾ (date, units, ☁️✓)│
└──────────────────────────────┘
```
Multiple orders → swipeable cards. Long-press a history row → "Correct this" (adjustment entry). **FR-03, FR-04.**

### M07 — My Earnings · mockup screen 10
```
┌──────────────────────────────┐
│ ← My Earnings            🔊  │
│ ┌ This Order (ORD-0108) ────┐ │
│ │ Earned so far    ₹1,400  │ │  20 × ₹70
│ │ Total (on completion) ₹2,800│
│ │ Status: In progress      │ │  chip: In progress / Waiting approval / Approved / Paid
│ └──────────────────────────┘ │
│ ┌ Total Earnings ──────────┐ │
│ │ ₹18,750                  │ │  all time in Kuralvi
│ └──────────────────────────┘ │
│ ┌ 📊 This Month ₹4,200 ↑12% ┐│
│ └──────────────────────────┘ │
│ [ ❓ Why this amount? ]       │ → M08
│ Payment history (Paid ₹… date, UPI ref) │
│ [👍 I agree] [⚠ Problem]  ← only when ledger published │
└──────────────────────────────┘
```
Shows only her own data. Auto-speaks the deterministic explanation when published. **FR-07, FR-08.**

### M08 — Why this amount?
Rows with 🔊: units × rate = gross; − advance (date, approved by); + bonus; = net; paid so far; balance. "Hear in simple words" (Groq paraphrase only online + consent, labelled AI; numbers unchanged). Link → M09.

### M09 — Raise a problem (dispute)
Reason tiles (count wrong / rate wrong / deduction wrong / other) → speak ("I made 25, not 20") → confirm with PIN → status timeline Raised → Checking → Accepted/Rejected (note read aloud). Withdraws her agreement.

### M10 — Agree to payment
Net amount big + "Hear again" · 👍 "சரி, ஒப்புக்கொள்கிறேன்" (PIN) · ⚠ Problem · "9 of 15 members agreed".

### M11 — Messages / Group chat
Group thread + announcements; ▶ play each (TTS or voice note); reply by voice note or quick replies ("சரி", "முடிந்தது", "உதவி தேவை"); unheard dot; delivered/heard receipts. Offline-queued.

### M12 — Payment received
Push → screen: "₹2,800 paid by Meena · UPI ref …" spoken; "Not received?" → M09 (reason: not received).

### M13 — Offline notice · mockup screen 11
Same "You're Offline" screen as leader, member wording: "You can still: see your work, report progress, see your earnings."

### M14 — More
Profile (UPI ID view/change request → leader approval + 24 h cool-off), My Records (savings/loan — roadmap, labelled), switch profile, settings, help.

---

## Accessibility checklist (every member screen)
- [ ] Every number spoken on open or has 🔊
- [ ] Primary action in bottom 40% of screen, ≥ 56 dp
- [ ] Icon + word always; colour never alone
- [ ] Works at 200% text size
- [ ] TalkBack labels in Tamil
- [ ] Never reads another member's money aloud
