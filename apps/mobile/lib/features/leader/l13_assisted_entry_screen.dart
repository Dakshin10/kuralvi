import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/agent/tools.dart';
import 'package:kuralvi_mobile/core/consent/consent_service.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// L13 — Assisted Entry for Bookkeeper / JanAI Café (`docs/13` L13, `docs/16` §2,
/// `FR-13`): requires member consent ("ஆம்" or witnessed checkbox), logs
/// `ConsentMethod.assisted` + witness, and displays "Recorded by operator
/// for member".
class L13AssistedEntryScreen extends ConsumerStatefulWidget {
  const L13AssistedEntryScreen({super.key});

  @override
  ConsumerState<L13AssistedEntryScreen> createState() =>
      _L13AssistedEntryScreenState();
}

class _L13AssistedEntryScreenState
    extends ConsumerState<L13AssistedEntryScreen> {
  final _unitsCtrl = TextEditingController(text: '10');
  final Map<String, TextEditingController> _batchCtrls = {};

  bool _batchMode = false;
  String? _selectedMemberId;
  String? _selectedOrderId;
  String? _witnessId;
  bool _memberSpokeAm = false;
  bool _operatorCheckedPresent = false;
  String? _savedLabel;
  String? _errorText;

  @override
  void dispose() {
    _unitsCtrl.dispose();
    for (final c in _batchCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<({List<MemberData> members, List<OrderData> orders})> _load() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final allMembers = await db.getMembersForGroup(profile.groupId);
    final workers = allMembers
        .where((m) => m.role != Role.operator.name)
        .toList();
    final orders = (await db.getOrdersForGroup(profile.groupId))
        .where(
          (o) =>
              o.status == OrderStatus.allocated.name ||
              o.status == OrderStatus.inProgress.name,
        )
        .toList();
    _selectedMemberId ??= workers.firstOrNull?.id;
    _selectedOrderId ??= orders.firstOrNull?.id;
    _witnessId ??= profile.id;
    return (members: workers, orders: orders);
  }

  Future<void> _saveSingle(
    List<MemberData> workers,
    List<OrderData> orders,
  ) async {
    final memberId = _selectedMemberId;
    final orderId = _selectedOrderId;
    final units = int.tryParse(_unitsCtrl.text.trim());
    if (memberId == null || orderId == null || units == null || units < 1) {
      setState(() => _errorText = 'Select member, order, and positive units.');
      return;
    }
    if (!_memberSpokeAm && !_operatorCheckedPresent) {
      setState(
        () => _errorText =
            'Member consent ("ஆம்" or witnessed checkbox) required.',
      );
      return;
    }

    final profile = ref.read(activeProfileProvider);
    final witness = _witnessId ?? profile.id;
    final member = workers.firstWhere((m) => m.id == memberId);

    final consentRes = await ref
        .read(consentServiceProvider)
        .grantConsent(
          actorProfileId: profile.id,
          groupId: profile.groupId,
          memberId: memberId,
          purpose: ConsentPurpose.coreRecords,
          method: ConsentMethod.assisted,
          witnessProfileId: witness,
          transcript: _memberSpokeAm
              ? 'ஆம் (${member.displayName} confirmed aloud)'
              : 'Member present, agreed with witness $witness',
        );
    final String consentId;
    switch (consentRes) {
      case Err(:final error):
        setState(() => _errorText = error.message);
        return;
      case Ok(:final value):
        consentId = value;
    }

    final today = ref
        .read(nowProvider)()
        .toUtc()
        .toIso8601String()
        .split('T')
        .first;
    final progRes = await ref
        .read(agentToolExecutorProvider)
        .recordProgress(
          actor: ToolActor(
            profileId: profile.id,
            groupId: profile.groupId,
            role: profile.role,
            pinVerified: true,
          ),
          channel: 'assisted',
          witnessConsentId: consentId,
          input: <String, Object?>{
            'order_id': orderId,
            'member_id': memberId,
            'units': units,
            'date': today,
            'note': 'Recorded by ${profile.name} for ${member.displayName}',
          },
        );

    if (!mounted) return;
    switch (progRes) {
      case Err(:final error):
        setState(() => _errorText = error.message);
      case Ok():
        final label = 'Recorded by ${profile.name} for ${member.displayName}';
        unawaited(speakUiSummary(ref, label));
        setState(() {
          _savedLabel = '$label · Consent $consentId';
          _errorText = null;
        });
    }
  }

  Future<void> _saveBatch(List<MemberData> workers) async {
    final orderId = _selectedOrderId;
    if (orderId == null) return;
    if (!_memberSpokeAm && !_operatorCheckedPresent) {
      setState(() => _errorText = 'Group meeting witnessed consent required.');
      return;
    }

    final profile = ref.read(activeProfileProvider);
    final witness = _witnessId ?? profile.id;
    final today = ref
        .read(nowProvider)()
        .toUtc()
        .toIso8601String()
        .split('T')
        .first;
    var count = 0;
    for (final m in workers) {
      final ctrl = _batchCtrls[m.id];
      final units = int.tryParse(ctrl?.text.trim() ?? '') ?? 0;
      if (units <= 0) continue;

      final cRes = await ref
          .read(consentServiceProvider)
          .grantConsent(
            actorProfileId: profile.id,
            groupId: profile.groupId,
            memberId: m.id,
            purpose: ConsentPurpose.coreRecords,
            method: ConsentMethod.assisted,
            witnessProfileId: witness,
            transcript: 'Batch meeting consent by ${m.displayName}',
          );
      if (cRes is Ok<String>) {
        await ref
            .read(agentToolExecutorProvider)
            .recordProgress(
              actor: ToolActor(
                profileId: profile.id,
                groupId: profile.groupId,
                role: profile.role,
                pinVerified: true,
              ),
              channel: 'assisted',
              witnessConsentId: cRes.value,
              input: <String, Object?>{
                'order_id': orderId,
                'member_id': m.id,
                'units': units,
                'date': today,
                'note': 'Recorded by ${profile.name} for ${m.displayName}',
              },
            );
        count += 1;
      }
    }
    if (!mounted) return;
    setState(() {
      _savedLabel = 'Recorded $count batch entries by ${profile.name}.';
      _errorText = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    ref.watch(dataRevisionProvider);

    return FutureBuilder(
      future: _load(),
      builder: (context, snapshot) {
        final members = snapshot.data?.members ?? const <MemberData>[];
        final orders = snapshot.data?.orders ?? const <OrderData>[];
        final selectedMember = members
            .where((m) => m.id == _selectedMemberId)
            .firstOrNull;

        return KuralviPageScaffold(
          title: 'L13 · ${l10n.l13Title}',
          spokenSummary: l10n.l13Title,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(KuralviSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: KuralviSpacing.s8,
                  runSpacing: KuralviSpacing.s8,
                  children: [
                    ChoiceChip(
                      label: const Text('Single Member'),
                      selected: !_batchMode,
                      onSelected: (_) => setState(() => _batchMode = false),
                    ),
                    ChoiceChip(
                      label: const Text('Batch Grid (Meeting)'),
                      selected: _batchMode,
                      onSelected: (_) => setState(() => _batchMode = true),
                    ),
                  ],
                ),
                const SizedBox(height: KuralviSpacing.s12),
                if (orders.isNotEmpty)
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _selectedOrderId,
                    decoration: const InputDecoration(labelText: 'Order'),
                    items: [
                      for (final o in orders)
                        DropdownMenuItem(
                          value: o.id,
                          child: Text(o.productName),
                        ),
                    ],
                    onChanged: (v) => setState(() => _selectedOrderId = v),
                  ),
                const SizedBox(height: KuralviSpacing.s12),
                Card(
                  color: KuralviColors.primary50,
                  child: Padding(
                    padding: const EdgeInsets.all(KuralviSpacing.s12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Spoken Consent Line:',
                          style: KuralviTypography.caption,
                        ),
                        const SizedBox(height: KuralviSpacing.s4),
                        Text(
                          'நான் ${selectedMember?.displayName ?? "உறுப்பினர்"} '
                          'சார்பாக வேலையைப் பதிவு செய்கிறேன். '
                          'ஒப்புக்கொள்கிறீர்களா?',
                          style: KuralviTypography.body,
                        ),
                        const SizedBox(height: KuralviSpacing.s8),
                        Wrap(
                          spacing: KuralviSpacing.s8,
                          runSpacing: KuralviSpacing.s8,
                          children: [
                            FilledButton.tonalIcon(
                              key: const Key('l13_voice_yes_btn'),
                              onPressed: () {
                                setState(() {
                                  _memberSpokeAm = true;
                                  _errorText = null;
                                });
                                unawaited(
                                  speakUiSummary(
                                    ref,
                                    'ஆம் பதிவு செய்யப்பட்டது',
                                  ),
                                );
                              },
                              icon: const Icon(Icons.record_voice_over_rounded),
                              label: Text(
                                _memberSpokeAm
                                    ? '✓ Member said "ஆம்"'
                                    : 'Say "ஆம்"',
                              ),
                            ),
                          ],
                        ),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _operatorCheckedPresent,
                          onChanged: (v) => setState(
                            () => _operatorCheckedPresent = v ?? false,
                          ),
                          title: Text(
                            'Present & agreed (${profile.name})',
                            style: KuralviTypography.body,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s12),
                if (!_batchMode) ...[
                  if (members.isNotEmpty)
                    DropdownButtonFormField<String>(
                      key: const Key('l13_member_dropdown'),
                      isExpanded: true,
                      initialValue: _selectedMemberId,
                      decoration: const InputDecoration(labelText: 'Member'),
                      items: [
                        for (final m in members)
                          DropdownMenuItem(
                            value: m.id,
                            child: Text(m.displayName),
                          ),
                      ],
                      onChanged: (v) => setState(() => _selectedMemberId = v),
                    ),
                  const SizedBox(height: KuralviSpacing.s12),
                  TextField(
                    key: const Key('l13_units_field'),
                    controller: _unitsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Units completed',
                    ),
                  ),
                  const SizedBox(height: KuralviSpacing.s16),
                  FilledButton(
                    key: const Key('l13_save_btn'),
                    onPressed: () => _saveSingle(members, orders),
                    child: const Text('Save Assisted Progress'),
                  ),
                ] else ...[
                  for (final m in members)
                    () {
                      final ctrl = _batchCtrls.putIfAbsent(
                        m.id,
                        TextEditingController.new,
                      );
                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: KuralviSpacing.s8,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                m.displayName,
                                style: KuralviTypography.body,
                              ),
                            ),
                            SizedBox(
                              width: 96,
                              child: TextField(
                                controller: ctrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Units',
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }(),
                  const SizedBox(height: KuralviSpacing.s12),
                  FilledButton(
                    onPressed: () => _saveBatch(members),
                    child: const Text('Save Batch Grid'),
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
                if (_savedLabel != null) ...[
                  const SizedBox(height: KuralviSpacing.s12),
                  Card(
                    color: KuralviColors.success100,
                    child: Padding(
                      padding: const EdgeInsets.all(KuralviSpacing.s16),
                      child: Text(
                        _savedLabel!,
                        style: KuralviTypography.title.copyWith(
                          color: KuralviColors.success500,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
