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

final class _AllocRow {
  const _AllocRow({
    required this.memberId,
    required this.name,
    required this.units,
    required this.capacity,
    required this.reasonEn,
    required this.reasonTa,
  });

  final String memberId;
  final String name;
  final int units;
  final int capacity;
  final String reasonEn;
  final String reasonTa;

  _AllocRow copyWith({int? units, String? reasonEn, String? reasonTa}) {
    return _AllocRow(
      memberId: memberId,
      name: name,
      units: units ?? this.units,
      capacity: capacity,
      reasonEn: reasonEn ?? this.reasonEn,
      reasonTa: reasonTa ?? this.reasonTa,
    );
  }
}

/// L05 — Fair Allocation (`docs/13` L05, `docs/10` F2, `FR-03`).
class L05AllocationScreen extends ConsumerStatefulWidget {
  const L05AllocationScreen({required this.orderId, super.key});

  final String orderId;

  @override
  ConsumerState<L05AllocationScreen> createState() =>
      _L05AllocationScreenState();
}

class _L05AllocationScreenState extends ConsumerState<L05AllocationScreen> {
  late final Future<void> _loadFuture;
  OrderData? _order;
  String? _proposalId;
  bool _manualMode = false;
  bool _delivered = false;
  int _infeasibleShortfall = 0;
  String? _errorText;
  String _fairnessHint = '';
  List<_AllocRow> _rows = <_AllocRow>[];
  List<_AllocRow> _autoRows = <_AllocRow>[];

  @override
  void initState() {
    super.initState();
    _loadFuture = _load();
  }

  Future<void> _load() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final order = await db.getOrderById(widget.orderId);
    if (!mounted) return;
    if (order == null || order.groupId != profile.groupId) {
      setState(() => _errorText = 'Order not found in group.');
      return;
    }

    final members = await db.getMembersForGroup(profile.groupId);
    final memberMap = {for (final m in members) m.id: m};
    final now = ref.read(nowProvider)().toUtc();
    final parsedDeadline = DateTime.tryParse(order.deadline);
    final deadline = parsedDeadline != null
        ? DateTime.utc(
            parsedDeadline.year,
            parsedDeadline.month,
            parsedDeadline.day,
          )
        : now.add(const Duration(days: 20));
    final days = math.max(
      1,
      deadline.difference(DateTime.utc(now.year, now.month, now.day)).inDays,
    );

    final existingAllocs = await db.getAllocationLinesForOrder(order.id);
    final deliveredNow =
        existingAllocs.isNotEmpty ||
        order.status == OrderStatus.allocated.name ||
        order.status == OrderStatus.inProgress.name ||
        order.status == OrderStatus.completed.name;

    final group = await db.getGroupById(profile.groupId);
    var fairnessCapBps = 1500;
    if (group != null) {
      try {
        final map = jsonDecode(group.settingsJson) as Map<String, dynamic>;
        fairnessCapBps = (map['fairness_cap_bps'] as num?)?.toInt() ?? 1500;
      } on FormatException catch (_) {}
    }

    // Ask Phase 6 propose_allocation tool for deterministic split
    final res = await ref
        .read(agentToolExecutorProvider)
        .proposeAllocationTool(
          actor: ToolActor(
            profileId: profile.id,
            groupId: profile.groupId,
            role: profile.role,
            pinVerified: true,
          ),
          input: <String, Object?>{
            'order_id': order.id,
            'fairness_cap_bps': fairnessCapBps,
          },
        );

    if (!mounted) return;

