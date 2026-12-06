import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart' as dom;
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/agent/tools.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/repositories/role_scoped_repository.dart';
import 'package:kuralvi_mobile/features/member/member_comfort.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

final class _M09Snapshot {
  const _M09Snapshot({
    required this.netPaise,
    required this.myLineId,
    required this.ackedCount,
    required this.totalMembers,
    required this.alreadyAcked,
  });

  final int netPaise;
  final String? myLineId;
  final int ackedCount;
  final int totalMembers;
  final bool alreadyAcked;
}

/// M09 — Member Agree to Payout (`docs/12` M09, `FR-10`).
class M09AgreePayoutScreen extends ConsumerStatefulWidget {
  const M09AgreePayoutScreen({required this.ledgerId, super.key});

  final String? ledgerId;

  @override
  ConsumerState<M09AgreePayoutScreen> createState() =>
      _M09AgreePayoutScreenState();
}

class _M09AgreePayoutScreenState extends ConsumerState<M09AgreePayoutScreen> {
  String? _statusMsg;
  String? _errorMsg;

  Future<_M09Snapshot?> _load() async {
    final lid = widget.ledgerId;
    if (lid == null) return null;
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final linesRes = await ref
        .read(roleScopedRepoProvider)
        .getLedgerLines(
          ActiveViewer(
            profileId: profile.id,
            groupId: profile.groupId,
            role: profile.role,
          ),
          lid,
        );
    final myLines = switch (linesRes) {
      dom.Ok(:final value) => value,
      dom.Err() => const <LedgerLineData>[],
    };
    final netPaise = myLines.fold<int>(0, (s, l) => s + l.amountPaise);
    final myLineId = myLines.where((l) => l.kind == 'earning').firstOrNull?.id;

    final allLines = await db.getLedgerLinesForLedger(lid);
    final memberIds = {
      for (final l in allLines)
        if (l.memberId != null && l.kind == 'earning') l.memberId!,
    };
    final approvals = await db.getApprovalsForLedger(lid);
    final acks = approvals
        .where(
          (a) =>
              a.roleAtApproval == 'member_ack' &&
              a.decision == 'ack' &&
              a.pinVerified,
        )
        .toList();
    final already = acks.any((a) => a.profileId == profile.id);

    return _M09Snapshot(
      netPaise: netPaise,
      myLineId: myLineId,
      ackedCount: acks.length,
      totalMembers: memberIds.length,
      alreadyAcked: already,
    );
  }

  Future<void> _agreeWithPin() async {
    final lid = widget.ledgerId;
    if (lid == null) return;
    final profile = ref.read(activeProfileProvider);
    final pinOk = await showPinRepromptSheet(
      context,
      ref,
      verifyForMemberId: profile.id,
    );
    if (!pinOk || !mounted) return;

    final res = await ref
        .read(agentToolExecutorProvider)
        .recordApprovalTool(
          actor: ToolActor(
            profileId: profile.id,
            groupId: profile.groupId,
            role: profile.role,
            pinVerified: true,
          ),
          input: <String, Object?>{
            'ledger_id': lid,
            'decision': 'ack',
            'pin_verified': true,
          },
        );
    if (!mounted) return;
    setState(() {
      switch (res) {
        case dom.Ok():
          _statusMsg = 'ஒப்புதல் பதிவு செய்யப்பட்டது (Agreed to payout).';
          _errorMsg = null;
          unawaited(speakUiSummary(ref, _statusMsg!));
        case dom.Err(:final error):
          _errorMsg = error.message;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final isTa = ref.watch(localeProvider).languageCode == 'ta';
    ref.watch(dataRevisionProvider);

    return FutureBuilder<_M09Snapshot?>(
      future: _load(),
      builder: (context, snapshot) {
        final snap = snapshot.data;
        final netRupees = snap == null ? 0 : snap.netPaise ~/ 100;

        return KuralviPageScaffold(
          title: l10n.m03AgreePayoutCard,
          spokenSummary: snap == null
              ? l10n.m03AgreePayoutCard
              : speakNumbers(snap.netPaise, locale: isTa ? 'ta' : 'en'),
          body: snap == null
              ? (snapshot.connectionState == ConnectionState.waiting
                    ? const Center(child: CircularProgressIndicator())
                    : const Center(child: Text('No ledger found.')))
              : SingleChildScrollView(
                  padding: kuralviScreenPadding(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_errorMsg != null) ...[
                        Container(
                          padding: const EdgeInsets.all(KuralviSpacing.s12),
                          decoration: BoxDecoration(
                            color: KuralviStatus.of(context).warnContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _errorMsg!,
                            style: memberBody16.copyWith(
                              color: KuralviStatus.of(context).warnText,
                            ),
                          ),
                        ),
                        const SizedBox(height: KuralviSpacing.s8),
                      ],
                      if (_statusMsg != null) ...[
                        Card(
                          color: KuralviColors.success100,
                          child: Padding(
                            padding: const EdgeInsets.all(KuralviSpacing.s12),
                            child: Text(
                              _statusMsg!,
                              style: KuralviTypography.body,
                            ),
                          ),
                        ),
                        const SizedBox(height: KuralviSpacing.s12),
                      ],
                      Card(
                        color: KuralviColors.primary50,
                        child: Padding(
                          padding: const EdgeInsets.all(KuralviSpacing.s20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '₹$netRupees',
                                style: KuralviTypography.moneyLg,
                              ),
                              const SizedBox(height: KuralviSpacing.s8),
                              Text(
                                '${snap.ackedCount} of ${snap.totalMembers} '
                                'members agreed',
                                style: KuralviTypography.body,
                              ),
                              const SizedBox(height: KuralviSpacing.s8),
                              OutlinedButton.icon(
                                onPressed: () => unawaited(
                                  speakUiSummary(
                                    ref,
                                    speakNumbers(
                                      snap.netPaise,
                                      locale: isTa ? 'ta' : 'en',
                                    ),
                                  ),
                                ),
                                icon: const Icon(Icons.volume_up_rounded),
                                label: const Text('Hear again'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: KuralviSpacing.s16),
                      FilledButton(
                        key: const Key('m09_agree_btn'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(double.infinity, 56),
                        ),
                        onPressed: snap.alreadyAcked ? null : _agreeWithPin,
                        child: memberButtonChild(
                          icon: Icons.thumb_up_alt_rounded,
                          label: snap.alreadyAcked
                              ? 'Agreed ✓'
                              : 'சரி, ஒப்புக்கொள்கிறேன் (I agree · PIN)',
                        ),
                      ),
                      const SizedBox(height: KuralviSpacing.s16),
                      if (snap.myLineId != null)
                        OutlinedButton(
                          key: const Key('m09_problem_btn'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 56),
                          ),
                          onPressed: () => context.push(
                            '/m/earnings/${snap.myLineId}/dispute',
                          ),
                          child: memberButtonChild(
                            icon: Icons.help_outline_rounded,
                            label: 'Problem',
                          ),
                        ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
