import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

enum _OrdersTab { active, completed, drafts }

/// L12 — Orders List (`docs/13` L12): Active | Completed | Drafts.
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
          title: 'L12 · ${l10n.l12Title}',
          spokenSummary: '${filtered.length} orders',
          isTabRoot: true,
          body: ListView(
            padding: const EdgeInsets.all(KuralviSpacing.s16),
            children: [
              Wrap(
                spacing: KuralviSpacing.s8,
                runSpacing: KuralviSpacing.s8,
                children: [
                  ChoiceChip(
                    label: const Text('Active'),
                    selected: _tab == _OrdersTab.active,
                    onSelected: (_) => setState(() => _tab = _OrdersTab.active),
                  ),
                  ChoiceChip(
                    label: const Text('Completed'),
                    selected: _tab == _OrdersTab.completed,
                    onSelected: (_) =>
                        setState(() => _tab = _OrdersTab.completed),
                  ),
                  ChoiceChip(
                    label: const Text('Drafts'),
                    selected: _tab == _OrdersTab.drafts,
                    onSelected: (_) => setState(() => _tab = _OrdersTab.drafts),
                  ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s12),
              if (filtered.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(KuralviSpacing.s16),
                    child: Text(
                      'No orders in this category yet.',
                      style: KuralviTypography.body,
                    ),
                  ),
                )
              else
                for (final o in filtered)
                  () {
                    final done = data!.doneByOrder[o.id] ?? 0;
                    final risk = data.ordersAtRisk.contains(o.id);
                    return Card(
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
                              Wrap(
                                spacing: KuralviSpacing.s8,
                                runSpacing: KuralviSpacing.s4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    '${o.productName} · ${o.quantity}',
                                    style: KuralviTypography.title,
                                  ),
                                  StatusChip(
                                    kind: risk
                                        ? StatusChipKind.behind
                                        : StatusChipKind.onTrack,
                                    labelOverride: o.status,
                                  ),
                                ],
                              ),
                              const SizedBox(height: KuralviSpacing.s4),
                              Text(
                                '$done / ${o.quantity} · Due ${o.deadline}',
                                style: KuralviTypography.caption,
                              ),
                              const SizedBox(height: KuralviSpacing.s8),
                              LinearProgressIndicator(
                                value: o.quantity > 0
                                    ? (done / o.quantity).clamp(0.0, 1.0)
                                    : 0,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }(),
              const SizedBox(height: KuralviSpacing.s16),
              FilledButton.icon(
                onPressed: () => context.push('/l/intake'),
                icon: const Icon(Icons.mic_rounded),
                label: const Text('+ New Order'),
              ),
            ],
          ),
        );
      },
    );
  }
}
