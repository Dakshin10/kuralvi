import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/agent/proposals.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

enum _MemberSortMode { behindFirst, nameAsc, mostDone }

final class _OrderMemberRow {
  const _OrderMemberRow({
    required this.memberId,
    required this.name,
    required this.assigned,
    required this.done,
    required this.daysLate,
    required this.atRisk,
  });

  final String memberId;
  final String name;
  final int assigned;
  final int done;
  final int daysLate;
  final bool atRisk;
}

/// L06 — Order Detail: progress, behind-first member table, timeline, actions
/// (`docs/13` L06).
class L06OrderDetailScreen extends ConsumerStatefulWidget {
  const L06OrderDetailScreen({required this.orderId, super.key});

  final String orderId;

  @override
  ConsumerState<L06OrderDetailScreen> createState() =>
      _L06OrderDetailScreenState();
}

class _L06OrderDetailScreenState extends ConsumerState<L06OrderDetailScreen> {
  _MemberSortMode _sortMode = _MemberSortMode.behindFirst;

  Future<
    ({
      OrderData? order,
      List<_OrderMemberRow> rows,
      int totalDone,
      int daysLeft,
      List<AuditLogData> timeline,
    })
  >
  _load() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final order = await db.getOrderById(widget.orderId);
    if (order == null || order.groupId != profile.groupId) {
      return (
        order: null,
        rows: const <_OrderMemberRow>[],
        totalDone: 0,
        daysLeft: 0,
        timeline: const <AuditLogData>[],
      );
    }

    final members = await db.getMembersForGroup(profile.groupId);
    final nameMap = {for (final m in members) m.id: m.displayName};
    final allocs = await db.getAllocationLinesForOrder(order.id);
    final maxVer = allocs.isEmpty
        ? 0
        : allocs.map((a) => a.allocationVersion).reduce(math.max);
    final activeAllocs = allocs
        .where((a) => a.allocationVersion == maxVer)
        .toList();
    final progress = await db.getProgressEntriesForOrder(order.id);
    final alerts = await db.getDelayAlertsForOrder(order.id);
    final openAlertsByMember = {
      for (final a in alerts)
        if (a.status == 'open' && a.memberId != null) a.memberId!: a.daysLate,
    };

    final now = ref.read(nowProvider)().toUtc();
    final inputs = buildForecastInputs(
      order: order,
      activeAllocs: activeAllocs,
      progress: progress,
      nowUtc: now,
    );
    final fcRes = forecastOrder(
      members: inputs.memberProgress,
      daysElapsed: inputs.elapsedDays,
      daysRemaining: inputs.remainingDays,
    );
    final fcById = <String, MemberForecast>{
      if (fcRes case Ok(:final value))
        for (final m in value.members) m.memberId: m,
    };

    final rows = <_OrderMemberRow>[
      for (final a in activeAllocs)
        () {
          final fc = fcById[a.memberId];
          final alertLate = openAlertsByMember[a.memberId];
          final late = fc?.daysLate ?? alertLate ?? 0;
          return _OrderMemberRow(
            memberId: a.memberId,
            name: nameMap[a.memberId] ?? a.memberId,
            assigned: a.units,
            done: inputs.doneByMember[a.memberId] ?? 0,
            daysLate: late,
            atRisk: (fc?.atRisk ?? false) || alertLate != null,
          );
        }(),
    ];

    final sortedRows = List<_OrderMemberRow>.from(rows)
      ..sort((a, b) {
        return switch (_sortMode) {
          _MemberSortMode.behindFirst =>
            b.daysLate.compareTo(a.daysLate) != 0
                ? b.daysLate.compareTo(a.daysLate)
                : a.done.compareTo(b.done),
          _MemberSortMode.nameAsc => a.name.compareTo(b.name),
          _MemberSortMode.mostDone => b.done.compareTo(a.done),
        };
      });

    final totalDone = progress.fold<int>(0, (s, p) => s + p.units);
    final audits = await db.getAuditLogsForGroup(profile.groupId);
    final relatedAudits = audits
        .where(
          (e) =>
              e.entityId == order.id ||
              (e.afterJson?.contains(order.id) ?? false),
        )
        .toList()
        .reversed
        .take(15)
        .toList();

    return (
      order: order,
      rows: sortedRows,
      totalDone: totalDone,
      daysLeft: inputs.remainingDays,
      timeline: relatedAudits,
    );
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

