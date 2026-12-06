import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

enum _OrdersTab { active, completed, drafts }

_OrdersTab _tabFromQuery(String? raw) => switch (raw) {
  'drafts' => _OrdersTab.drafts,
  'completed' => _OrdersTab.completed,
  _ => _OrdersTab.active,
};

KuralviOrderStatus _statusFor(_OrdersTab tab) => switch (tab) {
  _OrdersTab.active => KuralviOrderStatus.active,
  _OrdersTab.completed => KuralviOrderStatus.completed,
  _OrdersTab.drafts => KuralviOrderStatus.draft,
};

/// Orders List screen: Active | Completed | Drafts.
class L12OrdersListScreen extends ConsumerStatefulWidget {
  const L12OrdersListScreen({this.initialTab, super.key});

  /// Optional `?tab=` query value: `active`, `completed` or `drafts`.
  final String? initialTab;

  @override
  ConsumerState<L12OrdersListScreen> createState() =>
      _L12OrdersListScreenState();
}

class _L12OrdersListScreenState extends ConsumerState<L12OrdersListScreen> {
  late _OrdersTab _tab = _tabFromQuery(widget.initialTab);

  @override
  void didUpdateWidget(covariant L12OrdersListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _tab = _tabFromQuery(widget.initialTab);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final ordersAsync = ref.watch(ordersProvider(_statusFor(_tab)));
    final filtered = ordersAsync.valueOrNull ?? const <Order>[];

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
              SegmentedTabItem(value: _OrdersTab.completed, label: 'Completed'),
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
            for (final o in filtered) _OrderCard(order: o),
          const SizedBox(height: KuralviSpacing.s8),
          PrimaryButton(
            onPressed: () => context.push('/l/intake'),
            icon: Icons.mic_rounded,
            label: '+ New Order',
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final o = order;
    final frac = o.quantity > 0
        ? (o.totalCompleted / o.quantity).clamp(0.0, 1.0)
        : 0.0;
    final due = '${o.deadline.day}/${o.deadline.month}/${o.deadline.year}';
    return Padding(
      padding: const EdgeInsets.only(bottom: KuralviSpacing.s12),
      child: SectionCard(
        padding: EdgeInsets.zero,
        child: InkWell(
          key: Key('l12_order_${o.id}'),
          onTap: () => context.push('/l/orders/${o.id}'),
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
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
                        '${o.id} · ${o.product} · ${o.quantity}',
                        style: KuralviTypography.subtitle,
                      ),
                    ),
                    const SizedBox(width: KuralviSpacing.s8),
                    StatusPill(
                      variant: switch (o.status) {
                        KuralviOrderStatus.completed => StatusPillVariant.done,
                        _ => StatusPillVariant.pending,
                      },
                      label: o.status.name,
                    ),
                  ],
                ),
                const SizedBox(height: KuralviSpacing.s4),
                Text(
                  '${o.totalCompleted} / ${o.quantity} · Due $due',
                  style: KuralviTypography.caption,
                ),
                const SizedBox(height: KuralviSpacing.s8),
                KProgressBar(value: frac),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
