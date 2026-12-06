import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/agent/proposals.dart' as prop;
import 'package:kuralvi_mobile/core/agent/tools.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// L07 — Delay & Reassignment (`docs/13` L07, `docs/10` F4, `FR-05`, `FR-06`).
/// No blame language; shows non-medical reason code if member chose to share.
class L07DelayReassignmentScreen extends ConsumerStatefulWidget {
  const L07DelayReassignmentScreen({required this.orderId, super.key});

  final String orderId;

  @override
  ConsumerState<L07DelayReassignmentScreen> createState() =>
      _L07DelayReassignmentScreenState();
}

class _L07DelayReassignmentScreenState
    extends ConsumerState<L07DelayReassignmentScreen> {
  String? _statusMsg;
  String? _sandboxExtensionMsg;

  Future<
    ({
      OrderData? order,
      List<DelayAlertData> openAlerts,
      prop.ReassignmentProposalRecord? pendingReassign,
      Map<String, String> memberNames,
      Map<String, String> memberReasonCodes,
    })
  >
  _load() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final order = await db.getOrderById(widget.orderId);
    if (order == null || order.groupId != profile.groupId) {
      return (
        order: null,
        openAlerts: const <DelayAlertData>[],
        pendingReassign: null,
        memberNames: const <String, String>{},
        memberReasonCodes: const <String, String>{},
      );
    }

    final members = await db.getMembersForGroup(profile.groupId);
    final memberNames = {for (final m in members) m.id: m.displayName};
    final avail = await db.getAvailabilitiesForGroup(profile.groupId);
    final reasonCodes = {for (final a in avail) a.memberId: a.reasonCode};

    final alerts = (await db.getDelayAlertsForOrder(
      order.id,
    )).where((a) => a.status == 'open').toList();

    var props = await db.getProposalsForOrder(order.id);
    var pending = props
        .where(
          (p) =>
              p.status == prop.ProposalStatus.pending.name &&
              p.kind == prop.ProposalKind.reassignment.name,
        )
        .map(prop.proposalFromRow)
        .whereType<prop.ReassignmentProposalRecord>()
        .firstOrNull;

    if (pending == null && alerts.isNotEmpty) {
      await ref
          .read(orderMonitorProvider)
          .onProgressSaved(groupId: profile.groupId, orderId: order.id);
      props = await db.getProposalsForOrder(order.id);
      pending = props
          .where(
            (p) =>
                p.status == prop.ProposalStatus.pending.name &&
                p.kind == prop.ProposalKind.reassignment.name,
          )
          .map(prop.proposalFromRow)
          .whereType<prop.ReassignmentProposalRecord>()
          .firstOrNull;
    }

    return (
      order: order,
      openAlerts: alerts,
      pendingReassign: pending,
      memberNames: memberNames,
      memberReasonCodes: reasonCodes,
    );
  }

  Future<void> _approveProposal(prop.ReassignmentProposalRecord rec) async {
    final profile = ref.read(activeProfileProvider);
    final pinOk = await showPinRepromptSheet(
      context,
      ref,
      verifyForMemberId: profile.id,
    );
    if (!pinOk || !mounted) return;

    final res = await ref
        .read(approvalGateProvider)
        .approve(
          proposalId: rec.id,
          approverProfileId: profile.id,
          approverRole: profile.role,
          pinVerified: true,
        );
    if (!mounted) return;
    switch (res) {
      case Ok(:final value):
        final ver = value.appliedAllocationVersion ?? 2;
        final msg = 'Reassignment approved (allocation v$ver).';
        unawaited(speakUiSummary(ref, msg));
        setState(() => _statusMsg = msg);
      case Err(:final error):
        setState(() => _statusMsg = error.message);
    }
  }

  Future<void> _editAndApproveProposal(
    prop.ReassignmentProposalRecord rec,
  ) async {
    final moves = rec.payload.reassignment.moves;
    if (moves.isEmpty) return;
    var adjustedUnits = moves.first.units;
    final confirmed = await showModalBottomSheet<int>(
      context: context,
      useRootNavigator: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(KuralviSpacing.radiusSheet),
        ),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (innerCtx, setModalState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(KuralviSpacing.s20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Edit first move units',
                  style: KuralviTypography.title,
                ),
                const SizedBox(height: KuralviSpacing.s12),
                Wrap(
                  spacing: KuralviSpacing.s12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    IconButton.filledTonal(
                      onPressed: adjustedUnits > 1
                          ? () => setModalState(() => adjustedUnits -= 1)
                          : null,
                      icon: const Icon(Icons.remove_rounded),
                    ),
                    Text('$adjustedUnits', style: KuralviTypography.moneyLg),
                    IconButton.filledTonal(
                      onPressed: () => setModalState(() => adjustedUnits += 1),
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: KuralviSpacing.s16),
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(adjustedUnits),
                  child: const Text('Save Edited Proposal'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (confirmed == null || !mounted) return;

    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final writer = ref.read(opWriterProvider);
    await writer.updateProposalState(
      profileId: profile.id,
      groupId: profile.groupId,
      proposalId: rec.id,
      newStatus: prop.ProposalStatus.superseded.name,
      actorKind: 'human',
      action: 'edit_reassignment_proposal',
    );
    final delta = confirmed - moves.first.units;
    final updatedNewAlloc = Map<String, int>.from(
      rec.payload.reassignment.newAllocations,
    );
    final first = moves.first;
    updatedNewAlloc[first.fromMemberId] = math.max(
      0,
      (updatedNewAlloc[first.fromMemberId] ?? 0) - delta,
    );
    updatedNewAlloc[first.toMemberId] =
        (updatedNewAlloc[first.toMemberId] ?? 0) + delta;

    final fp = await prop.computeOrderProposalFingerprint(
      db: db,
      orderId: rec.orderId,
    );
    final editedPayload = prop.ReassignmentProposalPayload(
      reassignment: ReassignmentProposal(
        deficit: rec.payload.reassignment.deficit,
        movedTotal: rec.payload.reassignment.movedTotal + delta,
        unassignedDeficit: rec.payload.reassignment.unassignedDeficit,
        partial: rec.payload.reassignment.partial,
        suggestBuyerExtension: rec.payload.reassignment.suggestBuyerExtension,
        moves: [
          ReassignMove(
            fromMemberId: first.fromMemberId,
            toMemberId: first.toMemberId,
            units: confirmed,
          ),
          ...moves.skip(1),
        ],
        newAllocations: updatedNewAlloc,
      ),
      fingerprint: fp,
      reasonsEn: ['Edited move by leader ($confirmed units)'],
      reasonsTa: ['தலைவி மாற்றிய நகர்வு ($confirmed அலகுகள்)'],
    );
    await writer.createProposal(
      profileId: profile.id,
      groupId: profile.groupId,
      orderId: rec.orderId,
      kind: prop.ProposalKind.reassignment.name,
      payloadJson: jsonEncode(editedPayload.toJson()),
      reasonsJson: jsonEncode(editedPayload.reasonsEn),
      expiresAtMs: ref
          .read(nowProvider)()
          .toUtc()
          .add(prop.ApprovalGate.reassignmentExpiry)
          .millisecondsSinceEpoch,
      actorKind: 'human',
    );
    if (!mounted) return;
    setState(
      () => _statusMsg = 'Updated reassignment proposal ready to approve.',
    );
  }

  Future<void> _askBuyerExtension(String orderId) async {
    final profile = ref.read(activeProfileProvider);
    final res = await ref
        .read(agentToolExecutorProvider)
        .draftBuyerExtensionTool(
          actor: ToolActor(
            profileId: profile.id,
            groupId: profile.groupId,
            role: profile.role,
            pinVerified: true,
          ),
          input: <String, Object?>{
            'order_id': orderId,
            'days': 3,
            'reason': 'Keep quality consistent across the group',
          },
        );
    if (!mounted) return;
    switch (res) {
      case Ok(:final value):
        unawaited(speakUiSummary(ref, value.spokenTa));
        setState(() => _sandboxExtensionMsg = value.data.messageEn);
      case Err(:final error):
        setState(() => _statusMsg = error.message);
    }
  }

  Future<void> _notNow(
    prop.ReassignmentProposalRecord rec,
    List<DelayAlertData> alerts,
  ) async {
    final profile = ref.read(activeProfileProvider);
    final writer = ref.read(opWriterProvider);
    await writer.updateProposalState(
      profileId: profile.id,
      groupId: profile.groupId,
      proposalId: rec.id,
      newStatus: prop.ProposalStatus.rejected.name,
      actorKind: 'human',
      action: 'snooze_reassignment_1_day',
    );
    for (final a in alerts) {
      await writer.resolveDelayAlert(
        profileId: profile.id,
        groupId: profile.groupId,
        alertId: a.id,
        newStatus: 'snoozed',
      );
    }
    if (!mounted) return;
    setState(() => _statusMsg = 'Snoozed for 1 day (logged).');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    ref.watch(dataRevisionProvider);

    return FutureBuilder(
      future: _load(),
      builder: (context, snapshot) {
        final data = snapshot.data;
        final order = data?.order;
        final pending = data?.pendingReassign;
        final alerts = data?.openAlerts ?? const <DelayAlertData>[];

        return KuralviPageScaffold(
          title: l10n.l07Title,
          spokenSummary: pending?.reasonsTa.join('. ') ?? l10n.l07Title,
          body: ListView(
            padding: kuralviScreenPadding(context),
            children: [
              if (order == null)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(KuralviSpacing.s16),
                    child: Text(
                      'Order not found.',
                      style: KuralviTypography.body,
                    ),
                  ),
                )
              else ...[
                for (final a in alerts)
                  Card(
                    color: KuralviColors.warning100,
                    child: Padding(
                      padding: const EdgeInsets.all(KuralviSpacing.s12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${data!.memberNames[a.memberId] ?? "Member"} · '
                            'Forecast ${a.forecastFinish} '
                            '(+${a.daysLate} days)',
                            style: KuralviTypography.title,
                          ),
                          if (a.memberId != null &&
                              data.memberReasonCodes[a.memberId!] != null)
                            Text(
                              'Shared reason code: '
                              '${data.memberReasonCodes[a.memberId!]}',
                              style: KuralviTypography.caption,
                            ),
                        ],
                      ),
                    ),
                  ),
                if (pending != null) ...[
                  const SizedBox(height: KuralviSpacing.s12),
                  ProposalCard(
                    kind: ProposalKind.reassignment,
                    reason: [
                      for (final m in pending.payload.reassignment.moves)
                        () {
                          final fromName =
                              data!.memberNames[m.fromMemberId] ??
                              m.fromMemberId;
                          final toName =
                              data.memberNames[m.toMemberId] ?? m.toMemberId;
                          return 'Move ${m.units} bags: $fromName → $toName';
                        }(),
                    ].join('\n'),
                    impactLine: pending.reasonsEn.isNotEmpty
                        ? pending.reasonsEn.first
                        : 'Restores on-time finish ✓',
                    onApprove: () => _approveProposal(pending),
                    onEdit: () => _editAndApproveProposal(pending),
                    onNotNow: () => _notNow(pending, alerts),
                  ),
                ] else
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(KuralviSpacing.s16),
                      child: Text(
                        'No pending reassignment proposal on this order.',
                        style: KuralviTypography.body,
                      ),
                    ),
                  ),
                const SizedBox(height: KuralviSpacing.s12),
                Wrap(
                  spacing: KuralviSpacing.s8,
                  runSpacing: KuralviSpacing.s8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _askBuyerExtension(order.id),
                      icon: const Icon(Icons.event_repeat_rounded),
                      label: const Text('Ask buyer +3 days'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final profile = ref.read(activeProfileProvider);
                        await ref
                            .read(orderMonitorProvider)
                            .onProgressSaved(
                              groupId: profile.groupId,
                              orderId: order.id,
                            );
                        setState(() {});
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Re-check Forecast'),
                    ),
                  ],
                ),
              ],
              if (_sandboxExtensionMsg != null) ...[
                const SizedBox(height: KuralviSpacing.s12),
                Card(
                  color: KuralviColors.info100,
                  child: Padding(
                    padding: const EdgeInsets.all(KuralviSpacing.s12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SandboxBadge(),
                        const SizedBox(height: KuralviSpacing.s4),
                        Text(
                          _sandboxExtensionMsg!,
                          style: KuralviTypography.body,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (_statusMsg != null) ...[
                const SizedBox(height: KuralviSpacing.s12),
                Text(
                  _statusMsg!,
                  style: KuralviTypography.body.copyWith(
                    color: KuralviColors.success500,
                    fontWeight: FontWeight.w700,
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
