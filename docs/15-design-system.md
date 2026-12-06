# 15 — Design System (v1.2 — green, from the CollectiveOS mockups)

Direction: **deep forest green + warm cream, coral for the voice/primary-create action, pastel KPI tiles, friendly illustrations of Tamil women at work** — matching the latest app and website mockups. The earlier purple Kuralvi mockup is retired as a colour reference (layout ideas kept). Everything is tokenised in `packages/kuralvi_ui`, so a re-theme is a one-file change.

## 1. Colour tokens (Dart: `KuralviColors`, also exported as CSS vars for the landing page)

```css
:root {
  /* Primary — Kuralvi green */
  --primary-50:  #EEF7F2;
  --primary-100: #D6EDE1;
  --primary-200: #ADDAC3;
  --primary-300: #7CC2A1;
  --primary-400: #4DA57E;
  --primary-500: #2E8A63;   /* buttons, active tab, progress bars */
  --primary-600: #23714F;   /* app bar, pressed */
  --primary-700: #1B5B41;   /* website sidebar */
  --primary-800: #154734;
  --primary-900: #0F3426;

  /* Coral — voice & "create" actions (red mic, Create new order) */
  --coral-500: #EE5F57;  --coral-100: #FDE6E4;

  /* Warm neutrals */
  --bg: #FBF8F3;          /* cream page */
  --surface: #FFFFFF;
  --border: #ECE6DC;
  --text-primary: #1D2420;  --text-secondary: #5E6862;  --text-disabled: #A7AEA9;
  --focus: #2E8A63;

  /* Pastel KPI tiles (always with icon + label) */
  --tile-mint:  #E3F4EC;  --tile-aqua: #E2F2F4;  --tile-peach: #FDEDE3;  --tile-cream: #FFF6DE;
  --tile-blush: #FCE7EA;  --tile-lilac: #EEE9FA;

  /* Status (icon + word + colour, never colour alone) */
  --success-500: #1E8E5A;  --success-100: #E3F5EC;   /* Paid, On track, Synced, Completed */
  --warning-500: #B76E00;  --warning-100: #FFF1D6;   /* Pending, Due soon, Queued, THIN margin */
  --danger-500:  #C8323F;  --danger-100:  #FDE6E8;   /* Overdue, Behind, LOSS, Dispute */
  --info-500:    #2D6CDF;  --info-100:    #E5EEFD;   /* Partial, New */

  --money-pending: #C8323F;  /* pending payouts figure (red in mockup) */
  --gradient-voice: linear-gradient(160deg, #2E8A63 0%, #1B5B41 100%);   /* listening screen */
}
```
Avatar initials use a fixed 8-colour pastel ring keyed by member id (MK coral, LS amber, RV green, KA blue, SP violet…).
Contrast: text-primary on bg ≈ 15:1; white on primary-600 ≈ 6:1; warning-500 on white ≥ 4.5:1 — verify all pairs with a checker before freezing. Dark mode: not in MVP.

## 2. Typography (Tamil-first)
| Role | Font | Notes |
|---|---|---|
| Tamil UI + body | **Noto Sans Tamil** | bundled (offline) |
| Latin UI | **Noto Sans** | metrics match Tamil |
| Display, big numbers (₹28,450, 40 bags) | **Baloo Thambi 2** (bold, tabular) | rounded, matches mockup headings |

Mobile scale (sp): caption 13 · body 16 (min) · body-lg 18 · title 20 · headline 24 · number-lg 32 · number-xl 40. Web scale (px): 13/14/16/20/24/32/40. Tamil line-height 1.5–1.6; allow 2-line labels.

## 3. Spacing, radius, elevation
Spacing 4/8/12/16/20/24/32/40/48. Radius: chip 999 · input 12 · card 16 · KPI tile 16 · sheet 24 · phone hero card 24. Elevation: card `0 1 3 rgba(15,52,38,.06), 0 4 12 rgba(15,52,38,.06)`; side panel `-8 0 24 rgba(15,52,38,.10)`.

