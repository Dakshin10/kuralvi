import 'dart:async';

import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_dashboard_web/app/state.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// W02 — Main Web Dashboard (`docs/14` W02, 15s HTTP polling, no WebSockets).
class W02DashboardPage extends ConsumerStatefulWidget {
  const W02DashboardPage({super.key});

  @override
  ConsumerState<W02DashboardPage> createState() => _W02DashboardPageState();
}

class _W02DashboardPageState extends ConsumerState<W02DashboardPage> {
  int _sortColumnIndex = 0;
  bool _sortAscending = true;

  @override
  Widget build(BuildContext context) {
    final isTa = ref.watch(webLocaleProvider).languageCode == 'ta';
    final polling = ref.watch(dashboardSummaryProvider);
    final summary = polling.summary;
    final session = ref.watch(webAuthSessionProvider);
    final isOperator = session?.isOperator ?? false;

    if (summary == null && polling.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (summary == null && polling.errorMessage != null) {
      return Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(KuralviSpacing.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Unable to load dashboard: ${polling.errorMessage}',
                  style: KuralviTypography.body,
                ),
                const SizedBox(height: KuralviSpacing.s12),
                FilledButton(
                  onPressed: () => unawaited(
                    ref.read(dashboardSummaryProvider.notifier).refresh(),
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final rows =
        List<DashboardProgressRowDto>.from(
          summary?.productionProgress ?? const <DashboardProgressRowDto>[],
        )..sort((a, b) {
          final cmp = switch (_sortColumnIndex) {
            0 => a.displayName.compareTo(b.displayName),
            1 => a.completedUnits.compareTo(b.completedUnits),
            2 => (a.etaDays ?? 999).compareTo(b.etaDays ?? 999),
            _ => a.risk.compareTo(b.risk),
          };
          return _sortAscending ? cmp : -cmp;
        });

    final kpis = summary?.kpis;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(KuralviSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isTa ? 'W02 · குழு நிலை டாஷ்போர்டு' : 'W02 · SHG Overview',
                  style: KuralviTypography.headline,
                ),
              ),
              TextButton.icon(
                onPressed: () => unawaited(
                  ref.read(dashboardSummaryProvider.notifier).refresh(),
                ),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Refresh (15s auto-poll)'),
              ),
            ],
          ),
          const SizedBox(height: KuralviSpacing.s16),
          Wrap(
            spacing: KuralviSpacing.s16,
            runSpacing: KuralviSpacing.s16,
            children: [
              _KpiTile(
                key: const Key('w02_kpi_active_orders'),
                label: isTa ? 'செயலில் உள்ள ஆர்டர்கள்' : 'Active Orders',
                value: '${kpis?.activeOrdersCount ?? 0}',
                icon: Icons.inventory_2_outlined,
              ),
              _KpiTile(
                key: const Key('w02_kpi_progress'),
                label: isTa ? 'குழு முன்னேற்றம்' : 'Group Progress',
                value: '${kpis?.groupProgressPct ?? 0}%',
                icon: Icons.trending_up_rounded,
              ),
              _KpiTile(
                key: const Key('w02_kpi_earnings'),
                label: isTa ? 'மாத வருமானம்' : 'Total Earnings (Month)',
                value: formatPaiseInr(kpis?.totalEarningsMonthPaise ?? 0),
                icon: Icons.account_balance_wallet_outlined,
              ),
              _KpiTile(
                key: const Key('w02_kpi_pending'),
                label: isTa ? 'நிலுவைத் தொகை' : 'Pending Payments',
                value: formatPaiseInr(kpis?.pendingPaymentsPaise ?? 0),
                icon: Icons.schedule_rounded,
              ),
            ],
          ),
          const SizedBox(height: KuralviSpacing.s24),
          Wrap(
            spacing: KuralviSpacing.s8,
            runSpacing: KuralviSpacing.s8,
            children: [
              FilledButton.icon(
                onPressed: () => context.go('/orders'),
                icon: const Icon(Icons.list_alt_rounded),
                label: const Text('View Orders'),
              ),
              if (!isOperator)
                OutlinedButton.icon(
                  onPressed: () => context.go('/finance'),
                  icon: const Icon(Icons.verified_outlined),
                  label: const Text('Finance & Verify'),
                ),
              if (!isOperator)
                OutlinedButton.icon(
                  onPressed: () => context.go('/approvals'),
                  icon: const Icon(Icons.fact_check_outlined),
                  label: const Text('Quorum & Payout'),
                ),
              OutlinedButton.icon(
                onPressed: () => context.go('/reports'),
                icon: const Icon(Icons.summarize_outlined),
                label: const Text('Group Summary'),
              ),
            ],
          ),
          const SizedBox(height: KuralviSpacing.s24),
          Text(
            isTa
                ? 'உறுப்பினர் உற்பத்தி & கணிப்பு'
                : 'Production Progress & Forecast',
            style: KuralviTypography.title,
          ),
          const SizedBox(height: KuralviSpacing.s12),
          SizedBox(
            height: 360,
            child: Card(
              child: DataTable2(
                sortColumnIndex: _sortColumnIndex,
                sortAscending: _sortAscending,
                dataRowHeight: 68,
                columnSpacing: 16,
                horizontalMargin: 16,
                headingRowColor: const WidgetStatePropertyAll<Color>(
                  KuralviColors.primary100,
                ),
                columns: [
                  DataColumn2(
                    label: const Text('Member'),
                    onSort: (idx, asc) => setState(() {
                      _sortColumnIndex = idx;
                      _sortAscending = asc;
                    }),
                  ),
                  DataColumn2(
                    label: const Text('Done / Assigned'),
                    numeric: true,
                    onSort: (idx, asc) => setState(() {
                      _sortColumnIndex = idx;
                      _sortAscending = asc;
                    }),
                  ),
                  DataColumn2(
                    label: const Text('Forecast ETA'),
                    numeric: true,
                    onSort: (idx, asc) => setState(() {
                      _sortColumnIndex = idx;
                      _sortAscending = asc;
                    }),
                  ),
                  DataColumn2(
                    label: const Text('Status'),
                    onSort: (idx, asc) => setState(() {
                      _sortColumnIndex = idx;
                      _sortAscending = asc;
                    }),
                  ),
                ],
                rows: List<DataRow>.generate(rows.length, (index) {
                  final r = rows[index];
                  final pct = r.assignedUnits <= 0
                      ? 0.0
                      : (r.completedUnits / r.assignedUnits).clamp(0.0, 1.0);
                  return DataRow(
                    color: WidgetStatePropertyAll<Color>(
                      index.isEven
                          ? KuralviColors.surface
                          : KuralviColors.primary50,
                    ),
                    onSelectChanged: (_) => context.go('/orders/${r.orderId}'),
                    cells: [
                      DataCell(
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isTa ? r.displayNameTa : r.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: KuralviTypography.body,
                            ),
                            Text(
                              r.productName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: KuralviTypography.caption,
                            ),
                          ],
                        ),
                      ),
                      DataCell(
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('${r.completedUnits} / ${r.assignedUnits}'),
                            const SizedBox(height: KuralviSpacing.s4),
                            SizedBox(
                              width: 96,
                              child: LinearProgressIndicator(
                                value: pct,
                                color: KuralviColors.primary500,
                                backgroundColor: KuralviColors.primary100,
                              ),
                            ),
                          ],
                        ),
                      ),
                      DataCell(
                        Text(
                          r.etaDays == null
                              ? '—'
                              : '${r.etaDays}d (due ${r.daysRemaining}d)',
                        ),
                      ),
                      DataCell(
                        StatusChip(
                          kind: r.risk == 'on_track'
                              ? StatusChipKind.onTrack
                              : StatusChipKind.behind,
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: KuralviSpacing.s24),
          LayoutBuilder(
            builder: (context, constraints) {
              final twoCol = constraints.maxWidth >= 720;
              final inboxWidget = _AgentInboxCard(
                items:
                    summary?.agentInbox ?? const <DashboardProposalItemDto>[],
                isTa: isTa,
                onOpenOrder: (orderId) => context.go('/orders/$orderId'),
              );
              final activityWidget = _RecentActivityCard(
                items:
                    summary?.recentActivity ??
                    const <DashboardActivityItemDto>[],
                onViewAll: () => context.go('/audit'),
              );
              if (!twoCol) {
                return Column(
                  children: [
                    inboxWidget,
                    const SizedBox(height: KuralviSpacing.s16),
                    activityWidget,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: inboxWidget),
                  const SizedBox(width: KuralviSpacing.s16),
                  Expanded(child: activityWidget),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.icon,
    super.key,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(KuralviSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: KuralviColors.primary600, size: 20),
                  const SizedBox(width: KuralviSpacing.s8),
                  Expanded(
                    child: Text(label, style: KuralviTypography.caption),
                  ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s8),
              Text(value, style: KuralviTypography.moneyLg),
            ],
          ),
        ),
      ),
    );
  }
}

class _AgentInboxCard extends StatelessWidget {
  const _AgentInboxCard({
    required this.items,
    required this.isTa,
    required this.onOpenOrder,
  });

  final List<DashboardProposalItemDto> items;
  final bool isTa;
  final ValueChanged<String> onOpenOrder;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Agent Inbox', style: KuralviTypography.title),
            const SizedBox(height: KuralviSpacing.s12),
            if (items.isEmpty)
              const Text(
                'No pending agent proposals.',
                style: KuralviTypography.caption,
              )
            else
              for (final prop in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: KuralviSpacing.s12),
                  child: ListTile(
                    tileColor: KuralviColors.primary50,
                    title: Text(
                      isTa ? prop.reasonTa : prop.reasonEn,
                      style: KuralviTypography.body,
                    ),
                    subtitle: Text(
                      '${prop.kind} · Suggested by Kuralvi (${prop.status})',
                      style: KuralviTypography.caption,
                    ),
                    trailing: prop.orderId == null
                        ? null
                        : OutlinedButton(
                            onPressed: () => onOpenOrder(prop.orderId!),
                            child: const Text('Inspect'),
                          ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _RecentActivityCard extends StatelessWidget {
  const _RecentActivityCard({required this.items, required this.onViewAll});

  final List<DashboardActivityItemDto> items;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Recent Activity',
                    style: KuralviTypography.title,
                  ),
                ),
                TextButton(
                  onPressed: onViewAll,
                  child: const Text('Full Audit →'),
                ),
              ],
            ),
            const SizedBox(height: KuralviSpacing.s8),
            if (items.isEmpty)
              const Text(
                'No audit entries yet.',
                style: KuralviTypography.caption,
              )
            else
              for (final a in items.take(6))
                ListTile(
                  dense: true,
                  leading: Icon(
                    a.actorKind == 'agent'
                        ? Icons.auto_awesome_outlined
                        : Icons.person_outline_rounded,
                    color: KuralviColors.primary600,
                  ),
                  title: Text('${a.action} · ${a.entity} ${a.entityId}'),
                  subtitle: Text(
                    '${a.actorName} (${a.actorKind}) · ${formatTimeHms(a.at)}',
                    style: KuralviTypography.caption,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
