import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

enum _OrdersTab { active, completed, drafts }

/// Orders List screen: Active | Completed | Drafts.
class L12OrdersListScreen extends ConsumerStatefulWidget {
  const L12OrdersListScreen({super.key});

  @override
  ConsumerState<L12OrdersListScreen> createState() =>
      _L12OrdersListScreenState();
}

class _L12OrdersListScreenState extends ConsumerState<L12OrdersListScreen> {
  _OrdersTab _tab = _OrdersTab.active;

  Future<
    ({
      List<OrderData> orders,
      Map<String, int> doneByOrder,
      Set<String> ordersAtRisk,
    })
  >
  _load() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final orders = await db.getOrdersForGroup(profile.groupId);
    final alerts = await db.getOpenDelayAlertsForGroup(profile.groupId);
    final atRisk = {for (final a in alerts) a.orderId};
    final doneMap = <String, int>{};
    for (final o in orders) {
      final p = await db.getProgressEntriesForOrder(o.id);
      doneMap[o.id] = p.fold<int>(0, (s, e) => s + e.units);
    }
    return (orders: orders, doneByOrder: doneMap, ordersAtRisk: atRisk);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    ref.watch(dataRevisionProvider);

    return FutureBuilder(
      future: _load(),
      builder: (context, snapshot) {
        final data = snapshot.data;
        final all = data?.orders ?? const <OrderData>[];
        final filtered = all.where((o) {
          return switch (_tab) {
            _OrdersTab.active =>
              o.status == OrderStatus.confirmed.name ||
                  o.status == OrderStatus.allocated.name ||
                  o.status == OrderStatus.inProgress.name,
            _OrdersTab.completed =>
              o.status == OrderStatus.completed.name ||
                  o.status == OrderStatus.ledgerReady.name ||
                  o.status == OrderStatus.approved.name ||
                  o.status == OrderStatus.paid.name,
            _OrdersTab.drafts => o.status == OrderStatus.draft.name,
          };
        }).toList();

        return KuralviPageScaffold(
          title: l10n.l12Title,
          spokenSummary: '${filtered.length} orders',
          isTabRoot: true,
          body: ListView(
            padding: kuralviScreenPadding(context),
            children: [
              SegmentedTabs<_OrdersTab>(
                selected: _tab,
                onChanged: (tab) => setState(() => _tab = tab),
                items: const [
                  SegmentedTabItem(value: _OrdersTab.active, label: 'Active'),
                  SegmentedTabItem(
                    value: _OrdersTab.completed,
                    label: 'Completed',
                  ),
                  SegmentedTabItem(value: _OrdersTab.drafts, label: 'Drafts'),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s12),
              if (filtered.isEmpty)
                EmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: l10n.l12Title,
                  hint: 'No orders in this category yet.',
                )
              else
                for (final o in filtered)
                  () {
                    final done = data!.doneByOrder[o.id] ?? 0;
                    final risk = data.ordersAtRisk.contains(o.id);
                    final frac = o.quantity > 0
                        ? (done / o.quantity).clamp(0.0, 1.0)
                        : 0.0;
                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: KuralviSpacing.s12,
                      ),
                      child: SectionCard(
                        padding: EdgeInsets.zero,
                        child: InkWell(
                          onTap: () => o.status == OrderStatus.draft.name
                              ? context.push('/l/orders/${o.id}/costing')
                              : context.push('/l/orders/${o.id}'),
                          borderRadius: BorderRadius.circular(
                            KuralviSpacing.radiusCard,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(KuralviSpacing.s16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${o.productName} · ${o.quantity}',
                                        style: KuralviTypography.subtitle,
                                      ),
                                    ),
                                    const SizedBox(width: KuralviSpacing.s8),
                                    StatusPill(
                                      variant: risk
                                          ? StatusPillVariant.behind
                                          : (o.status == OrderStatus.paid.name
                                                ? StatusPillVariant.paid
                                                : o.status ==
                                                      OrderStatus.completed.name
                                                ? StatusPillVariant.done
                                                : StatusPillVariant.pending),
                                      label: o.status,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: KuralviSpacing.s4),
                                Text(
                                  '$done / ${o.quantity} · Due ${o.deadline}',
                                  style: KuralviTypography.caption,
                                ),
                                const SizedBox(height: KuralviSpacing.s8),
                                KProgressBar(value: frac, isBehind: risk),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }(),
              const SizedBox(height: KuralviSpacing.s8),
              PrimaryButton(
                onPressed: () => context.push('/l/intake'),
                icon: Icons.mic_rounded,
                label: '+ New Order',
              ),
            ],
          ),
        );
      },
    );
  }
}