## 4. Layout
**App:** green app bar; cream body; 2×2 KPI tile grid; hero voice card with **coral mic**; 5-item bottom nav; primary actions are full-width green pills at the bottom (`Notify Members`, `Update Progress`, `Pay All Pending`).
**Website:** 260 px dark-green sidebar with illustration footer; 72 px top bar; 12-col content grid, 24 px gutters; KPI row of 4 tiles; cards with title + "View All →"; right side panels 420–480 px for details/pay.
Touch targets: members ≥ 56 dp, leader ≥ 48 dp; web ≥ 36 px rows, 40 px buttons.

## 5. Components (`kuralvi_ui`)
| Component | Spec |
|---|---|
| **VoiceHeroCard** | cream card, 96 dp coral mic with soft halo, title "Speak to your SHG Assistant", subtitle examples |
| **ListeningScreen** | full-screen `--gradient-voice`, pulsing mic rings, waveform bars, live transcript bubble, ✕ |
| **AssistantConfirmCard** | chat bubble (user transcript) + "I understood your order" rows with icons + per-field ✎ + question card with 🔊 + primary "✓ Yes, create and assign" + secondary "Edit details" |
| **KpiTile** | pastel bg, icon chip, label, value (number-lg), optional sub-line or delta (↑ +18%) and chevron |
| **MemberRow** | initials avatar, name (Tamil + English on web), value(s), optional progress bar + %, status chip/action |
| **ProgressBar** | 8 dp, rounded, primary fill, label "205 / 500 units · 41%" |
| **DelayAlertCard** | warning-100 bg, ⚠ icon, title, plain reason, outline button "View Suggestion" |
| **ProposalSheet** | "Suggested by Kuralvi" badge, reason lines, impact line, Approve / Edit / Not now |
| **ApprovalStrip** | row of ✅/⬜ items (ledger checked, leader, 2nd approver, members x/y); disables pay buttons with reason |
| **PayButton** | states: Pay Now (amber) · Pay via UPI (green) · Pay Balance (₹x) · Paid ✓ (success chip) · View Receipt (outline) · disabled "Waiting approval" |
| **UpiPanel** | member, amount, UPI ID copy, app choice chips, QR (web) / intent (app), "I've paid" + UTR, success modal with confetti (respect reduce-motion) |
| **StatusChip** | Paid · Pending · Partial · In Progress · New · Due Soon · Overdue · Completed · Delivered (icon + word) |
| **OfflineScreen** | dark-green full screen, wifi-off icon, checklist of what still works, sync note |
| **SyncChip** | Online · All data synced / Offline · 3 waiting / 13 of 15 phones synced |
| **ChartCard** (web) | `fl_chart`; units bars primary-400, revenue line coral, forecast dashed amber, deadline line danger |
| **DataTable** (web) | zebra cream rows, sticky header, selection checkboxes, row hover primary-50 |
| **SidePanel** (web) | header + ✕, scroll body, sticky footer actions |
| **PinPad**, **ReadAloudButton**, **RoadmapBanner**, **EmptyState** | as before |

## 6. Voice UX guidelines
Outcome first, then detail ("சேமிக்கப்பட்டது. 40-இல் 20."); numbers via our verbaliser, money always with "ரூபாய்"; prompts ≤ 8 s with one example; earcons (start/stop/saved/error); never read another member's money aloud on a shared screen.

## 7. Motion
150–250 ms ease-out; mic pulse rings on listening; progress fills on update; sync icon morph 📱→⏳→☁️✓ (offline demo); success check + light confetti on payment recorded (off under reduce-motion). No blur/parallax (low-end GPUs).

## 8. Illustration & imagery
Flat illustrations of Tamil women (saree, varied ages and skin tones) with bags/thread/baskets, plants and soft hills — as in the mockups; product thumbnails are simple flat icons (bag, kurta, pouch, saree) or photos the SHG uploads. No stock photos of real people.

## 9. Flutter implementation
`KuralviTheme.light()` builds `ThemeData` (Material 3, `ColorScheme.fromSeed` overridden with tokens) + `ThemeExtension<KuralviTokens>` for tiles/status/money colours; same theme for `apps/mobile` and `apps/dashboard_web`; fonts bundled as assets (no network fetch); test Tamil text rendering on both web renderers before choosing one.
