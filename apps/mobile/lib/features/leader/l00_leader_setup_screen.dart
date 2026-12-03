import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// L00 — Leader onboarding & group setup (`docs/13` L00, `docs/10` F0).
class L00LeaderSetupScreen extends ConsumerStatefulWidget {
  const L00LeaderSetupScreen({super.key});

  @override
  ConsumerState<L00LeaderSetupScreen> createState() =>
      _L00LeaderSetupScreenState();
}

class _L00LeaderSetupScreenState extends ConsumerState<L00LeaderSetupScreen> {
  final _groupNameCtrl = TextEditingController(text: 'Mullai SHG');
  final _villageCtrl = TextEditingController(text: 'Thondamuthur');
  final _districtCtrl = TextEditingController(text: 'Coimbatore');
  final _membersCountCtrl = TextEditingController(text: '15');
  final _otpCtrl = TextEditingController(text: '123456');

  int _disputeWindowSeconds = 120;
  bool _busy = false;
  String? _errorText;

  @override
  void dispose() {
    _groupNameCtrl.dispose();
    _villageCtrl.dispose();
    _districtCtrl.dispose();
    _membersCountCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final name = _groupNameCtrl.text.trim();
    final village = _villageCtrl.text.trim();
    final district = _districtCtrl.text.trim();
    final otp = _otpCtrl.text.trim();
    if (name.length < 2 || village.isEmpty || district.isEmpty) {
      setState(() => _errorText = 'Enter group name, village, and district.');
      return;
    }
    if (otp != '123456') {
      setState(() => _errorText = 'Simulated OTP requires Demo code 123456.');
      return;
    }

    setState(() {
      _busy = true;
      _errorText = null;
    });
    try {
      final estMembers = int.tryParse(_membersCountCtrl.text.trim()) ?? 15;
      final settingsJson = jsonEncode(<String, Object?>{
        'rule_version': 1,
        'fairness_cap_bps': 1500,
        'dispute_window_seconds': _disputeWindowSeconds,
        'member_quorum_pct': 50,
        'group_fund_pct': 0,
        'leader_stipend_paise': 0,
        'estimated_members': estMembers,
        'second_approver_id': null,
      });
      final gid = await ref
          .read(opWriterProvider)
          .createGroup(
            profileId: 'onboarding_leader',
            name: name,
            village: village,
            district: district,
            state: 'Tamil Nadu',
            language: ref.read(localeProvider).languageCode,
            settingsJson: settingsJson,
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
      title: 'L00 · ${l10n.l00Title}',
      spokenSummary: l10n.l00Title,
      body: ListView(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        children: [
          Card(
            color: KuralviColors.warning100,
            child: Padding(
              padding: const EdgeInsets.all(KuralviSpacing.s12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Wrap(
                    spacing: KuralviSpacing.s8,
                    runSpacing: KuralviSpacing.s4,
                    children: [
                      StatusChip(
                        kind: StatusChipKind.waiting,
                        labelOverride: 'Simulated OTP SMS',
                      ),
                    ],
                  ),
                  const SizedBox(height: KuralviSpacing.s8),
                  Text(
                    'Demo code 123456',
                    style: KuralviTypography.body.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: KuralviSpacing.s12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(KuralviSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: KuralviSpacing.s8,
                    runSpacing: KuralviSpacing.s8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        'Group Details',
                        style: KuralviTypography.title,
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.mic_rounded, size: 18),
                        label: const Text('Voice fill: முல்லை குழு'),
                        onPressed: () {
                          setState(() => _groupNameCtrl.text = 'Mullai SHG');
                          unawaited(speakUiSummary(ref, 'Mullai SHG'));
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: KuralviSpacing.s12),
                  TextField(
                    key: const Key('l00_group_name'),
                    controller: _groupNameCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.s02GroupNameLabel,
                    ),
                  ),
                  const SizedBox(height: KuralviSpacing.s12),
                  TextField(
                    key: const Key('l00_village'),
                    controller: _villageCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.s02VillageLabel,
                    ),
                  ),
                  const SizedBox(height: KuralviSpacing.s12),
                  TextField(
                    key: const Key('l00_district'),
                    controller: _districtCtrl,
                    decoration: const InputDecoration(labelText: 'District'),
                  ),
                  const SizedBox(height: KuralviSpacing.s12),
                  TextField(
                    key: const Key('l00_members_est'),
                    controller: _membersCountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Estimated members',
                    ),
                  ),
                  const SizedBox(height: KuralviSpacing.s12),
                  TextField(
                    key: const Key('l00_otp'),
                    controller: _otpCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: l10n.s02OtpBanner),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: KuralviSpacing.s12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(KuralviSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quick Rules (L17)',
                    style: KuralviTypography.title,
                  ),
                  const SizedBox(height: KuralviSpacing.s8),
                  Wrap(
                    spacing: KuralviSpacing.s8,
                    runSpacing: KuralviSpacing.s8,
                    children: [
                      ChoiceChip(
                        label: const Text('48 hours (Standard)'),
                        selected: _disputeWindowSeconds == 172800,
                        onSelected: (_) =>
                            setState(() => _disputeWindowSeconds = 172800),
                      ),
                      ChoiceChip(
                        label: const Text('2 min (Demo)'),
                        selected: _disputeWindowSeconds == 120,
                        onSelected: (_) =>
                            setState(() => _disputeWindowSeconds = 120),
                      ),
                    ],
                  ),
                  const SizedBox(height: KuralviSpacing.s8),
                  const Text(
                    'Second approver can be picked later in L17 Rules after '
                    'members join.',
                    style: KuralviTypography.caption,
                  ),
                ],
              ),
            ),
          ),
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
          FilledButton(
            key: const Key('l00_continue_btn'),
            onPressed: _busy ? null : _submit,
            child: Text(l10n.s01Continue),
          ),
        ],
      ),
    );
  }
}
