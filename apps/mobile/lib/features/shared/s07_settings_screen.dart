import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/consent/consent_service.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// S07 — Settings, Sync status, PIN change, Cloud AI toggle & Mocks Disclosures
/// (`docs/12` S07, `docs/16` §§3, 6).
class S07SettingsScreen extends ConsumerStatefulWidget {
  const S07SettingsScreen({super.key});

  @override
  ConsumerState<S07SettingsScreen> createState() => _S07SettingsScreenState();
}

class _S07SettingsScreenState extends ConsumerState<S07SettingsScreen> {
  bool _syncing = false;
  int _pendingCount = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_refreshPendingCount());
  }

  Future<void> _refreshPendingCount() async {
    final ops = await ref.read(appDbProvider).getPendingOps();
    if (!mounted) return;
    setState(() => _pendingCount = ops.length);
  }

  Future<void> _toggleCloudAi(bool value) async {
    final profile = ref.read(activeProfileProvider);
    final consentSvc = ref.read(consentServiceProvider);
    final db = ref.read(appDbProvider);
    final writer = ref.read(opWriterProvider);
    if (await db.getGroupById(profile.groupId) == null) {
      await writer.createGroup(
        id: profile.groupId,
        profileId: profile.id,
        name: profile.groupName,
        village: 'Thondamuthur',
        district: 'Coimbatore',
        state: 'Tamil Nadu',
        settingsJson: '{"fairness_cap_bps":1500,"dispute_window_seconds":120}',
      );
    }

    if (value) {
      await consentSvc.grantConsent(
        actorProfileId: profile.id,
        groupId: profile.groupId,
        memberId: profile.id,
        purpose: ConsentPurpose.cloudAi,
        method: ConsentMethod.tap,
        transcript: ConsentTexts.cloudAiTa,
      );
    } else {
      final rows = await db.getConsentsForMember(
        profile.id,
        ConsentPurpose.cloudAi.wireName,
      );
      if (rows.isNotEmpty &&
          rows.first.granted &&
          rows.first.revokedAt == null) {
        await consentSvc.revokeConsent(
          actorProfileId: profile.id,
          groupId: profile.groupId,
          consentId: rows.first.id,
        );
      }
    }

    ref.read(appSettingsProvider.notifier).state = ref
        .read(appSettingsProvider)
        .copyWith(cloudAiConsented: value);
    await _refreshPendingCount();
  }

  Future<void> _runSyncNow() async {
    if (_syncing) return;
    setState(() => _syncing = true);
    try {
      await ref.read(manualSyncActionProvider)(ref);
      await _refreshPendingCount();
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _changePin() async {
    final profile = ref.read(activeProfileProvider);
    final ok = await showPinRepromptSheet(
      context,
      ref,
      verifyForMemberId: profile.id,
    );
    if (!ok || !mounted) return;
    unawaited(speakUiSummary(ref, 'PIN verified for ${profile.name}'));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final settings = ref.watch(appSettingsProvider);
    final syncState = ref.watch(syncStateProvider);
    final lastSyncMs = ref.watch(lastSyncedAtMsProvider);
    ref.watch(dataRevisionProvider);

    final lastSyncedLabel = lastSyncMs == null
        ? 'Not synced yet'
        : DateTime.fromMillisecondsSinceEpoch(lastSyncMs).toLocal().toString();

    return KuralviPageScaffold(
      title: 'S07 · ${l10n.settingsTitle}',
      spokenSummary: '${l10n.settingsTitle}. $_pendingCount',
      body: ListView(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(KuralviSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: KuralviSpacing.s8,
                    runSpacing: KuralviSpacing.s4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text('Sync', style: KuralviTypography.title),
                      SyncStateIcon(state: syncState),
                    ],
                  ),
                  const SizedBox(height: KuralviSpacing.s8),
                  Text(
                    'Pending ops: $_pendingCount · $lastSyncedLabel',
                    style: KuralviTypography.caption,
                  ),
                  const SizedBox(height: KuralviSpacing.s12),
                  FilledButton.icon(
                    key: const Key('s07_sync_now_btn'),
                    onPressed: _syncing ? null : _runSyncNow,
                    icon: const Icon(Icons.sync_rounded),
                    label: Text(l10n.s07SyncNow),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: KuralviSpacing.s12),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(KuralviSpacing.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.chooseLanguageTitle,
                        style: KuralviTypography.body,
                      ),
                      const SizedBox(height: KuralviSpacing.s8),
                      Wrap(
                        spacing: KuralviSpacing.s8,
                        runSpacing: KuralviSpacing.s8,
                        children: [
                          ChoiceChip(
                            label: Text(l10n.languageTamil),
                            selected: locale.languageCode == 'ta',
                            onSelected: (_) {
                              ref.read(localeProvider.notifier).state =
                                  const Locale('ta');
                            },
                          ),
                          ChoiceChip(
                            label: Text(l10n.languageEnglish),
                            selected: locale.languageCode == 'en',
                            onSelected: (_) {
                              ref.read(localeProvider.notifier).state =
                                  const Locale('en');
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SwitchListTile(
                  title: Text(l10n.s07SpeechSpeed),
                  subtitle: Text(
                    settings.slowSpeech
                        ? l10n.s07SpeedSlow
                        : l10n.s07SpeedNormal,
                  ),
                  value: settings.slowSpeech,
                  onChanged: (v) {
                    ref.read(appSettingsProvider.notifier).state = settings
                        .copyWith(slowSpeech: v);
                  },
                ),
                Padding(
                  padding: const EdgeInsets.all(KuralviSpacing.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${l10n.s07TextSize}: '
                        '${(settings.textScaleFactor * 100).round()}%',
                        style: KuralviTypography.body,
                      ),
                      const SizedBox(height: KuralviSpacing.s8),
                      Wrap(
                        spacing: KuralviSpacing.s8,
                        runSpacing: KuralviSpacing.s8,
                        children: [
                          for (final scale in const [1.0, 1.3, 2.0])
                            ChoiceChip(
                              label: Text('${(scale * 100).round()}%'),
                              selected: settings.textScaleFactor == scale,
                              onSelected: (_) {
                                ref.read(appSettingsProvider.notifier).state =
                                    settings.copyWith(textScaleFactor: scale);
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                SwitchListTile(
                  key: const Key('s07_cloud_ai_switch'),
                  title: Text(l10n.s07CloudAiToggle),
                  subtitle: Text(
                    locale.languageCode == 'ta'
                        ? ConsentTexts.cloudAiTa
                        : ConsentTexts.cloudAiEn,
                  ),
                  value: settings.cloudAiConsented,
                  onChanged: _toggleCloudAi,
                ),
                ListTile(
                  title: Text(l10n.s05Title),
                  subtitle: const Text('Tier T2 · IndicConformer-ta int8'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/s05'),
                ),
                ListTile(
                  title: Text(l10n.s07ChangePin),
                  leading: const Icon(Icons.lock_outline_rounded),
                  onTap: _changePin,
                ),
              ],
            ),
          ),
          const SizedBox(height: KuralviSpacing.s16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(KuralviSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: KuralviSpacing.s8,
                    runSpacing: KuralviSpacing.s4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        l10n.s07DisclosuresTitle,
                        style: KuralviTypography.title,
                      ),
                      const SandboxBadge(),
                    ],
                  ),
                  const SizedBox(height: KuralviSpacing.s8),
                  const _DisclosureRow(
                    'OTP SMS',
                    'Simulated (fixed demo code 123456)',
                  ),
                  const _DisclosureRow(
                    'UPI Payouts',
                    'Simulated adapter — no real money moved',
                  ),
                  const _DisclosureRow(
                    'WhatsApp / SMS',
                    'Sandbox / simulated (in-app notifications are real)',
                  ),
                  const _DisclosureRow(
                    'Groq LLM & Whisper + Lyzr',
                    'Real free-tier APIs only when online & consented',
                  ),
                  const _DisclosureRow(
                    'LokOS Records',
                    'Mock / roadmap placeholder',
                  ),
                  const _DisclosureRow('ONDC / GeM / eSARAS', 'Roadmap only'),
                  const SizedBox(height: KuralviSpacing.s8),
                  Text(
                    l10n.s07GrievanceContact,
                    style: KuralviTypography.caption,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DisclosureRow extends StatelessWidget {
  const _DisclosureRow(this.name, this.status);
  final String name;
  final String status;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: KuralviSpacing.s4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: KuralviColors.primary500,
          ),
          const SizedBox(width: KuralviSpacing.s8),
          Expanded(
            child: Text('$name: $status', style: KuralviTypography.caption),
          ),
        ],
      ),
    );
  }
}
