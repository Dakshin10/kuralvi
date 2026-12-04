import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_dashboard_web/app/state.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// W04 — Order Detail Tabs (Overview, Allocation versions + diffs, Progress
/// `fl_chart`, Ledger, Activity) per `docs/14` W04 and `docs/15` §9.
class W04OrderDetailPage extends ConsumerWidget {
  const W04OrderDetailPage({required this.orderId, super.key});

  final String orderId;

  Future<({DashboardOrderDetailDto detail, OrderLedgerDto? ledger})> _load(
    WidgetRef ref,
  ) async {
    final detail = await ref
        .read(dashboardGatewayProvider)
        .getOrderDetail(orderId);
    OrderLedgerDto? ledger;
    try {
      ledger = await ref.read(ledgerGatewayProvider).getOrderLedger(orderId);
    } on ApiError {
      ledger = null;
    }
    return (detail: detail, ledger: ledger);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTa = ref.watch(webLocaleProvider).languageCode == 'ta';

    return FutureBuilder<
      ({DashboardOrderDetailDto detail, OrderLedgerDto? ledger})
    >(
      future: _load(ref),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error loading order: ${snapshot.error}'));
        }
        final data = snapshot.data!;
        final detail = data.detail;
        final order = detail.order;
        final ledger = data.ledger;

        return DefaultTabController(
          length: 5,
          child: Padding(
            padding: const EdgeInsets.all(KuralviSpacing.s24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'W04 · ${isTa ? order.productNameTa : order.productName} '
                  '(${order.id})',
                  style: KuralviTypography.headline,
                ),
                const SizedBox(height: KuralviSpacing.s8),
                const TabBar(
                  isScrollable: true,
                  tabs: [
                    Tab(text: 'Overview'),
                    Tab(text: 'Allocation'),
                    Tab(text: 'Progress'),
                    Tab(text: 'Ledger'),
                    Tab(text: 'Activity'),
                  ],
                ),
                const SizedBox(height: KuralviSpacing.s16),
                Expanded(
                  child: TabBarView(
                    children: [
                      _OverviewTab(detail: detail),
                      _AllocationVersionsTab(
                        versions: detail.allocationVersions,
                      ),
                      _ProgressChartTab(detail: detail),
                      _LedgerPreviewTab(ledger: ledger),
                      _OrderActivityTab(items: detail.activity),
                    ],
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

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.detail});

  final DashboardOrderDetailDto detail;

  @override
  Widget build(BuildContext context) {
    final o = detail.order;
    return ListView(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(KuralviSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Buyer: ${o.buyerName}', style: KuralviTypography.title),
                const SizedBox(height: KuralviSpacing.s8),
                Text(
                  'Quantity: ${o.completedUnits} / ${o.quantity} '
                  '(${o.progressPct}%)',
                  style: KuralviTypography.body,
                ),
                Text(
                  'Order Value: ${formatPaiseInr(o.orderValuePaise)} '
                  '(Rate: ${formatPaiseInr(o.ratePaisePerUnit)}/unit)',
                  style: KuralviTypography.body,
                ),
                Text(
                  'Materials: ${formatPaiseInr(detail.materialsPaise)} · '
                  'Other Expenses: '
                  '${formatPaiseInr(detail.otherExpensesPaise)}',
                  style: KuralviTypography.caption,
                ),
                Text(
                  'Deadline: ${o.deadline} '
                  '(${detail.daysRemaining}d remaining)',
                  style: KuralviTypography.caption,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AllocationVersionsTab extends StatelessWidget {
  const _AllocationVersionsTab({required this.versions});

  final List<DashboardAllocationVersionDto> versions;

  @override
  Widget build(BuildContext context) {
    if (versions.isEmpty) {
      return const Center(child: Text('No allocation versions recorded.'));
    }
    return ListView(
      children: [
        for (final v in versions)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(KuralviSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Version v${v.version} · Approved by ${v.approvedByName}',
                    style: KuralviTypography.title,
                  ),
                  const SizedBox(height: KuralviSpacing.s8),
                  for (final ln in v.lines)
                    ListTile(
                      dense: true,
                      title: Text('${ln.memberName} — ${ln.units} units'),
                      subtitle: Text(ln.reasonEn),
                      trailing: v.version > 1 && ln.delta != 0
                          ? Chip(
                              label: Text(
                                ln.delta > 0 ? '+${ln.delta}' : '${ln.delta}',
                                style: KuralviTypography.caption.copyWith(
                                  color: ln.delta > 0
                                      ? KuralviColors.success500
                                      : KuralviColors.warning500,
                                ),
                              ),
                            )
                          : null,
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ProgressChartTab extends StatelessWidget {
  const _ProgressChartTab({required this.detail});

  final DashboardOrderDetailDto detail;

  @override
  Widget build(BuildContext context) {
    final points = detail.dailyProgress;
    final actualSpots = <FlSpot>[
      for (var i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].cumulativeUnits.toDouble()),
    ];
    final currentCum = points.isEmpty
        ? 0.0
        : points.last.cumulativeUnits.toDouble();
    final totalDays = (detail.daysElapsed + detail.daysRemaining)
        .clamp(1, 365)
        .toDouble();
    final slopePerDay = currentCum / detail.daysElapsed.clamp(1, 365);
    final forecastSpots = points.isEmpty
        ? const <FlSpot>[]
        : <FlSpot>[
            actualSpots.last,
            FlSpot(
              totalDays - 1,
              (currentCum + slopePerDay * detail.daysRemaining).clamp(
                0.0,
                detail.order.quantity.toDouble() * 1.15,
              ),
            ),
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(KuralviSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Completed (Violet) vs Forecast (Marigold) vs Target (Red)',
                  style: KuralviTypography.title,
                ),
                const SizedBox(height: KuralviSpacing.s16),
                SizedBox(
                  height: 240,
                  child: actualSpots.isEmpty
                      ? const Center(child: Text('No daily progress yet.'))
                      : LineChart(
                          LineChartData(
                            minY: 0,
                            maxY: detail.order.quantity.toDouble() * 1.1,
                            extraLinesData: ExtraLinesData(
                              horizontalLines: [
                                HorizontalLine(
                                  y: detail.order.quantity.toDouble(),
                                  color: KuralviColors.danger500,
                                  dashArray: [6, 4],
                                ),
                              ],
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                spots: actualSpots,
                                color: KuralviColors.primary500,
                                barWidth: 3,
                              ),
                              if (forecastSpots.isNotEmpty)
                                LineChartBarData(
                                  spots: forecastSpots,
                                  color: KuralviColors.accent500,
                                  dashArray: [5, 5],
                                ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: KuralviSpacing.s12),
        Expanded(
          child: ListView(
            children: [
              for (final m in detail.memberProgress)
                ListTile(
                  title: Text(
                    '${m.displayName} (${m.completedUnits}/${m.assignedUnits})',
                  ),
                  trailing: StatusChip(
                    kind: m.risk == 'on_track'
                        ? StatusChipKind.onTrack
                        : StatusChipKind.behind,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LedgerPreviewTab extends StatelessWidget {
  const _LedgerPreviewTab({required this.ledger});

  final OrderLedgerDto? ledger;

  @override
  Widget build(BuildContext context) {
    if (ledger == null) {
      return const Center(
        child: Text('Ledger not yet computed for this order.'),
      );
    }
    return ListView(
      children: [
        ListTile(
          title: Text('Ledger ${ledger!.ledgerId} · Status: ${ledger!.status}'),
          subtitle: Text(
            'Net: ${formatPaiseInr(ledger!.totalNetPaise)} · '
            'Verified: ${ledger!.verified ? "Yes" : "Pending/Mismatch"}',
          ),
        ),
        for (final ln in ledger!.lines)
          ListTile(
            dense: true,
            title: Text(
              '${ln.memberId ?? ln.kind} — ${formatPaiseInr(ln.amountPaise)}',
            ),
            subtitle: Text(ln.explanationEn),
          ),
      ],
    );
  }
}

class _OrderActivityTab extends StatelessWidget {
  const _OrderActivityTab({required this.items});

  final List<DashboardActivityItemDto> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(child: Text('No audit entries for this order.'));
    }
    return ListView(
      children: [
        for (final a in items)
          ListTile(
            title: Text('${a.action} · ${a.actorName}'),
            subtitle: Text(a.afterJson ?? a.entityId),
            trailing: Text(formatTimeHms(a.at)),
          ),
      ],
    );
  }
}
