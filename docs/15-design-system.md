# 15 — Design System

Visual direction (taken from the existing Kuralvi mockup): **warm lavender & violet, rounded cards, friendly illustrations of women at work**, high contrast for numbers. Style: *clean, warm, accessible* — not glassmorphism (blur hurts low-end GPUs and readability).

## 1. Colour tokens

```css
:root {
  /* Primary — Kuralvi violet */
  --primary-50:  #F5F2FF;
  --primary-100: #EBE5FF;
  --primary-200: #D6CCFE;
  --primary-300: #B8A6FB;
  --primary-400: #9479F5;
  --primary-500: #6D4AE6;   /* base: buttons, mic */
  --primary-600: #5A37D1;
  --primary-700: #4A2BAE;   /* text on light, sidebar */
  --primary-800: #3B2389;
  --primary-900: #2A1A60;   /* web sidebar bg */

  /* Accent — marigold (festive, Tamil Nadu flowers) for highlights */
  --accent-500: #E9A23B;
  --accent-100: #FDF1DC;

  /* Surfaces */
  --bg: #FAF8FF;  --surface: #FFFFFF;  --surface-raised: #FFFFFF;  --overlay: rgba(28,20,56,0.55);
  /* Text */
  --text-primary: #1C1638;  --text-secondary: #5B5675;  --text-disabled: #A6A2B8;
  /* Borders */
  --border: #E6E1F5;  --focus: #6D4AE6;

  /* Status (each paired with an icon + word, never colour alone) */
  --success-500: #1E8E5A;  --success-100: #E3F5EC;   /* on track, paid, synced */
  --warning-500: #B76E00;  --warning-100: #FFF3DC;   /* thin margin, queued */
  --danger-500:  #C62E4A;  --danger-100:  #FDE7EC;   /* loss, behind, dispute */
  --info-500:    #2D6CDF;  --info-100:    #E5EEFD;

  /* Money emphasis */
  --money-due: #C62E4A;  /* pending payouts (mockup uses red figure) */
  --money-paid: #1E8E5A;

  --gradient-earn: linear-gradient(135deg, #6D4AE6 0%, #8E6BF2 100%);
}
```
Contrast: `--text-primary` on `--bg` ≈ 15:1; white on `--primary-500` ≈ 5.6:1; `--warning-500` on white ≥ 4.5:1. Verify with a checker before finalising.
Dark mode: not in MVP (outdoor sunlight readability is the priority; add later).

## 2. Typography (Tamil-first)

| Role | Font | Why |
|---|---|---|
| Tamil UI + body | **Noto Sans Tamil** (or *Mukta Malar*) | Clear Tamil glyphs at small sizes; open licence |
| Latin UI | **Noto Sans** paired weights | Matches Tamil metrics |
| Display (logo, big numbers) | **Baloo Thambi 2** | Rounded, friendly, Tamil + Latin, readable digits |
| Numerals in money | Baloo Thambi 2, tabular figures | Big, unambiguous |

Scale (mobile, sp): caption 13 · body 16 (minimum) · body-lg 18 · title 20 · headline 24 · money-lg 32 · money-xl 40. Tamil line-height **1.5–1.6** (taller glyph stacks). Never truncate Tamil mid-word; allow 2-line labels on tiles.

## 3. Spacing, radius, elevation
Spacing 4/8/12/16/20/24/32/40. Radius: chip 8 · card 16 · sheet 24 · mic/fab full. Elevation: card `0 2 8 rgba(42,26,96,.08)`; sheet `0 -4 24 rgba(42,26,96,.16)`.

## 4. Touch & layout rules
- Min touch target **56 dp** (members), 48 dp (leader/web).
- Mic button **120 dp** on capture screens, 64 dp FAB elsewhere.
- One primary action per screen, bottom-anchored.
- Max 2 lines of reading per card for members; details behind "Why?".
- Icons: rounded line icons (Phosphor/Material Symbols Rounded) + label always.

## 5. Core components

| Component | Spec |
|---|---|
| **MicButton** | States: idle (violet), listening (pulse ring + level), processing (spinner), error (danger + shake). Haptic on start/stop. Accessible label "பேச அழுத்தவும்". |
| **ConfirmCard** | Large field rows (label small, value 24 sp), per-field source badge (🎙️/✎/🤖), low-confidence amber underline, ✓/✎/✗ footer. Auto TTS on show. |
| **ProgressCard** | Title, assigned/done, labelled bar with % text, due chip, today's target. |
| **MoneyCard** | Gradient, amount 40 sp, status chip, 🔊. |
| **ProposalCard** | Icon by kind, plain-language reason (max 2 lines), impact line ("New finish 19 Dec ✓"), Approve/Edit/Not now. Badge "Suggested by Kuralvi". |
| **SyncStateIcon** | 📱 / ⏳ / ☁️✓ / ✓✓ with text label in lists. |
| **QuorumChecklist** | Rows with ✅/⬜ + who + time; disabled primary button shows *why*. |
| **ReadAloudButton** | App-bar 🔊; reads screen summary (not every label). |
| **StatusChip** | icon + word + colour: On track / Behind / Paid (Simulated) / Waiting. |
| **PinPad** | 64 dp keys, haptic, no digit echo; spoken count "2 of 4". |
| **RoadmapBanner** | Dashed border, "Roadmap — not in prototype". |

## 6. Voice UX guidelines
- Speak **outcome first, then detail**: "சேமிக்கப்பட்டது. 150 / 200."
- Numbers via our verbaliser; money always with "ரூபாய்".
- Prompts ≤ 8 seconds. Offer one example utterance.
- Earcons: start (rising two-tone), stop (falling), saved (soft chime), error (low buzz).
- Never speak another member's earnings aloud on a shared screen unless leader view + explicit tap.

## 7. Motion
Purposeful and cheap (low-end GPUs): 150–250 ms ease-out; mic pulse (scale 1→1.08 loop); progress bar fill on update; sync icon morph 📱→⏳→☁️✓ (used in the offline demo). Respect "reduce motion" setting. No parallax, no blur.

## 8. Illustration & imagery
Flat illustrations of women in local dress doing tailoring/craft (as mockup), diverse skin tones and ages; no stock photos of real people. Empty states use the same illustration set.

## 9. Web specifics
Flutter Web uses the **same `kuralvi_ui` ThemeData/ThemeExtension** as mobile (tokens above as Dart constants); charts with `fl_chart`; tables with `data_table_2`; sidebar `--primary-900` with `--primary-100` text; tables zebra `--primary-50`; charts use violet for completed, marigold for forecast, danger for deadline line.
