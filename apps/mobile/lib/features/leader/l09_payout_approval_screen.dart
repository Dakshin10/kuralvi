import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart' as dom;
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/agent/tools.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

final class _L09Snapshot {
  const _L09Snapshot({
    required this.ledger,
    required this.quorum,
    required this.leaderName,
    required this.approverName,
    required this.batch,
    required this.txns,
    required this.memberNames,
  });

  final LedgerData ledger;
  final dom.QuorumResult quorum;
  final String? leaderName;
  final String? approverName;
  final PayoutBatchData? batch;
  final List<PayoutTxnData> txns;
  final Map<String, String> memberNames;
}

/// L09 — Group Payout Approval & Simulated Release (`docs/13` L09, `docs/10` F6, `FR-10`).
class L09PayoutApprovalScreen extends ConsumerStatefulWidget {
  const L09PayoutApprovalScreen({required this.orderId, super.key});

  final String orderId;

  @override
  ConsumerState<L09PayoutApprovalScreen> createState() =>
      _L09PayoutApprovalScreenState();
}

class _L09PayoutApprovalScreenState
    extends ConsumerState<L09PayoutApprovalScreen> {
  String? _statusMsg;
  String? _errorMsg;
  bool _busy = false;

  Future<_L09Snapshot?> _load() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final ledger = await db.getLedgerForOrder(widget.orderId);
    if (ledger == null || ledger.groupId != profile.groupId) return null;

    final members = await db.getMembersForGroup(profile.groupId);
    final names = {for (final m in members) m.id: m.displayName};
    final lines = await db.getLedgerLinesForLedger(ledger.id);
    final disputes = await db.getDisputesForLedgerLines(
      lines.map((l) => l.id).toList(),
    );
    final approvals = await db.getApprovalsForLedger(ledger.id);

    final leaderApr = approvals
        .where(
          (a) =>
              a.roleAtApproval == dom.Role.leader.name &&
              a.decision == 'approve' &&
              a.pinVerified,
        )
        .firstOrNull;
    final secondApr = approvals
        .where(
          (a) =>
              a.roleAtApproval == dom.Role.approver.name &&
              a.profileId != leaderApr?.profileId &&
              a.decision == 'approve' &&
              a.pinVerified,
        )
        .firstOrNull;
    final memberIds = {
      for (final l in lines)
        if (l.memberId != null && l.kind == 'earning') l.memberId!,
    };
    final ackedIds = [
      for (final a in approvals)
        if (a.roleAtApproval == 'member_ack' &&
            a.decision == 'ack' &&
            a.pinVerified)
          a.profileId,
    ];
    final openDisputes = disputes.where((d) => d.status == 'open').toList();
    final nowMs = ref.read(nowProvider)().toUtc().millisecondsSinceEpoch;
    final windowClosed =
        ledger.disputeWindowEndsAt == null ||
        nowMs >= ledger.disputeWindowEndsAt!;

    final quorum = dom.checkQuorum(
      ledgerVerified: ledger.verified,
      openDisputes: openDisputes.length,
      disputeWindowClosed: windowClosed,
      leaderId: leaderApr?.profileId ?? '',
      leaderApproved: leaderApr != null,
      secondApproverId: secondApr?.profileId,
      secondApproverApproved: secondApr != null,
      membersWithLines: memberIds.length,
      ackedMemberIds: ackedIds,
      disputingMemberIds: openDisputes.map((d) => d.raisedByMemberId).toList(),
    );

    final batch = await db.getPayoutBatchForLedger(ledger.id);
    final txns = batch == null
        ? const <PayoutTxnData>[]
        : await db.getPayoutTxnsForBatch(batch.id);

    return _L09Snapshot(
      ledger: ledger,
      quorum: quorum,
      leaderName: leaderApr == null ? null : names[leaderApr.profileId],
      approverName: secondApr == null ? null : names[secondApr.profileId],
      batch: batch,
      txns: txns,
      memberNames: names,
    );
  }

  Future<void> _recordDecision(
    LedgerData ledger, {
    required bool approve,
  }) async {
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
            'ledger_id': ledger.id,
            'decision': approve ? 'approve' : 'reject',
            'pin_verified': true,
          },
        );
    if (!mounted) return;
    setState(() {
      switch (res) {
        case dom.Ok(:final value):
          _statusMsg = value.spokenEn;
          _errorMsg = null;
          unawaited(speakUiSummary(ref, value.spokenTa));
        case dom.Err(:final error):
          _errorMsg = error.message;
      }
    });
  }

  Future<void> _releasePayout(_L09Snapshot snap) async {
    final online = ref.read(onlineConnectivityProvider);
    if (!online) {
      unawaited(speakUiSummary(ref, 'Connect to release payout'));
      setState(() => _errorMsg = 'Connect to release');
      return;
    }
    if (!snap.quorum.allowed) {
      final msg = 'Release blocked: ${snap.quorum.missing.join(', ')}';
      unawaited(speakUiSummary(ref, msg));
      setState(() => _errorMsg = msg);
      return;
    }

    final gateway = ref.read(ledgerPayoutGatewayProvider);
    if (gateway == null) {
      setState(
        () => _errorMsg =
            'Server payout gateway unavailable — connect to release.',
      );
      return;
    }

    final profile = ref.read(activeProfileProvider);
    final pinOk = await showPinRepromptSheet(
      context,
      ref,
      verifyForMemberId: profile.id,
    );
    if (!pinOk || !mounted) return;

    setState(() {
      _busy = true;
      _errorMsg = null;
    });
    try {
      final batch = await gateway.releasePayout(
        snap.ledger.id,
        idempotencyKey: '${snap.ledger.id}:${snap.ledger.ruleVersion}',
      );
      await ref
          .read(opWriterProvider)
          .saveSimulatedPayoutBatch(
            profileId: profile.id,
            groupId: profile.groupId,
            batchId: batch.batchId,
            ledgerId: batch.ledgerId,
            status: batch.status,
            provider: batch.provider,
            idempotencyKey: batch.idempotencyKey,
            txns: [
              for (final t in batch.txns)
                (
                  id: t.id,
                  memberId: t.memberId,
                  amountPaise: t.amountPaise,
                  status: t.status,
                  providerRef: t.providerRef,
                  attempts: t.attempts,
                  lastError: t.lastError,
                ),
            ],
          );
      if (!mounted) return;
      const msg = 'Simulated payout released — no real money moved.';
      unawaited(speakUiSummary(ref, msg));
      setState(() {
        _busy = false;
        _statusMsg = msg;
      });
    } on ApiError catch (e) {
      if (!mounted) return;
      unawaited(speakUiSummary(ref, e.message));
      setState(() {
        _busy = false;
        _errorMsg = '${e.code}: ${e.message}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    final online = ref.watch(onlineConnectivityProvider);
    ref.watch(dataRevisionProvider);
    final isApprover = profile.role == dom.Role.approver;

    return FutureBuilder<_L09Snapshot?>(
      future: _load(),
      builder: (context, snapshot) {
        final snap = snapshot.data;
        final totalRupees = snap == null ? 0 : snap.ledger.totalNetPaise ~/ 100;
        final canRelease =
            snap != null &&
            online &&
            snap.quorum.allowed &&
            snap.batch == null &&
            !_busy;

        return KuralviPageScaffold(
          title: 'L09 · ${l10n.quorumTitle} (₹$totalRupees)',
          spokenSummary: snap == null
              ? l10n.quorumTitle
              : isApprover
              ? 'Approver mode: Approve or Reject ₹$totalRupees'
              : (snap.quorum.allowed
                    ? 'All quorum checks passed for ₹$totalRupees'
                    : 'Waiting: ${snap.quorum.missing.join(', ')}'),
          body: snap == null
              ? const Center(child: Text('No ledger found for this order.'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(KuralviSpacing.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_errorMsg != null) ...[
                        Card(
                          color: KuralviColors.danger100,
                          child: Padding(
                            padding: const EdgeInsets.all(KuralviSpacing.s12),
                            child: Text(
                              _errorMsg!,
                              style: KuralviTypography.body.copyWith(
                                color: KuralviColors.danger500,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: KuralviSpacing.s12),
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
                      if (isApprover) ...[
                        Card(
                          color: KuralviColors.primary50,
                          child: Padding(
                            padding: const EdgeInsets.all(KuralviSpacing.s16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Approver Mode (Second Approver)',
                                  style: KuralviTypography.title,
                                ),
                                const SizedBox(height: KuralviSpacing.s8),
                                Wrap(
                                  spacing: KuralviSpacing.s8,
                                  children: [
                                    FilledButton(
                                      key: const Key(
                                        'l09_approver_approve_btn',
                                      ),
                                      onPressed: () => _recordDecision(
                                        snap.ledger,
                                        approve: true,
                                      ),
                                      child: const Text('Approve (PIN)'),
                                    ),
                                    OutlinedButton(
                                      key: const Key('l09_approver_reject_btn'),
                                      onPressed: () => _recordDecision(
                                        snap.ledger,
                                        approve: false,
                                      ),
                                      child: const Text('Reject (PIN)'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: KuralviSpacing.s12),
                      ],
                      QuorumChecklist(
                        primaryLabel: 'Release Payout (SIMULATED UPI)',
                        items: [
                          QuorumItem(
                            label: 'Ledger checked (phone = server)',
                            actor: snap.ledger.verified
                                ? 'Verified'
                                : 'Syncing',
                            completed: snap.ledger.verified,
                          ),
                          QuorumItem(
                            label: 'No open disputes',
                            actor: snap.quorum.missing.contains('open_disputes')
                                ? 'Open'
                                : 'Clear',
                            completed: !snap.quorum.missing.contains(
                              'open_disputes',
                            ),
                          ),
                          QuorumItem(
                            label: 'Dispute window closed',
                            actor:
                                snap.quorum.missing.contains(
                                  'dispute_window_open',
                                )
                                ? 'Open'
                                : 'Closed',
                            completed: !snap.quorum.missing.contains(
                              'dispute_window_open',
                            ),
                          ),
                          QuorumItem(
                            label: 'Leader approved (PIN)',
                            actor: snap.leaderName ?? 'Pending',
                            completed: !snap.quorum.missing.contains(
                              'leader_approval',
                            ),
                          ),
                          QuorumItem(
                            label: '2nd Approver (PIN)',
                            actor: snap.approverName ?? 'Pending',
                            completed: !snap.quorum.missing.contains(
                              'second_approver',
                            ),
                          ),
                          QuorumItem(
                            label: 'Members agreed',
                            actor:
                                '${snap.quorum.effectiveAcks}/'
                                '${snap.quorum.requiredAcks}',
                            completed: !snap.quorum.missing.contains(
                              'member_acks',
                            ),
                          ),
                        ],
                        onPrimaryPressed: canRelease
                            ? () => _releasePayout(snap)
                            : null,
                        disabledReason: !online
                            ? 'Connect to release'
                            : (snap.quorum.missing.isNotEmpty
                                  ? 'Missing: ${snap.quorum.missing.join(', ')}'
                                  : null),
                      ),
                      const SizedBox(height: KuralviSpacing.s12),
                      if (!isApprover && snap.leaderName == null) ...[
                        OutlinedButton.icon(
                          key: const Key('l09_leader_approve_btn'),
                          onPressed: () =>
                              _recordDecision(snap.ledger, approve: true),
                          icon: const Icon(Icons.verified_user_outlined),
                          label: const Text('Leader Approve (PIN)'),
                        ),
                        const SizedBox(height: KuralviSpacing.s12),
                      ],
                      const Card(
                        color: KuralviColors.info100,
                        child: Padding(
                          padding: EdgeInsets.all(KuralviSpacing.s12),
                          child: Row(
                            children: [
                              SandboxBadge(),
                              SizedBox(width: KuralviSpacing.s8),
                              Expanded(
                                child: Text(
                                  'SIMULATED UPI — no real money moved.',
                                  style: KuralviTypography.body,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (!online) ...[
                        const SizedBox(height: KuralviSpacing.s8),
                        const Text(
                          'Connect to release (money release is online-only).',
                          style: KuralviTypography.body,
                        ),
                      ],
                      if (snap.batch != null) ...[
                        const SizedBox(height: KuralviSpacing.s16),
                        Text(
                          'Payout Batch ${snap.batch!.id} · '
                          '${snap.batch!.status} (${snap.batch!.provider})',
                          style: KuralviTypography.title,
                        ),
                        const SizedBox(height: KuralviSpacing.s8),
                        for (final t in snap.txns)
                          Card(
                            child: ListTile(
                              title: Text(
                                snap.memberNames[t.memberId] ?? t.memberId,
                              ),
                              subtitle: Text(
                                'Ref: ${t.providerRef ?? "-"} · ${t.status}',
                              ),
                              trailing: Text(
                                '₹${t.amountPaise ~/ 100}',
                                style: KuralviTypography.title,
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
