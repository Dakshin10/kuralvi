import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/consent/consent_service.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// L11 — Member Detail: capacity editor, non-medical availability blocks,
/// consent statuses, leader earnings summary, and leader PIN reset
/// (`docs/13` L11, `docs/16` §3).
class L11MemberDetailScreen extends ConsumerStatefulWidget {
  const L11MemberDetailScreen({required this.memberId, super.key});

  final String memberId;

  @override
  ConsumerState<L11MemberDetailScreen> createState() =>
      _L11MemberDetailScreenState();
}

class _L11MemberDetailScreenState extends ConsumerState<L11MemberDetailScreen> {
  final _rateCtrl = TextEditingController();
  final _skillsCtrl = TextEditingController();
  String _selectedReasonCode = 'family';
  bool _initialized = false;
  String? _statusMsg;

  @override
  void dispose() {
    _rateCtrl.dispose();
    _skillsCtrl.dispose();
    super.dispose();
  }

  Future<
    ({
      MemberData? member,
      List<AvailabilityData> availabilities,
      bool coreConsent,
      bool cloudConsent,
      int totalUnitsDone,
      int estEarningsPaise,
    })
  >
  _load() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final member = await db.getMemberById(widget.memberId);
    if (member == null || member.groupId != profile.groupId) {
      return (
        member: null,
        availabilities: const <AvailabilityData>[],
        coreConsent: false,
        cloudConsent: false,
        totalUnitsDone: 0,
        estEarningsPaise: 0,
      );
    }

    if (!_initialized) {
      _initialized = true;
      _rateCtrl.text = '${member.dailyRateUnits}';
      _skillsCtrl.text = member.skillsJson;
    }

    final avail = await db.getAvailabilitiesForMember(member.id);
    final consentSvc = ref.read(consentServiceProvider);
    final coreOk = await consentSvc.hasActiveConsent(
      memberId: member.id,
      purpose: ConsentPurpose.coreRecords,
    );
    final cloudOk = await consentSvc.hasActiveConsent(
      memberId: member.id,
      purpose: ConsentPurpose.cloudAi,
    );

    final orders = await db.getOrdersForGroup(profile.groupId);
    var totalUnits = 0;
    var estPaise = 0;
    for (final o in orders) {
      final prog = await db.getProgressEntriesForOrder(o.id);
      final units = prog
          .where((p) => p.memberId == member.id)
          .fold<int>(0, (s, p) => s + p.units);
      totalUnits += units;
      estPaise += units * (o.ratePaisePerUnit ?? 7000);
    }

