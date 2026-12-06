import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart' as dom;
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/agent/tools.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

final class _L08Snapshot {
  const _L08Snapshot({
    required this.order,
    required this.ledger,
    required this.lines,
    required this.disputes,
    required this.memberNames,
    required this.paceFlaggedMembers,
  });

  final OrderData order;
  final LedgerData? ledger;
  final List<LedgerLineData> lines;
  final List<DisputeData> disputes;
  final Map<String, String> memberNames;
  final Set<String> paceFlaggedMembers;
}

/// L08 — Ledger Review & Disputes (`docs/13` L08, `docs/10` F5, `FR-07`, `FR-09`).
class L08LedgerDisputesScreen extends ConsumerStatefulWidget {
  const L08LedgerDisputesScreen({required this.orderId, super.key});

  final String orderId;

  @override
  ConsumerState<L08LedgerDisputesScreen> createState() =>
      _L08LedgerDisputesScreenState();
}

class _L08LedgerDisputesScreenState
    extends ConsumerState<L08LedgerDisputesScreen> {
  String? _statusMsg;
  String? _errorMsg;
  bool _busy = false;

  Future<_L08Snapshot?> _load() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final order = await db.getOrderById(widget.orderId);
    if (order == null || order.groupId != profile.groupId) return null;

    final members = await db.getMembersForGroup(profile.groupId);
    final names = {for (final m in members) m.id: m.displayName};
    final rates = {for (final m in members) m.id: m.dailyRateUnits};

    final allocs = await db.getAllocationLinesForOrder(order.id);
    final allocMap = <String, int>{};
    if (allocs.isNotEmpty) {
      final maxVer = allocs
          .map((a) => a.allocationVersion)
          .reduce((a, b) => a > b ? a : b);
      for (final a in allocs) {
        if (a.allocationVersion == maxVer) {
          allocMap[a.memberId] = a.units;
        }
      }
    }

    final progress = await db.getProgressEntriesForOrder(order.id);
    final cumByMember = <String, int>{};
    final flagged = <String>{};
    for (final p in progress) {
      final cum = (cumByMember[p.memberId] ?? 0) + p.units;
      cumByMember[p.memberId] = cum;
      if (AgentToolExecutor.isPaceAnomaly(
        entryUnits: p.units,
        memberDailyRate: rates[p.memberId] ?? 2,
        allocatedUnits: allocMap[p.memberId] ?? 0,
        cumulativeUnits: cum,
      )) {
        flagged.add(p.memberId);
      }
    }

    final ledger = await db.getLedgerForOrder(order.id);
    final lines = ledger == null
        ? const <LedgerLineData>[]
        : await db.getLedgerLinesForLedger(ledger.id);
    final disputes =
        List<DisputeData>.of(
          await db.getDisputesForLedgerLines(lines.map((l) => l.id).toList()),
        )..sort((a, b) {
          if (a.status == 'open' && b.status != 'open') return -1;
          if (a.status != 'open' && b.status == 'open') return 1;
          return b.createdAt.compareTo(a.createdAt);
        });

    return _L08Snapshot(
      order: order,
      ledger: ledger,
      lines: lines,
      disputes: disputes,
      memberNames: names,
      paceFlaggedMembers: flagged,
    );
  }

  Future<void> _computeOnDevice() async {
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
    final res = await ref
        .read(agentToolExecutorProvider)
        .computeLedgerTool(
          actor: ToolActor(
            profileId: profile.id,
            groupId: profile.groupId,
            role: profile.role,
            pinVerified: true,
          ),
          input: <String, Object?>{'order_id': widget.orderId},
        );
    if (!mounted) return;
    setState(() {
      _busy = false;
      switch (res) {
        case dom.Ok(:final value):
          _statusMsg = value.spokenEn;
          unawaited(speakUiSummary(ref, value.spokenTa));
        case dom.Err(:final error):
          _errorMsg = error.message;
      }
    });
  }

  Future<void> _publishLedger(LedgerData ledger) async {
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
    final res = await ref
        .read(agentToolExecutorProvider)
        .publishLedgerTool(
          actor: ToolActor(
            profileId: profile.id,
            groupId: profile.groupId,
            role: profile.role,
            pinVerified: true,
          ),
          input: <String, Object?>{'ledger_id': ledger.id},
        );
    if (!mounted) return;
    setState(() {
      _busy = false;
      switch (res) {
        case dom.Ok(:final value):
          _statusMsg = value.spokenEn;
          unawaited(speakUiSummary(ref, value.spokenTa));
        case dom.Err(:final error):
          _errorMsg = error.message;
      }
    });
  }

  Future<void> _verifyWithServer(LedgerData ledger) async {
    final gateway = ref.read(ledgerPayoutGatewayProvider);
    final online = ref.read(onlineConnectivityProvider);
    if (!online || gateway == null) {
      setState(
        () => _errorMsg =
            'Offline — waiting for phones/server sync to verify hashes.',
      );
      return;
    }
    setState(() {
      _busy = true;
      _errorMsg = null;
    });
    try {
      final profile = ref.read(activeProfileProvider);
      final verified = await gateway.verifyLedger(
        ledger.id,
        idempotencyKey: 'verify_${ledger.id}_${ledger.version}',
      );
      await ref
          .read(opWriterProvider)
          .markLedgerVerifiedFromServer(
            profileId: profile.id,
            groupId: profile.groupId,
            ledgerId: ledger.id,
            serverResultHash: verified.serverResultHash,
            verified: verified.verified,
          );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _statusMsg = verified.verified
            ? 'Phone = Server ✓ (${verified.serverResultHash.substring(0, 8)})'
            : 'Recheck needed — server hash mismatch';
      });
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _errorMsg = '${e.code}: ${e.message}';
      });
    }
  }

  Future<void> _resolveDispute(
    DisputeData dispute, {
    required bool accept,
  }) async {
    final profile = ref.read(activeProfileProvider);
    var note = accept ? 'Accepted member claim and recomputed' : '';
    if (!accept) {
      final ctrl = TextEditingController();
      final entered = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Rejection note (spoken to member)'),
          content: TextField(
            key: const Key('l08_reject_note_field'),
            controller: ctrl,
            decoration: const InputDecoration(labelText: 'Reason note'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const Key('l08_reject_confirm_btn'),
              onPressed: () {
                final t = ctrl.text.trim();
                if (t.isEmpty) return;
                Navigator.of(ctx).pop(t);
              },
              child: const Text('Reject & Speak Note'),
            ),
          ],
        ),
      );
      if (entered == null || entered.isEmpty || !mounted) return;
      note = entered;
    }

    final pinOk = await showPinRepromptSheet(
      context,
      ref,
      verifyForMemberId: profile.id,
    );
    if (!pinOk || !mounted) return;

    final res = await ref
        .read(agentToolExecutorProvider)
        .resolveDisputeTool(
          actor: ToolActor(
            profileId: profile.id,
            groupId: profile.groupId,
            role: profile.role,
            pinVerified: true,
          ),
          input: <String, Object?>{
            'dispute_id': dispute.id,
            'resolution': accept ? 'accepted' : 'rejected',
            'note': note,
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

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    ref.watch(dataRevisionProvider);

    return FutureBuilder<_L08Snapshot?>(
      future: _load(),
      builder: (context, snapshot) {
        final snap = snapshot.data;
        final ledger = snap?.ledger;
        final lines = snap?.lines ?? const <LedgerLineData>[];
        final disputes = snap?.disputes ?? const <DisputeData>[];
        final names = snap?.memberNames ?? const <String, String>{};
        final poolRupees = ledger == null ? 0 : ledger.poolPaise ~/ 100;
        final grossRupees = ledger == null ? 0 : ledger.totalGrossPaise ~/ 100;

        return KuralviPageScaffold(
          title: 'Ledger & Disputes',
          spokenSummary: ledger == null
              ? 'Compute ledger'
              : 'Pool ₹$poolRupees, Σ members ₹$grossRupees',
          body: snapshot.hasError
              ? Center(child: Text('Error: ${snapshot.error}'))
              : snap == null
              ? (snapshot.connectionState == ConnectionState.waiting
                    ? const Center(child: CircularProgressIndicator())
                    : const Center(child: Text('Order not found.')))
              : SingleChildScrollView(
                  padding: kuralviScreenPadding(context),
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
                      if (ledger == null)
                        FilledButton.icon(
                          key: const Key('l08_compute_btn'),
                          onPressed: _busy ? null : _computeOnDevice,
                          icon: const Icon(Icons.calculate_outlined),
                          label: const Text('Compute Ledger on Device (PIN)'),
                        )
                      else ...[
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(KuralviSpacing.s16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pool: ₹$poolRupees · '
                                  'Status: ${ledger.status}',
                                  style: KuralviTypography.title,
                                ),
                                const SizedBox(height: KuralviSpacing.s4),
                                Builder(
                                  builder: (context) {
                                    final ok =
                                        ledger.totalGrossPaise <=
                                        ledger.poolPaise;
                                    final mark = ok ? '✓' : '⚠';
                                    return Text(
                                      'Σ members = ₹$grossRupees $mark',
                                      style: KuralviTypography.body.copyWith(
                                        color: KuralviColors.success500,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: KuralviSpacing.s8),
                                Row(
                                  children: [
                                    Icon(
                                      ledger.verified
                                          ? Icons.verified_rounded
                                          : Icons.sync_problem_rounded,
                                      color: ledger.verified
                                          ? KuralviColors.success500
                                          : KuralviColors.warning500,
                                    ),
                                    const SizedBox(width: KuralviSpacing.s8),
                                    Expanded(
                                      child: Text(
                                        ledger.verified
                                            ? 'Phone = Server ✓'
                                            : 'Recheck needed — '
                                                  'Waiting for phones to sync',
                                        style: KuralviTypography.body,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: KuralviSpacing.s12),
                        Wrap(
                          spacing: KuralviSpacing.s8,
                          runSpacing: KuralviSpacing.s8,
                          children: [
                            if (ledger.status == 'draft')
                              FilledButton.icon(
                                key: const Key('l08_publish_btn'),
                                onPressed: _busy
                                    ? null
                                    : () => _publishLedger(ledger),
                                icon: const Icon(Icons.publish_rounded),
                                label: const Text('Publish Ledger (PIN)'),
                              ),
                            OutlinedButton.icon(
                              key: const Key('l08_verify_btn'),
                              onPressed: _busy
                                  ? null
                                  : () => _verifyWithServer(ledger),
                              icon: const Icon(Icons.cloud_done_outlined),
                              label: const Text('Verify with Server'),
                            ),
                            FilledButton.tonalIcon(
                              key: const Key('l08_open_l09_btn'),
                              onPressed: () => context.go(
                                '/l/orders/${snap.order.id}/payout',
                              ),
                              icon: const Icon(Icons.how_to_vote_outlined),
                              label: Text(l10n.quorumTitle),
                            ),
                          ],
                        ),
                        const SizedBox(height: KuralviSpacing.s16),
                        if (disputes.isNotEmpty) ...[
                          Text(
                            'Disputes (${disputes.length})',
                            style: KuralviTypography.title,
                          ),
                          const SizedBox(height: KuralviSpacing.s8),
                          for (final d in disputes)
                            Card(
                              color: d.status == 'open'
                                  ? KuralviColors.warning100
                                  : KuralviColors.surface,
                              child: Padding(
                                padding: const EdgeInsets.all(
                                  KuralviSpacing.s12,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${names[d.raisedByMemberId] ?? ""} '
                                      '(${d.raisedByMemberId}) · '
                                      '${d.reasonCode} (${d.status})',
                                      style: KuralviTypography.body.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    if (d.claimedUnits != null)
                                      Text(
                                        'Claimed units: ${d.claimedUnits}',
                                        style: KuralviTypography.body,
                                      ),
                                    if (d.voiceTranscript != null)
                                      Text(
                                        '"${d.voiceTranscript!}"',
                                        style: KuralviTypography.caption,
                                      ),
                                    if (d.resolutionNote != null)
                                      Text(
                                        'Note: ${d.resolutionNote!}',
                                        style: KuralviTypography.caption,
                                      ),
                                    if (d.status == 'open') ...[
                                      const SizedBox(height: KuralviSpacing.s8),
                                      Wrap(
                                        spacing: KuralviSpacing.s8,
                                        children: [
                                          FilledButton(
                                            key: ValueKey<String>(
                                              'l08_accept_${d.id}',
                                            ),
                                            onPressed: () => _resolveDispute(
                                              d,
                                              accept: true,
                                            ),
                                            child: const Text(
                                              'Accept & Recompute',
                                            ),
                                          ),
                                          OutlinedButton(
                                            key: ValueKey<String>(
                                              'l08_reject_${d.id}',
                                            ),
                                            onPressed: () => _resolveDispute(
                                              d,
                                              accept: false,
                                            ),
                                            child: const Text('Reject'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          const SizedBox(height: KuralviSpacing.s16),
                        ],
                        const Text(
                          'Member Lines',
                          style: KuralviTypography.title,
                        ),
                        const SizedBox(height: KuralviSpacing.s8),
                        for (final ln in lines)
                          Card(
                            child: ListTile(
                              title: Text(
                                ln.memberId == null
                                    ? 'Group Fund (${ln.kind})'
                                    : '${names[ln.memberId] ?? ln.memberId} '
                                          '(${ln.kind})',
                                style: KuralviTypography.body.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ln.explanationEn,
                                    style: KuralviTypography.caption,
                                  ),
                                  if (ln.memberId != null &&
                                      snap.paceFlaggedMembers.contains(
                                        ln.memberId,
                                      ))
                                    Text(
                                      '⚠ Pace anomaly (>2x rate or > capacity)',
                                      style: KuralviTypography.caption.copyWith(
                                        color: KuralviColors.warning500,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                ],
                              ),
                              trailing: Text(
                                '₹${ln.amountPaise ~/ 100}',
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
