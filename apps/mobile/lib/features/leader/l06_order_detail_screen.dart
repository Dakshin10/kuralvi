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
import 'package:kuralvi_mobile/data/models/models.dart' as repo_models;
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
  const L06OrderDetailScreen({
    required this.orderId,
    this.initialTab,
    super.key,
  });

  final String orderId;
  final String? initialTab;

  @override
  ConsumerState<L06OrderDetailScreen> createState() =>
      _L06OrderDetailScreenState();
}

class _L06OrderDetailScreenState extends ConsumerState<L06OrderDetailScreen> {
  _MemberSortMode _sortMode = _MemberSortMode.behindFirst;

  Future<
    ({
      OrderData? order,
      repo_models.Order? repoOrder,
      List<repo_models.OrderDelayAlert> repoAlerts,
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
      final repo = ref.read(kuralviRepositoryProvider);
      final repoOrder = await repo.getOrder(widget.orderId);
      if (repoOrder == null) {
        return (
          order: null,
          repoOrder: null,
          repoAlerts: const <repo_models.OrderDelayAlert>[],
          rows: const <_OrderMemberRow>[],
          totalDone: 0,
          daysLeft: 0,
          timeline: const <AuditLogData>[],
        );
      }
      final members = await repo.getMembers();
      final nameMap = {for (final m in members) m.id: m.name};
      final repoAlerts = await repo.delayAlerts(repoOrder.id);
      final alertMap = {for (final a in repoAlerts) a.memberId: a.behindUnits};
      final repoRows = [
        for (final alloc in repoOrder.allocations)
          _OrderMemberRow(
            memberId: alloc.memberId,
            name: nameMap[alloc.memberId] ?? alloc.memberId,
            assigned: alloc.assigned,
            done: alloc.completed,
            daysLate: alertMap[alloc.memberId] ?? 0,
            atRisk: alertMap.containsKey(alloc.memberId),
          ),
      ]..sort((a, b) {
          return switch (_sortMode) {
            _MemberSortMode.behindFirst =>
              b.daysLate.compareTo(a.daysLate) != 0
                  ? b.daysLate.compareTo(a.daysLate)
                  : a.done.compareTo(b.done),
            _MemberSortMode.nameAsc => a.name.compareTo(b.name),
            _MemberSortMode.mostDone => b.done.compareTo(a.done),
          };
        });
      final now = ref.read(nowProvider)();
      final daysLeft = math.max(0, repoOrder.deadline.difference(now).inDays);
      return (
        order: null,
        repoOrder: repoOrder,
        repoAlerts: repoAlerts,
        rows: repoRows,
        totalDone: repoOrder.totalCompleted,
        daysLeft: daysLeft,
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
      repoOrder: null,
      repoAlerts: const <repo_models.OrderDelayAlert>[],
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
    final showProgressTab = widget.initialTab == 'progress';

    return FutureBuilder(
      future: _load(),
      builder: (context, snapshot) {
        final data = snapshot.data;
        final order = data?.order;
        final repoOrder = data?.repoOrder;
        final headerTitle =
            order?.productName ?? repoOrder?.product ?? l10n.l06Title;
        final totalQty = order?.quantity ?? repoOrder?.quantity ?? 0;
        final totalDone = data?.totalDone ?? 0;

        return KuralviPageScaffold(
          title: headerTitle,
          spokenSummary: (order == null && repoOrder == null)
              ? l10n.l06Title
              : '$headerTitle, $totalDone of $totalQty done',
          body: ListView(
            padding: kuralviScreenPadding(context),
            children: [
              if (order == null && repoOrder == null)
                const SectionCard(
                  child: Text('Order not found.', style: KuralviTypography.body),
                )
              else if (repoOrder != null) ...[
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${repoOrder.product} · ${repoOrder.quantity} '
                              '${repoOrder.unit}',
                              style: KuralviTypography.title,
                            ),
                          ),
                          const SizedBox(width: KuralviSpacing.s8),
                          StatusPill(
                            variant: repoOrder.status ==
                                    repo_models.KuralviOrderStatus.completed
                                ? StatusPillVariant.done
                                : StatusPillVariant.pending,
                            label: repoOrder.status.name,
                          ),
                        ],
                      ),
                      const SizedBox(height: KuralviSpacing.s8),
                      Text(
                        '$totalDone / ${repoOrder.quantity} · '
                        '${repoOrder.completionPercent}% · '
                        '${data!.daysLeft}d left',
                        style: KuralviTypography.body,
                      ),
                      const SizedBox(height: KuralviSpacing.s8),
                      KProgressBar(
                        value: repoOrder.quantity > 0
                            ? (totalDone / repoOrder.quantity).clamp(0.0, 1.0)
                            : 0,
                      ),
                    ],
                  ),
                ),
                if (showProgressTab && data.repoAlerts.isNotEmpty) ...[
                  const SizedBox(height: KuralviSpacing.s12),
                  AlertCard(
                    title: '${data.repoAlerts.first.memberName} is behind by '
                        '${data.repoAlerts.first.behindUnits} ${repoOrder.unit}',
                    body: data.repoAlerts.first.suggestionText,
                    actionLabel: 'Reassign work',
                    onAction: () => context.push(
                      '/l/orders/${repoOrder.id}/delay',
                    ),
                  ),
                ],
                const SizedBox(height: KuralviSpacing.s16),
                SegmentedTabs<_MemberSortMode>(
                  selected: _sortMode,
                  onChanged: (mode) => setState(() => _sortMode = mode),
                  items: const [
                    SegmentedTabItem(
                      value: _MemberSortMode.behindFirst,
                      label: 'Progress',
                    ),
                    SegmentedTabItem(
                      value: _MemberSortMode.nameAsc,
                      label: 'Name',
                    ),
                    SegmentedTabItem(
                      value: _MemberSortMode.mostDone,
                      label: 'Most done',
                    ),
                  ],
                ),
                const SizedBox(height: KuralviSpacing.s12),
                for (final r in data.rows) ...[
                  SectionCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: KuralviSpacing.s16,
                      vertical: KuralviSpacing.s8,
                    ),
                    child: MemberProgressRow(
                      name: r.name,
                      done: r.done,
                      assigned: r.assigned,
                      isBehind: r.atRisk,
                      subtitle: r.atRisk
                          ? 'Behind by ${r.daysLate} ${repoOrder.unit}'
                          : 'On track',
                      trailing: StatusPill(
                        variant: r.atRisk
                            ? StatusPillVariant.behind
                            : StatusPillVariant.done,
                      ),
                    ),
                  ),
                  const SizedBox(height: KuralviSpacing.s12),
                ],
              ] else if (order != null) ...[
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${order.productName} · ${order.quantity} units',
                              style: KuralviTypography.title,
                            ),
                          ),
                          const SizedBox(width: KuralviSpacing.s8),
                          StatusPill(
                            variant: StatusPillVariant.done,
                            label: order.status,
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
                      KProgressBar(
                        value: order.quantity > 0
                            ? (data.totalDone / order.quantity).clamp(0.0, 1.0)
                            : 0,
                      ),
                    ],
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
                      child: Text(l10n.l05Title),
                    ),
                    OutlinedButton(
                      onPressed: () =>
                          context.push('/l/orders/${order.id}/delay'),
                      child: Text(l10n.l07Title),
                    ),
                    OutlinedButton(
                      onPressed: () =>
                          context.push('/l/orders/${order.id}/ledger'),
                      child: const Text('Ledger'),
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
                SegmentedTabs<_MemberSortMode>(
                  selected: _sortMode,
                  onChanged: (mode) => setState(() => _sortMode = mode),
                  items: const [
                    SegmentedTabItem(
                      value: _MemberSortMode.behindFirst,
                      label: 'Behind first',
                    ),
                    SegmentedTabItem(
                      value: _MemberSortMode.nameAsc,
                      label: 'Name',
                    ),
                    SegmentedTabItem(
                      value: _MemberSortMode.mostDone,
                      label: 'Most done',
                    ),
                  ],
                ),
                const SizedBox(height: KuralviSpacing.s12),
                for (final r in data.rows) ...[
                  SectionCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: KuralviSpacing.s16,
                      vertical: KuralviSpacing.s8,
                    ),
                    child: MemberProgressRow(
                      name: r.name,
                      done: r.done,
                      assigned: r.assigned,
                      isBehind: r.atRisk,
                      subtitle: r.atRisk
                          ? 'Forecast +${r.daysLate} days'
                          : 'On track',
                      trailing: StatusPill(
                        variant: r.atRisk
                            ? StatusPillVariant.behind
                            : StatusPillVariant.done,
                      ),
                    ),
                  ),
                  const SizedBox(height: KuralviSpacing.s12),
                ],
                const SizedBox(height: KuralviSpacing.s8),
                const Text('Timeline', style: KuralviTypography.subtitle),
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