    switch (res) {
      case Err(:final error):
        if (error.code == DomainErrorCode.infeasible) {
          final shortfall =
              (error.details['shortfall'] as num?)?.toInt() ?? order.quantity;
          setState(() {
            _order = order;
            _infeasibleShortfall = shortfall;
            _delivered = deliveredNow;
            _errorText =
                'Allocation infeasible: short by $shortfall bags — extend '
                'deadline, add members, or share with another SHG';
          });
        } else {
          setState(() {
            _order = order;
            _errorText = error.message;
          });
        }
      case Ok(:final value):
        final proposal = value.proposal as prop.AllocationProposalRecord?;
        final lines = value.data.lines;
        final builtRows = <_AllocRow>[
          for (final l in lines)
            () {
              final m = memberMap[l.memberId];
              final cap = (m?.dailyRateUnits ?? 2) * days;
              return _AllocRow(
                memberId: l.memberId,
                name: m?.displayName ?? l.memberId,
                units: l.units,
                capacity: cap,
                reasonEn: l.reasonEn,
                reasonTa: l.reasonTa,
              );
            }(),
        ];

        // If already allocated and not editing, reflect latest active version
        var displayRows = builtRows;
        if (existingAllocs.isNotEmpty) {
          final maxVer = existingAllocs
              .map((a) => a.allocationVersion)
              .reduce(math.max);
          final byId = {
            for (final a in existingAllocs)
              if (a.allocationVersion == maxVer) a.memberId: a,
          };
          displayRows = [
            for (final r in builtRows)
              if (byId.containsKey(r.memberId))
                r.copyWith(
                  units: byId[r.memberId]!.units,
                  reasonEn: byId[r.memberId]!.reasonEn,
                  reasonTa: byId[r.memberId]!.reasonTa,
                )
              else
                r,
          ];
        }

        final topRecent = builtRows.isEmpty ? '' : builtRows.first.name;
        setState(() {
          _order = order;
          _proposalId = proposal?.id;
          _infeasibleShortfall = 0;
          _errorText = null;
          _delivered = deliveredNow;
          _autoRows = builtRows;
          _rows = List<_AllocRow>.from(displayRows);
          _fairnessHint = topRecent.isEmpty
              ? ''
              : 'Fairness cap & rotation applied across '
                    '${builtRows.length} members.';
        });
    }
  }

  Future<void> _editRowSheet(int index) async {
    final row = _rows[index];
    var editedUnits = row.units;
    final reasonCtrl = TextEditingController(text: 'Leader manual adjustment');

    final saved = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(KuralviSpacing.radiusSheet),
        ),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (innerCtx, setModalState) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(KuralviSpacing.s20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(row.name, style: KuralviTypography.headline),
                    Text(
                      'Capacity: ${row.capacity} · Current: ${row.units}',
                      style: KuralviTypography.caption,
                    ),
                    const SizedBox(height: KuralviSpacing.s16),
                    Wrap(
                      spacing: KuralviSpacing.s12,
                      runSpacing: KuralviSpacing.s8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        IconButton.filledTonal(
                          key: const Key('l05_stepper_minus'),
                          onPressed: editedUnits >= 5
                              ? () => setModalState(() => editedUnits -= 5)
                              : null,
                          icon: const Icon(Icons.remove_rounded),
                        ),
                        Text('$editedUnits', style: KuralviTypography.moneyLg),
                        IconButton.filledTonal(
                          key: const Key('l05_stepper_plus'),
                          onPressed: () =>
                              setModalState(() => editedUnits += 5),
                          icon: const Icon(Icons.add_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: KuralviSpacing.s12),
                    TextField(
                      controller: reasonCtrl,
                      decoration: const InputDecoration(labelText: 'Reason'),
                    ),
                    const SizedBox(height: KuralviSpacing.s16),
                    FilledButton(
                      key: const Key('l05_stepper_save'),
                      onPressed: () => Navigator.of(ctx).pop(editedUnits),
                      child: const Text('Apply'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (saved == null || !mounted) return;
    final nextRows = List<_AllocRow>.from(_rows);
    nextRows[index] = row.copyWith(
      units: saved,
      reasonEn: '${row.name}: ${reasonCtrl.text.trim()} ($saved units)',
    );
    final orderQty = _order?.quantity ?? 0;
    final newTotal = nextRows.fold<int>(0, (s, r) => s + r.units);
    setState(() {
      _manualMode = true;
      _rows = nextRows;
    });
    if (newTotal != orderQty) {
      unawaited(
        speakUiSummary(
          ref,
          'Total $newTotal does not match order quantity $orderQty',
        ),
      );
    }
  }

  Future<void> _approveAllocation() async {
    final order = _order;
    if (order == null) return;
    final total = _rows.fold<int>(0, (s, r) => s + r.units);
    if (total != order.quantity) return;

    final profile = ref.read(activeProfileProvider);
    final pinOk = await showPinRepromptSheet(
      context,
      ref,
      verifyForMemberId: profile.id,
    );
    if (!pinOk || !mounted) return;

    final db = ref.read(appDbProvider);
    final gate = ref.read(approvalGateProvider);

    String targetProposalId;
    if (!_manualMode && _proposalId != null) {
      targetProposalId = _proposalId!;
    } else {
      final fp = await prop.computeOrderProposalFingerprint(
        db: db,
        orderId: order.id,
      );
      final payload = prop.AllocationProposalPayload(
        lines: [
          for (final r in _rows)
            prop.AllocationProposalLine(
              memberId: r.memberId,
              units: r.units,
              reasonTa: r.reasonTa,
              reasonEn: r.reasonEn,
            ),
        ],
        totalAllocated: total,
        fingerprint: fp,
      );
      targetProposalId = await ref
          .read(opWriterProvider)
          .createProposal(
            profileId: profile.id,
            groupId: profile.groupId,
            orderId: order.id,
            kind: prop.ProposalKind.allocation.name,
            payloadJson: jsonEncode(payload.toJson()),
            reasonsJson: jsonEncode(<String>[
              'Manual allocation confirmed by leader',
            ]),
            expiresAtMs: ref
                .read(nowProvider)()
                .toUtc()
                .add(prop.ApprovalGate.allocationExpiry)
                .millisecondsSinceEpoch,
            actorKind: 'human',
          );
    }

    final outcome = await gate.approve(
      proposalId: targetProposalId,
      approverProfileId: profile.id,
      approverRole: profile.role,
      pinVerified: true,
    );

    if (!mounted) return;
    switch (outcome) {
      case Ok():
        unawaited(
          speakUiSummary(ref, 'Allocation approved and delivered to members'),
        );
        setState(() {
          _delivered = true;
          _errorText = null;
        });
      case Err(:final error):
        setState(() => _errorText = error.message);
        unawaited(speakUiSummary(ref, error.message));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final order = _order;
    final total = _rows.fold<int>(0, (s, r) => s + r.units);
    final targetQty = order?.quantity ?? 0;
    final matchesTotal =
        order != null && total == targetQty && _infeasibleShortfall == 0;

    return KuralviPageScaffold(
      title: 'L05 · ${l10n.l05Title} ($targetQty)',
      spokenSummary: '${l10n.l05Title} $total of $targetQty',
      body: FutureBuilder<void>(
        future: _loadFuture,
        builder: (context, snapshot) => SingleChildScrollView(
          padding: const EdgeInsets.all(KuralviSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: KuralviSpacing.s8,
                runSpacing: KuralviSpacing.s8,
                children: [
                  ChoiceChip(
                    label: const Text('Auto Suggestion'),
                    selected: !_manualMode,
                    onSelected: (_) {
                      if (_autoRows.isEmpty) return;
                      setState(() {
                        _manualMode = false;
                        _rows = List<_AllocRow>.from(_autoRows);
                      });
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Manual'),
                    selected: _manualMode,
                    onSelected: (_) => setState(() => _manualMode = true),
                  ),
                ],
              ),
              if (_infeasibleShortfall > 0 && _errorText != null) ...[
                const SizedBox(height: KuralviSpacing.s12),
                Card(
                  color: KuralviColors.danger100,
                  child: Padding(
                    padding: const EdgeInsets.all(KuralviSpacing.s16),
                    child: Text(
                      _errorText!,
                      style: KuralviTypography.body.copyWith(
                        color: KuralviColors.danger500,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ] else if (_errorText != null) ...[
                const SizedBox(height: KuralviSpacing.s12),
                Card(
                  color: KuralviColors.warning100,
                  child: Padding(
                    padding: const EdgeInsets.all(KuralviSpacing.s12),
                    child: Text(_errorText!, style: KuralviTypography.body),
                  ),
                ),
              ],
              if (_fairnessHint.isNotEmpty) ...[
                const SizedBox(height: KuralviSpacing.s12),
                Card(
                  color: KuralviColors.primary50,
                  child: Padding(
                    padding: const EdgeInsets.all(KuralviSpacing.s12),
                    child: Text(
                      _fairnessHint,
                      style: KuralviTypography.caption,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: KuralviSpacing.s12),
              for (var i = 0; i < _rows.length; i += 1)
                Card(
                  key: ValueKey<String>('l05_member_row_$i'),
                  child: ListTile(
                    minTileHeight: KuralviSpacing.minTouchLeaderWeb,
                    title: Wrap(
                      spacing: KuralviSpacing.s8,
                      runSpacing: KuralviSpacing.s4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          _rows[i].name,
                          style: KuralviTypography.body.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${_rows[i].units} units',
                          style: KuralviTypography.title.copyWith(
                            color: KuralviColors.primary700,
                          ),
                        ),
                        if (_delivered)
                          const Icon(
                            Icons.done_all_rounded,
                            size: 18,
                            color: KuralviColors.success500,
                          ),
                      ],
                    ),
                    subtitle: Text(
                      _rows[i].reasonEn,
                      style: KuralviTypography.caption,
                    ),
                    trailing: const Icon(Icons.tune_rounded),
                    onTap: () => _editRowSheet(i),
                  ),
                ),
              const SizedBox(height: KuralviSpacing.s12),
              Card(
                color: matchesTotal
                    ? KuralviColors.success100
                    : KuralviColors.danger100,
                child: Padding(
                  padding: const EdgeInsets.all(KuralviSpacing.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total: $total / $targetQty ${matchesTotal ? "✓" : "⚠"}',
                        style: KuralviTypography.title.copyWith(
                          color: matchesTotal
                              ? KuralviColors.success500
                              : KuralviColors.danger500,
                        ),
                      ),
                      if (!matchesTotal && _infeasibleShortfall == 0)
                        Text(
                          'Total must equal $targetQty before approval.',
                          style: KuralviTypography.caption.copyWith(
                            color: KuralviColors.danger500,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: KuralviSpacing.s16),
              FilledButton.icon(
                key: const Key('l05_approve_btn'),
                onPressed: matchesTotal ? _approveAllocation : null,
                icon: const Icon(Icons.verified_user_outlined),
                label: const Text('Approve Allocation (PIN)'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
