import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// L17 — Versioned Group Rules & Second Approver Picker (`docs/13` L17).
/// Changes require leader PIN and apply to NEW orders only.
class L17RulesApproversScreen extends ConsumerStatefulWidget {
  const L17RulesApproversScreen({super.key});

  @override
  ConsumerState<L17RulesApproversScreen> createState() =>
      _L17RulesApproversScreenState();
}

class _L17RulesApproversScreenState
    extends ConsumerState<L17RulesApproversScreen> {
  final _defaultRateCtrl = TextEditingController(text: '70');
  final _fundPctCtrl = TextEditingController(text: '0');
  final _stipendCtrl = TextEditingController(text: '0');
  final _quorumPctCtrl = TextEditingController(text: '50');
  final _fairnessCtrl = TextEditingController(text: '15');

  int _ruleVersion = 1;
  int _disputeWindowSeconds = 120;
  String? _secondApproverId;
  bool _loadedOnce = false;
  String? _statusMsg;

  @override
  void dispose() {
    _defaultRateCtrl.dispose();
    _fundPctCtrl.dispose();
    _stipendCtrl.dispose();
    _quorumPctCtrl.dispose();
    _fairnessCtrl.dispose();
    super.dispose();
  }

  Future<({GroupData? group, List<MemberData> candidates})> _load() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final group = await db.getGroupById(profile.groupId);
    final members = await db.getMembersForGroup(profile.groupId);
    final candidates = members
        .where((m) => m.id != profile.id && m.role != Role.operator.name)
        .toList();

    if (!_loadedOnce && group != null) {
      _loadedOnce = true;
      try {
        final map = (jsonDecode(group.settingsJson) as Map).map(
          (k, v) => MapEntry(k.toString(), v),
        );
        _ruleVersion = (map['rule_version'] as num?)?.toInt() ?? 1;
        _disputeWindowSeconds =
            (map['dispute_window_seconds'] as num?)?.toInt() ?? 120;
        _defaultRateCtrl.text =
            '${((map['default_rate_paise'] as num?)?.toInt() ?? 7000) ~/ 100}';
        _fundPctCtrl.text = '${(map['group_fund_pct'] as num?)?.toInt() ?? 0}';
        _stipendCtrl.text =
            '${((map['leader_stipend_paise'] as num?)?.toInt() ?? 0) ~/ 100}';
        _quorumPctCtrl.text =
            '${(map['member_quorum_pct'] as num?)?.toInt() ?? 50}';
        _fairnessCtrl.text =
            '${((map['fairness_cap_bps'] as num?)?.toInt() ?? 1500) ~/ 100}';
        _secondApproverId = map['second_approver_id'] as String?;
      } on FormatException catch (_) {}
      _secondApproverId ??= candidates
          .where((m) => m.role == Role.approver.name)
          .firstOrNull
          ?.id;
      _secondApproverId ??= candidates.firstOrNull?.id;
    }

    return (group: group, candidates: candidates);
  }

  Future<void> _saveRules() async {
    final profile = ref.read(activeProfileProvider);
    final pinOk = await showPinRepromptSheet(
      context,
      ref,
      verifyForMemberId: profile.id,
    );
    if (!pinOk || !mounted) return;

    final nextVer = _ruleVersion + 1;
    final nextSettings = jsonEncode(<String, Object?>{
      'rule_type': 'piece_rate',
      'rule_version': nextVer,
      'default_rate_paise':
          (int.tryParse(_defaultRateCtrl.text.trim()) ?? 70) * 100,
      'group_fund_pct': int.tryParse(_fundPctCtrl.text.trim()) ?? 0,
      'leader_stipend_paise':
          (int.tryParse(_stipendCtrl.text.trim()) ?? 0) * 100,
      'dispute_window_seconds': _disputeWindowSeconds,
      'member_quorum_pct': int.tryParse(_quorumPctCtrl.text.trim()) ?? 50,
      'fairness_cap_bps': (int.tryParse(_fairnessCtrl.text.trim()) ?? 15) * 100,
      'second_approver_id': _secondApproverId,
      'applies_to': 'new_orders_only',
    });

    final writer = ref.read(opWriterProvider);
    await writer.updateGroupSettings(
      actorProfileId: profile.id,
      groupId: profile.groupId,
      settingsJson: nextSettings,
    );

    if (_secondApproverId != null) {
      final db = ref.read(appDbProvider);
      final target = await db.getMemberById(_secondApproverId!);
      if (target != null && target.role != Role.approver.name) {
        await writer.updateMemberProfile(
          actorProfileId: profile.id,
          groupId: profile.groupId,
          memberId: target.id,
          role: Role.approver.name,
        );
      }
    }

    if (!mounted) return;
    setState(() {
      _ruleVersion = nextVer;
      _statusMsg = 'Saved rules v$nextVer (applies to new orders only).';
    });
    unawaited(speakUiSummary(ref, _statusMsg!));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    ref.watch(dataRevisionProvider);

    return FutureBuilder(
      future: _load(),
      builder: (context, snapshot) {
        final candidates = snapshot.data?.candidates ?? const <MemberData>[];

        return KuralviPageScaffold(
          title: 'L17 · ${l10n.l17Title}',
          spokenSummary: '${l10n.l17Title} version $_ruleVersion',
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(KuralviSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: KuralviColors.primary50,
                  child: Padding(
                    padding: const EdgeInsets.all(KuralviSpacing.s12),
                    child: Text(
                      'Rule v$_ruleVersion · Changes apply to new orders only; '
                      'existing active orders keep their agreed rules.',
                      style: KuralviTypography.body.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s12),
                TextField(
                  controller: _defaultRateCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Piece-rate default ₹ / unit',
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s8),
                TextField(
                  controller: _fundPctCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Group fund %'),
                ),
                const SizedBox(height: KuralviSpacing.s8),
                TextField(
                  controller: _stipendCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Leader stipend ₹',
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s8),
                TextField(
                  controller: _quorumPctCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Member agreement quorum %',
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s8),
                TextField(
                  controller: _fairnessCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Fairness cap % max share per member',
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s12),
                const Text('Dispute window', style: KuralviTypography.title),
                const SizedBox(height: KuralviSpacing.s8),
                Wrap(
                  spacing: KuralviSpacing.s8,
                  runSpacing: KuralviSpacing.s8,
                  children: [
                    ChoiceChip(
                      label: const Text('48 hours'),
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
                if (candidates.isNotEmpty) ...[
                  const SizedBox(height: KuralviSpacing.s12),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue:
                        candidates.any((c) => c.id == _secondApproverId)
                        ? _secondApproverId
                        : candidates.first.id,
                    decoration: const InputDecoration(
                      labelText: 'Second Approver (≠ Leader)',
                    ),
                    items: [
                      for (final c in candidates)
                        DropdownMenuItem(
                          value: c.id,
                          child: Text('${c.displayName} (${c.role})'),
                        ),
                    ],
                    onChanged: (v) => setState(() => _secondApproverId = v),
                  ),
                ],
                if (_statusMsg != null) ...[
                  const SizedBox(height: KuralviSpacing.s12),
                  Text(
                    _statusMsg!,
                    style: KuralviTypography.body.copyWith(
                      color: KuralviColors.success500,
                    ),
                  ),
                ],
                const SizedBox(height: KuralviSpacing.s20),
                FilledButton.icon(
                  key: const Key('l17_save_rules_btn'),
                  onPressed: _saveRules,
                  icon: const Icon(Icons.verified_user_outlined),
                  label: const Text('Save Rules (Leader PIN)'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
