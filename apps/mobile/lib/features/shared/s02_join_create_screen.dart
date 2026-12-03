import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/auth/offline_join_bundle.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// S02 — Join an existing SHG (offline QR bundle / 6-digit code) or create a
/// new group as leader (`docs/12` S02, `docs/10` F0).
class S02JoinCreateScreen extends ConsumerStatefulWidget {
  const S02JoinCreateScreen({super.key});

  @override
  ConsumerState<S02JoinCreateScreen> createState() =>
      _S02JoinCreateScreenState();
}

class _S02JoinCreateScreenState extends ConsumerState<S02JoinCreateScreen> {
  final _codeDigits = List<TextEditingController>.generate(
    6,
    (_) => TextEditingController(),
  );
  final _qrController = TextEditingController();
  final _groupNameController = TextEditingController();
  final _villageController = TextEditingController();
  final _otpController = TextEditingController(text: '123456');

  bool _creatingMode = false;
  String? _errorText;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _codeDigits) {
      c.dispose();
    }
    _qrController.dispose();
    _groupNameController.dispose();
    _villageController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _joinGroup() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _errorText = null;
    });
    try {
      final qrRaw = _qrController.text.trim();
      final code = _codeDigits.map((c) => c.text.trim()).join();
      final res = qrRaw.isNotEmpty
          ? OfflineJoinBundleParser.parseQrBundle(
              qrRaw,
              now: ref.read(nowProvider)(),
            )
          : OfflineJoinBundleParser.resolveInviteCode(
              code,
              now: ref.read(nowProvider)(),
            );

      switch (res) {
        case Err(:final error):
          setState(() => _errorText = error.message);
          unawaited(speakUiSummary(ref, error.message));
        case Ok(:final value):
          final db = ref.read(appDbProvider);
          final existing = await db.getGroupById(value.groupId);
          if (existing == null) {
            await ref
                .read(opWriterProvider)
                .createGroup(
                  id: value.groupId,
                  profileId: 'onboarding_join',
                  name: value.groupName,
                  village: 'Thondamuthur',
                  district: 'Coimbatore',
                  state: 'Tamil Nadu',
                  language: value.language,
                  settingsJson:
                      '{"fairness_cap_bps":1500,"dispute_window_seconds":120}',
                );
          }
          ref.read(pendingGroupJoinProvider.notifier).state = (
            id: value.groupId,
            name: value.groupName,
          );
          final prev = ref.read(activeProfileProvider);
          ref.read(activeProfileProvider.notifier).state = ActiveProfile(
            id: prev.id,
            name: prev.name,
            role: Role.member,
            groupId: value.groupId,
            groupName: value.groupName,
          );
          if (!mounted) return;
          context.go('/s03');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _createGroup() async {
    if (_busy) return;
    final name = _groupNameController.text.trim();
    final village = _villageController.text.trim();
    final otp = _otpController.text.trim();
    if (name.length < 2 || village.isEmpty || otp != '123456') {
      setState(() {
        _errorText = 'Enter group name, village, and simulated OTP 123456.';
      });
      return;
    }

    setState(() {
      _busy = true;
      _errorText = null;
    });
    try {
      final gid = await ref
          .read(opWriterProvider)
          .createGroup(
            profileId: 'onboarding_leader',
            name: name,
            village: village,
            district: 'Coimbatore',
            state: 'Tamil Nadu',
            language: ref.read(localeProvider).languageCode,
            settingsJson:
                '{"fairness_cap_bps":1500,"dispute_window_seconds":120}',
          );
      ref.read(pendingGroupJoinProvider.notifier).state = (id: gid, name: name);
      ref.read(activeProfileProvider.notifier).state = ActiveProfile(
        id: 'mem_leader_pending',
        name: name,
        role: Role.leader,
        groupId: gid,
        groupName: name,
      );
      if (!mounted) return;
      context.go('/s03');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    return KuralviPageScaffold(
      title: 'S02 · ${l10n.s02Title}',
      spokenSummary: l10n.s02Title,
      body: ListView(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        children: [
          Wrap(
            spacing: KuralviSpacing.s8,
            runSpacing: KuralviSpacing.s8,
            children: [
              ChoiceChip(
                label: Text(l10n.s02JoinCardTitle),
                selected: !_creatingMode,
                onSelected: (_) => setState(() {
                  _creatingMode = false;
                  _errorText = null;
                }),
              ),
              ChoiceChip(
                label: Text(l10n.s02CreateCardTitle),
                selected: _creatingMode,
                onSelected: (_) => setState(() {
                  _creatingMode = true;
                  _errorText = null;
                }),
              ),
            ],
          ),
          const SizedBox(height: KuralviSpacing.s16),
          if (!_creatingMode) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(KuralviSpacing.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.s02JoinCardTitle, style: KuralviTypography.title),
                    const SizedBox(height: KuralviSpacing.s4),
                    Text(
                      l10n.s02JoinCardSubtitle,
                      style: KuralviTypography.caption,
                    ),
                    const SizedBox(height: KuralviSpacing.s16),
                    Text(l10n.s02GroupCodeLabel, style: KuralviTypography.body),
                    const SizedBox(height: KuralviSpacing.s8),
                    Row(
                      children: [
                        for (var i = 0; i < 6; i += 1)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: KuralviSpacing.s4,
                              ),
                              child: TextField(
                                key: ValueKey<String>('s02_digit_$i'),
                                controller: _codeDigits[i],
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                maxLength: 1,
                                decoration: const InputDecoration(
                                  counterText: '',
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: KuralviSpacing.s12,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: KuralviSpacing.s12),
                    TextField(
                      key: const Key('s02_qr_field'),
                      controller: _qrController,
                      decoration: InputDecoration(
                        labelText: l10n.s02QrPayloadLabel,
                        hintText: 'KV1....',
                      ),
                    ),
                    const SizedBox(height: KuralviSpacing.s12),
                    OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          _qrController.text =
                              OfflineJoinBundleParser.encodeDemoQrBundle(
                                now: ref.read(nowProvider)(),
                              );
                        });
                      },
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                      label: Text(l10n.s02ScanOfflineQr),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(KuralviSpacing.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.s02CreateCardTitle,
                      style: KuralviTypography.title,
                    ),
                    const SizedBox(height: KuralviSpacing.s8),
                    const SandboxBadge(),
                    const SizedBox(height: KuralviSpacing.s8),
                    Text(l10n.s02OtpBanner, style: KuralviTypography.caption),
                    const SizedBox(height: KuralviSpacing.s12),
                    TextField(
                      key: const Key('s02_group_name_field'),
                      controller: _groupNameController,
                      decoration: InputDecoration(
                        labelText: l10n.s02GroupNameLabel,
                      ),
                    ),
                    const SizedBox(height: KuralviSpacing.s12),
                    TextField(
                      key: const Key('s02_village_field'),
                      controller: _villageController,
                      decoration: InputDecoration(
                        labelText: l10n.s02VillageLabel,
                      ),
                    ),
                    const SizedBox(height: KuralviSpacing.s12),
                    TextField(
                      key: const Key('s02_otp_field'),
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'OTP'),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (_errorText != null) ...[
            const SizedBox(height: KuralviSpacing.s12),
            Text(
              _errorText!,
              style: KuralviTypography.body.copyWith(
                color: KuralviColors.danger500,
              ),
            ),
          ],
          const SizedBox(height: KuralviSpacing.s20),
          if (_creatingMode) ...[
            OutlinedButton.icon(
              onPressed: () => context.go('/l00'),
              icon: const Icon(Icons.tune_rounded),
              label: const Text('Full Leader Setup (L00)'),
            ),
            const SizedBox(height: KuralviSpacing.s8),
          ],
          FilledButton(
            onPressed: _busy
                ? null
                : (_creatingMode ? _createGroup : _joinGroup),
            child: Text(
              _creatingMode
                  ? l10n.s02CreateGroupButton
                  : l10n.s02JoinGroupButton,
            ),
          ),
        ],
      ),
    );
  }
}