        return KuralviPageScaffold(
          title: 'L06 · ${order?.productName ?? l10n.l06Title}',
          spokenSummary: order == null
              ? l10n.l06Title
              : '${order.productName}, ${data!.totalDone} of '
                    '${order.quantity} done',
          body: ListView(
            padding: const EdgeInsets.all(KuralviSpacing.s16),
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
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(KuralviSpacing.s16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: KuralviSpacing.s8,
                          runSpacing: KuralviSpacing.s4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              '${order.productName} · ${order.quantity} units',
                              style: KuralviTypography.title,
                            ),
                            StatusChip(
                              kind: StatusChipKind.onTrack,
                              labelOverride: order.status,
                            ),
                          ],
                        ),
                        const SizedBox(height: KuralviSpacing.s8),
                        Text(
                          '${data!.totalDone} / ${order.quantity} · '
                          'Due ${order.deadline} (${data.daysLeft}d left)',
                          style: KuralviTypography.body,
                        ),
                        const SizedBox(height: KuralviSpacing.s8),
                        LinearProgressIndicator(
                          value: order.quantity > 0
                              ? (data.totalDone / order.quantity).clamp(
                                  0.0,
                                  1.0,
                                )
                              : 0,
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
                    OutlinedButton(
                      onPressed: () =>
                          context.push('/l/orders/${order.id}/allocation'),
                      child: const Text('Allocation (L05)'),
                    ),
                    OutlinedButton(
                      onPressed: () =>
                          context.push('/l/orders/${order.id}/delay'),
                      child: const Text('Delay (L07)'),
                    ),
                    OutlinedButton(
                      onPressed: () =>
                          context.push('/l/orders/${order.id}/ledger'),
                      child: const Text('Ledger (L08)'),
                    ),
                    if (order.status != OrderStatus.completed.name)
                      FilledButton.tonal(
                        onPressed: () async {
                          final profile = ref.read(activeProfileProvider);
                          await ref
                              .read(opWriterProvider)
                              .updateOrderStatus(
                                profileId: profile.id,
                                groupId: profile.groupId,
                                orderId: order.id,
                                newStatus: OrderStatus.completed.name,
                              );
                          setState(() {});
                        },
                        child: const Text('Close Order'),
                      ),
                  ],
                ),
                const SizedBox(height: KuralviSpacing.s16),
                Wrap(
                  spacing: KuralviSpacing.s8,
                  runSpacing: KuralviSpacing.s8,
                  children: [
                    ChoiceChip(
                      label: const Text('Behind first'),
                      selected: _sortMode == _MemberSortMode.behindFirst,
                      onSelected: (_) => setState(
                        () => _sortMode = _MemberSortMode.behindFirst,
                      ),
                    ),
                    ChoiceChip(
                      label: const Text('Name'),
                      selected: _sortMode == _MemberSortMode.nameAsc,
                      onSelected: (_) =>
                          setState(() => _sortMode = _MemberSortMode.nameAsc),
                    ),
                    ChoiceChip(
                      label: const Text('Most done'),
                      selected: _sortMode == _MemberSortMode.mostDone,
                      onSelected: (_) =>
                          setState(() => _sortMode = _MemberSortMode.mostDone),
                    ),
                  ],
                ),
                const SizedBox(height: KuralviSpacing.s8),
                for (final r in data.rows)
                  Card(
                    child: ListTile(
                      minTileHeight: KuralviSpacing.minTouchLeaderWeb,
                      title: Text(
                        '${r.name} · ${r.done} / ${r.assigned} '
                        '(${r.assigned > 0 ? (r.done * 100) ~/ r.assigned : 0}'
                        '%)',
                        style: KuralviTypography.body,
                      ),
                      subtitle: Text(
                        r.atRisk ? 'Forecast +${r.daysLate} days' : 'On track',
                        style: KuralviTypography.caption,
                      ),
                      trailing: StatusChip(
                        kind: r.atRisk
                            ? StatusChipKind.behind
                            : StatusChipKind.onTrack,
                      ),
                    ),
                  ),
                const SizedBox(height: KuralviSpacing.s16),
                const Text('Timeline', style: KuralviTypography.title),
                const SizedBox(height: KuralviSpacing.s8),
                for (final ev in data.timeline)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.history_rounded, size: 18),
                    title: Text('${ev.action} (${ev.actorKind})'),
                    subtitle: Text(
                      DateTime.fromMillisecondsSinceEpoch(
                        ev.at,
                      ).toLocal().toString(),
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
