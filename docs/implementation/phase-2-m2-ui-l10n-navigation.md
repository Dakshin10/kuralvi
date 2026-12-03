# Phase 2 (M2 UI/L10n) — Design System, Tamil Number Engine & Navigation Shells

**Commit:** `22ea6d1` (`feat(ui,l10n,nav): add Kuralvi design system, Tamil number engine, role shells, and gallery`)

## 1. Objective
Build the Tamil-first accessible UI component library, bilingual (`ta`/`en`) localization & number verbalisation/parsing package, and role-based GoRouter navigation skeleton across mobile and web.

## 2. Tech Added
- **`packages/kuralvi_ui/`:** Design tokens (`KuralviColors`, `KuralviSpacing`, `KuralviTypography`), `KuralviTheme`, offline bundled font assets (`NotoSansTamil-Regular.ttf`, `NotoSans-Regular.ttf`, `BalooThambi2-Regular.ttf`), plus golden widget snapshot testing (`test/goldens/components_200_pct.png`).
- **`packages/kuralvi_l10n/`:** `flutter_localizations`, `intl` (`l10n.yaml`, `app_ta.arb`, `app_en.arb`, generated `AppLocalizations`).
- **`apps/mobile/`:** `flutter_riverpod: ^2.6.1`, `go_router: ^14.6.2`.
- **CI Extension:** Updated `scripts/check_dependencies.py` to forbid raw `Color(` / `Color.from` / `Colors.` literals anywhere outside `packages/kuralvi_ui`.

## 3. Features & Changes Added
- **Design System (`kuralvi_ui`):**
  - Token-isolated theme (`56 dp` minimum touch targets for members, `48 dp` for leaders/web, Tamil line height styling, reduce-motion awareness).
  - Contrast deviation logged in `docs/DEVIATIONS.md`: adjusted `warning500` (`#945700`), `success500`/`moneyPaid` (`#156E44`), and `info500` (`#2458B8`) to pass WCAG AA >= 4.5:1.
  - 12 reusable UI widgets: `MicButton`, `ConfirmCard`, `ProgressCard`, `MoneyCard`, `ProposalCard`, `SyncStateIcon`, `QuorumChecklist`, `ReadAloudButton`, `StatusChip`, `PinPad` (64 dp keys, no digit echo, spoken count hook), `RoadmapBanner`, `SandboxBadge`.
- **Tamil Localization & Number Engine (`kuralvi_l10n`):**
  - `speakNumbers(int paise)` (`T-VOICE-1`): e.g. `840000` paise (`₹8,400`) → `"எட்டாயிரத்து நானூறு ரூபாய்"`.
  - `parseTamilNumber` & `parseCodeMixedSlots` (`T-NLU-1`, `T-NLU-2`): digits, standard Tamil number words, compounds (`ஐநூற்று இருபது` → `520`), colloquial Tamil (`இருவது`), English number words, and code-mixed inputs (`"500 bags 20 naal"`).
- **Navigation, Shells & Gallery (`apps/mobile/`, `apps/dashboard_web/`):**
  - Role-based GoRouter (`router.dart`), `kuralvi://` deep link normalizer (`normalizeKuralviDeepLink`), RBAC route guards (`roleGuardRedirect`), `MemberShell` & `LeaderShell` (`shells.dart`), functional `S01LanguageScreen` with live `ta`/`en` switching (`providers.dart`), debug-only `/debug/gallery` tested at 200% text scale, and `docs/11` route placeholders.
