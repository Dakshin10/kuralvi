# Phase 7A (M2 & M4 UI) — Onboarding, Member Screens (Non-Money) & Local Notifications

**Commit:** `ca4f8ea` (`feat(agent,mobile): implement Phase 6 orchestrator/monitor and Phase 7A-7B onboarding, member, and leader workflows`)

## 1. Objective
Deliver the shared onboarding flow (`S01`–`S08`), the member experience (`M01`, `M03`–`M05`, `M10`–`M12`, plus Phase 8 money-route placeholders `M06`–`M09`), offline QR bundle join (`OfflineJoinBundleParser`), local reminder scheduling (`NotificationScheduler`), and `200%` text-scale / `56 dp` touch accessibility compliance (`docs/12`, `docs/11` §2 & §7, `docs/15`).

## 2. Tech & Wiring Added
- **Localization (`packages/kuralvi_l10n`):** Extended `app_en.arb` and `app_ta.arb` and regenerated `AppLocalizations` (`flutter gen-l10n`) for onboarding, consent, settings, disclosures, member home, progress reporting, and voice/keypad labels.
- **Navigation & Providers (`apps/mobile/lib/app/`):**
  - Wired `/s01`–`/s08`, `/settings`, `/help`, `/m01`, `/m/speak`, `/m/messages`, `/m/records`, and stateful `MemberShell` tabs (`/m/home`, `/m/work`, `/m/work/:orderId/report`, `/m/earnings/...`, `/m/more`).
  - Preserved `kuralvi://` deep-link normalization (`normalizeKuralviDeepLink`) and strict `roleGuardRedirect` isolation so members never access `/l/*` routes (`T-SEC-1`).
- **Offline QR Parser & Notification Adapter (`apps/mobile/lib/core/auth/offline_join_bundle.dart`, `apps/mobile/lib/core/notifications/notification_scheduler.dart`):**
  - `OfflineJoinBundleParser` validates signed `KV1.<base64url>.<sig>` offline join QR bundles (`<= 1024` bytes, expiry check) alongside 6-digit invite codes.
  - `NotificationScheduler` abstracts Android local notifications (`PlatformNotificationAdapter` via `MethodChannel('in.kuralvi/notifications')` + `InMemoryNotificationAdapter` for tests) to schedule sync pull & 7 PM reporting reminders with `kuralvi://` deep links.

## 3. Screens & Features Added
- **Shared Onboarding & Settings (`apps/mobile/lib/features/shared/`):**
  - `S01LanguageScreen`: Tamil/English selection with spoken preview.
  - `S02JoinCreateScreen`: Join via QR/offline bundle or 6-digit code, or link to full leader setup (`/l00`).
  - `S03AddProfileScreen`: Spoken name confirmation, role selection, double-entry 4-digit PIN.
  - `S04VoiceConsentScreen`: Enforces full audio playback gate before buttons unlock; separate optional `cloud_ai` consent checkbox explicitly naming Groq & Lyzr (`ConsentService`).
  - `S05ModelDownloadScreen`: Displays device RAM tier, Wi-Fi-only download status, and *"use without voice for now"* bypass.
  - `S06MicTestScreen`: Mic calibration with automatic keypad fallback after two consecutive failures.
  - `S07SettingsScreen`: Language, TTS speed, text scale, cloud AI consent toggle, model tier, `Sync now` state transition trigger, PIN change, and mandatory Disclosures list naming simulated OTP SMS and UPI payout integrations (`docs/16` §6).
  - `S08HelpScreen`: Three help clip placeholders with spoken audio guidance.
- **Member Workflow (`apps/mobile/lib/features/member/`):**
  - `M01ProfilePickerScreen`: Visual tile picker + `PinPad` enforcing `3` wrong attempts -> `30 s` spoken lockout (`Argon2id`) and leader reset entry.
  - `M03HomeScreen`: Personalized greeting, max 2 order cards showing `today's target = ceil(remaining / daysLeft)` using UTC calendar date parsing, 4 quick-action tiles, contextual *"Task changed"* / *"Approvals"* cards, first-open-of-day spoken summary, and strict `T-SEC-1` isolation of peers' private metrics.
  - `M04ReportProgressScreen`: Voice | Type tabs (`M05VoiceCaptureModal`), giant stepper, Today/Yesterday date chips, read-back `ConfirmCard`, over-remaining guard (*"only X left, did you mean Y?"*), sync-state badges per entry, and *"Correct this"* creating an append-only adjustment op.
  - `M10MessagesScreen`, `M11RecordsScreen`, `M12MoreScreen`, and `M06–M09` `RoadmapBanner` route placeholders (`m06_earnings_placeholders.dart`).

## 4. Verification
- Covered by `apps/mobile/test/features/phase7_screens_test.dart`:
  - All `S01`–`S08` & `M01`–`M12` routes render with `ReadAloudButton`, `SyncStateIcon`, and zero overflow at `200%` text scale on `360x800`.
  - `S02` offline QR join, `S04` audio-playback gate + Groq/Lyzr consent log, `S06` two-failure keypad fallback.
  - `F3` offline voice progress (`"இன்று 15 பைகள் முடித்தேன்"`) -> `ConfirmCard` -> `savedLocally` -> `M10` play/heard receipt -> `S07` Disclosures & sync animation -> `T-SEC-1` peer isolation.
  - `M01` 3-wrong-PIN `30 s` spoken lockout & profile switch, plus `NotificationScheduler` `kuralvi://` scheduling.