    return (
      member: member,
      availabilities: avail,
      coreConsent: coreOk,
      cloudConsent: cloudOk,
      totalUnitsDone: totalUnits,
      estEarningsPaise: estPaise,
    );
  }

  Future<void> _saveCapacity(MemberData member) async {
    final profile = ref.read(activeProfileProvider);
    final rate = int.tryParse(_rateCtrl.text.trim());
    if (rate == null || rate < 0) return;
    await ref
        .read(opWriterProvider)
        .updateMemberProfile(
          actorProfileId: profile.id,
          groupId: profile.groupId,
          memberId: member.id,
          dailyRateUnits: rate,
          skillsJson: _skillsCtrl.text.trim(),
        );
    if (!mounted) return;
    setState(() => _statusMsg = 'Updated capacity: $rate/day.');
  }

  Future<void> _addAvailabilityBlock(MemberData member) async {
    final profile = ref.read(activeProfileProvider);
    final now = ref.read(nowProvider)().toUtc();
    final from = now.toIso8601String().split('T').first;
    final to = now
        .add(const Duration(days: 2))
        .toIso8601String()
        .split('T')
        .first;
    await ref
        .read(opWriterProvider)
        .createAvailability(
          actorProfileId: profile.id,
          groupId: profile.groupId,
          memberId: member.id,
          dateFrom: from,
          dateTo: to,
          reasonCode: _selectedReasonCode,
        );
    if (!mounted) return;
    setState(() => _statusMsg = 'Blocked $from..$to ($_selectedReasonCode).');
  }

  Future<void> _resetMemberPin(MemberData member) async {
    final profile = ref.read(activeProfileProvider);
    final leaderOk = await showPinRepromptSheet(
      context,
      ref,
      verifyForMemberId: profile.id,
    );
    if (!leaderOk || !mounted) return;

    final newPin = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(KuralviSpacing.s20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'New 4-digit PIN for ${member.displayName}',
                style: KuralviTypography.title,
              ),
              const SizedBox(height: KuralviSpacing.s12),
              PinPad(onCompleted: (pin) => Navigator.of(ctx).pop(pin)),
            ],
          ),
        ),
      ),
    );
    if (newPin == null || !mounted) return;

    await ref
        .read(pinAuthServiceProvider)
        .resetMemberPin(
          leaderId: profile.id,
          targetMemberId: member.id,
          newPin: newPin,
        );
    if (!mounted) return;
    setState(() => _statusMsg = 'PIN reset for ${member.displayName}.');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    ref.watch(dataRevisionProvider);

    return FutureBuilder(
      future: _load(),
      builder: (context, snapshot) {
        final data = snapshot.data;
        final m = data?.member;

        return KuralviPageScaffold(
          title: m?.displayName ?? l10n.l11Title,
          spokenSummary: m == null
              ? l10n.l11Title
              : '${m.displayName}, capacity ${m.dailyRateUnits} per day',
          body: ListView(
            padding: kuralviScreenPadding(context),
            children: [
              if (m == null)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(KuralviSpacing.s16),
                    child: Text(
                      'Member not found.',
                      style: KuralviTypography.body,
                    ),
                  ),
                )
              else ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(KuralviSpacing.s16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.displayName, style: KuralviTypography.headline),
                        Text(
                          '${m.role} · ${m.phoneE164}',
                          style: KuralviTypography.caption,
                        ),
                        const SizedBox(height: KuralviSpacing.s8),
                        Text(
                          'Completed: ${data!.totalUnitsDone} units · '
                          'Est. Earnings: ₹${data.estEarningsPaise ~/ 100}',
                          style: KuralviTypography.body,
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
                          'Capacity per product',
                          style: KuralviTypography.title,
                        ),
                        const SizedBox(height: KuralviSpacing.s8),
                        TextField(
                          controller: _rateCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Daily units capacity',
                          ),
                        ),
                        const SizedBox(height: KuralviSpacing.s8),
                        TextField(
                          controller: _skillsCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Skills JSON',
                          ),
                        ),
                        const SizedBox(height: KuralviSpacing.s8),
                        FilledButton.tonal(
                          onPressed: () => _saveCapacity(m),
                          child: const Text('Save Capacity'),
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
                          'Availability (reason codes only)',
                          style: KuralviTypography.title,
                        ),
                        const SizedBox(height: KuralviSpacing.s8),
                        Wrap(
                          spacing: KuralviSpacing.s8,
                          runSpacing: KuralviSpacing.s8,
                          children: [
                            for (final code in const [
                              'family',
                              'festival',
                              'farm',
                              'personal',
                            ])
                              ChoiceChip(
                                label: Text(code),
                                selected: _selectedReasonCode == code,
                                onSelected: (_) =>
                                    setState(() => _selectedReasonCode = code),
                              ),
                          ],
                        ),
                        const SizedBox(height: KuralviSpacing.s8),
                        OutlinedButton(
                          onPressed: () => _addAvailabilityBlock(m),
                          child: const Text('Block 3 days'),
                        ),
                        for (final a in data.availabilities)
                          Text(
                            '• ${a.dateFrom}..${a.dateTo} (${a.reasonCode})',
                            style: KuralviTypography.caption,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s12),
                Card(
                  child: ListTile(
                    title: const Text('Consents (DPDP)'),
                    subtitle: Text(
                      'core_records: '
                      '${data.coreConsent ? "Granted" : "None"} · '
                      'cloud_ai: ${data.cloudConsent ? "Granted" : "Off"}',
                    ),
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s12),
                OutlinedButton.icon(
                  onPressed: () => _resetMemberPin(m),
                  icon: const Icon(Icons.lock_reset_rounded),
                  label: const Text('Reset Member PIN'),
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
            ],
          ),
        );
      },
    );
  }
}
