import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/item_sync_badge.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

enum _OrdersTab { active, completed, drafts }

_OrdersTab _tabFromQuery(String? raw) => switch (raw) {
  'drafts' => _OrdersTab.drafts,
  'completed' => _OrdersTab.completed,
  _ => _OrdersTab.active,
};

final class _OrderCardMeta {
  const _OrderCardMeta({
    required this.order,
    required this.alerts,
    required this.dueNow,
    required this.allPaid,
  });

  final Order order;
  final List<OrderDelayAlert> alerts;
  final int dueNow;
  final bool allPaid;
}

final class _OrdersListViewData {
  const _OrdersListViewData({
    required this.active,
    required this.completed,
    required this.drafts,
  });

  final List<_OrderCardMeta> active;
  final List<_OrderCardMeta> completed;
  final List<_OrderCardMeta> drafts;
}

String _formatRupeesIndian(int amount) {
  final negative = amount < 0;
  final digits = amount.abs().toString();
  if (digits.length <= 3) return '${negative ? '-' : ''}₹$digits';
  final lastThree = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  final groups = <String>[];
  while (rest.length > 2) {
    groups.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) groups.insert(0, rest);
  return '${negative ? '-' : ''}₹${groups.join(',')},$lastThree';
}

/// Orders List screen: Active | Completed | Drafts with counts, search, rich
/// order cards, and voice/manual order creation.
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
  bool _showSearch = false;
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void didUpdateWidget(covariant L12OrdersListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _tab = _tabFromQuery(widget.initialTab);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<_OrdersListViewData> _load() async {
    final repo = ref.read(kuralviRepositoryProvider);
    final orders = await repo.getOrders();

    final active = <_OrderCardMeta>[];
    final completed = <_OrderCardMeta>[];
    final drafts = <_OrderCardMeta>[];

    for (final order in orders) {
      final alerts = order.status == KuralviOrderStatus.active
          ? await repo.delayAlerts(order.id)
          : const <OrderDelayAlert>[];
      final summary = await repo.getOrderPayoutSummary(order.id);
      final payments = await repo.getPayments(orderId: order.id);
      final hasDue = payments.any((p) => p.status == PaymentStatus.due);
      final meta = _OrderCardMeta(
        order: order,
        alerts: alerts,
        dueNow: summary.dueNow,
        allPaid: !hasDue,
      );
      switch (order.status) {
        case KuralviOrderStatus.active:
          active.add(meta);
        case KuralviOrderStatus.completed:
          completed.add(meta);
        case KuralviOrderStatus.draft:
          drafts.add(meta);
      }
    }

    return _OrdersListViewData(
      active: active,
      completed: completed,
      drafts: drafts,
    );
  }

  Future<void> _openManualOrderSheet() async {
    final created = await showModalBottomSheet<Order>(
      context: context,
      isScrollControlled: true,
      backgroundColor: KuralviColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(KuralviSpacing.radiusHeaderBottom),
        ),
      ),
      builder: (_) => const _ManualOrderSheet(),
    );

    if (created != null && mounted) {
      unawaited(context.push('/l/orders/${created.id}?tab=allocation'));
    }
  }

  List<_OrderCardMeta> _applySearch(List<_OrderCardMeta> items) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items
        .where(
          (m) =>
              m.order.product.toLowerCase().contains(q) ||
              m.order.id.toLowerCase().contains(q),
        )
        .toList(growable: false);
  }

  Widget _buildEmptyState() {
    return switch (_tab) {
      _OrdersTab.active => const EmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'No active orders',
        hint: 'Tap below to speak a new order for your group.',
      ),
      _OrdersTab.completed => const EmptyState(
        icon: Icons.check_circle_outline_rounded,
        title: 'No completed orders',
        hint: 'Finished orders and payout summaries appear here.',
      ),
      _OrdersTab.drafts => const EmptyState(
        icon: Icons.drafts_outlined,
        title: 'No drafts',
        hint: 'Orders you save without assigning appear here.',
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    ref.watch(dataRevisionProvider);
    final now = ref.watch(nowProvider)();

    return FutureBuilder<_OrdersListViewData>(
      future: _load(),
      builder: (context, snapshot) {
        final data = snapshot.data;
        final active = data?.active ?? const <_OrderCardMeta>[];
        final completed = data?.completed ?? const <_OrderCardMeta>[];
        final drafts = data?.drafts ?? const <_OrderCardMeta>[];

        final selectedList = switch (_tab) {
          _OrdersTab.active => active,
          _OrdersTab.completed => completed,
          _OrdersTab.drafts => drafts,
        };
        final visible = _applySearch(selectedList);

        return KuralviPageScaffold(
          title: l10n.l12Title,
          spokenSummary:
              '${active.length} active, ${completed.length} completed, '
              '${drafts.length} draft orders',
          isTabRoot: true,
          extraActions: [
            IconButton(
              key: const Key('l12_search_btn'),
              onPressed: () {
                setState(() {
                  _showSearch = !_showSearch;
                  if (!_showSearch) {
                    _searchCtrl.clear();
                    _query = '';
                  }
                });
              },
              tooltip: 'Search orders',
              constraints: const BoxConstraints(
                minWidth: KuralviSpacing.minTouchTarget,
                minHeight: KuralviSpacing.minTouchTarget,
              ),
              icon: Icon(
                _showSearch ? Icons.close_rounded : Icons.search_rounded,
                color: KuralviColors.onPrimary,
              ),
            ),
          ],
          body: ListView(
            padding: kuralviScreenPadding(context),
            children: [
              if (_showSearch) ...[
                TextField(
                  key: const Key('l12_search_field'),
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'Search by product or order ID',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s12),
              ],
              SegmentedTabs<_OrdersTab>(
                selected: _tab,
                onChanged: (tab) => setState(() => _tab = tab),
                items: [
                  SegmentedTabItem(
                    value: _OrdersTab.active,
                    label: 'Active (${active.length})',
                  ),
                  SegmentedTabItem(
                    value: _OrdersTab.completed,
                    label: 'Completed (${completed.length})',
                  ),
                  SegmentedTabItem(
                    value: _OrdersTab.drafts,
                    label: 'Drafts (${drafts.length})',
                  ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s12),
              if (visible.isEmpty)
                _buildEmptyState()
              else
                for (final item in visible)
                  _OrderCard(meta: item, now: now),
              const SizedBox(height: KuralviSpacing.s8),
              GestureDetector(
                onLongPress: () => unawaited(_openManualOrderSheet()),
                child: PrimaryButton(
                  key: const Key('l12_speak_order_btn'),
                  onPressed: () => context.push('/l/intake'),
                  icon: Icons.mic_rounded,
                  label: 'Speak a new order',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.meta, required this.now});

  final _OrderCardMeta meta;
  final DateTime now;

  (IconData, Color) _productIcon(String product) {
    final lower = product.toLowerCase();
    if (lower.contains('basket')) {
      return (Icons.shopping_basket_outlined, KuralviColors.tintSand);
    }
    if (lower.contains('mask')) {
      return (Icons.masks_outlined, KuralviColors.tintSky);
    }
    if (lower.contains('bag') || lower.contains('jute')) {
      return (Icons.shopping_bag_outlined, KuralviColors.tintPeach);
    }
    return (Icons.inventory_2_outlined, KuralviColors.tintMint);
  }

  String _dueText(int due) => '${_formatRupeesIndian(due)} due';

  @override
  Widget build(BuildContext context) {
    final o = meta.order;
    final hasAlerts = meta.alerts.isNotEmpty;
    final isCompleted = o.status == KuralviOrderStatus.completed;
    final frac = o.quantity > 0
        ? (o.totalCompleted / o.quantity).clamp(0.0, 1.0)
        : 0.0;
    final daysLeft = math.max(0, o.deadline.difference(now).inDays);
    final completedDaysAgo = o.completedAt == null
        ? 0
        : math.max(0, now.difference(o.completedAt!).inDays);
    final (icon, iconBg) = _productIcon(o.product);

    final (StatusPillVariant pillVariant, String pillLabel) =
        switch (o.status) {
          KuralviOrderStatus.completed => (
            StatusPillVariant.done,
            'Completed',
          ),
          KuralviOrderStatus.draft => (StatusPillVariant.pending, 'Draft'),
          KuralviOrderStatus.active =>
            hasAlerts
                ? (StatusPillVariant.behind, 'Behind')
                : (StatusPillVariant.done, 'On track'),
        };

    final targetTab = hasAlerts ? 'progress' : 'allocation';

    final card = SectionCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        key: Key('l12_order_${o.id}'),
        onTap: () => context.push('/l/orders/${o.id}?tab=$targetTab'),
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(KuralviSpacing.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Row 1: product icon + name/ID + status pill
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: iconBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            icon,
                            size: 20,
                            color: KuralviColors.primary,
                          ),
                        ),
                        const SizedBox(width: KuralviSpacing.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                o.product,
                                style: KuralviTypography.subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      o.id,
                                      style: KuralviTypography.caption,
                                    ),
                                  ),
                                  const SizedBox(width: KuralviSpacing.s4),
                                  ItemSyncBadge(itemId: o.id),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: KuralviSpacing.s8),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 140),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: StatusPill(
                              variant: pillVariant,
                              label: pillLabel,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: KuralviSpacing.s12),

                    // Row 2: completed / quantity + percent + KProgressBar
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: KuralviSpacing.s8,
                        runSpacing: 2,
                        children: [
                          Text(
                            '${o.totalCompleted} / ${o.quantity} ${o.unit}',
                            style: KuralviTypography.label.copyWith(
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(
                            '${o.completionPercent}%',
                            style: KuralviTypography.label.copyWith(
                              fontWeight: FontWeight.w700,
                              color: hasAlerts
                                  ? KuralviColors.accent
                                  : KuralviColors.primary,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: KuralviSpacing.s4),
                    KProgressBar(value: frac, isBehind: hasAlerts),
                    const SizedBox(height: KuralviSpacing.s12),

                    // Row 3: completed summary or 3 small info chips
                    if (isCompleted)
                      Text(
                        'Completed $completedDaysAgo days ago · '
                        '${meta.allPaid ? 'all paid ✓' : 'due'}'
                            .replaceFirst(
                              'due',
                              _dueText(meta.dueNow),
                            ),
                        style: KuralviTypography.caption,
                      )
                    else
                      Wrap(
                        spacing: KuralviSpacing.s8,
                        runSpacing: KuralviSpacing.s4,
                        children: [
                          _InfoChip(
                            icon: Icons.calendar_today_outlined,
                            label: '$daysLeft days left',
                          ),
                          _InfoChip(
                            icon: Icons.people_outline_rounded,
                            label: '${o.allocations.length} members',
                          ),
                          _InfoChip(
                            icon: Icons.currency_rupee_rounded,
                            label: '${_formatRupeesIndian(meta.dueNow)} due',
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              if (hasAlerts)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KuralviSpacing.s16,
                    vertical: KuralviSpacing.s8,
                  ),
                  decoration: BoxDecoration(
                    color: KuralviColors.accentLight,
                    border: Border(
                      top: BorderSide(
                        color: KuralviColors.accent.withValues(alpha: 0.35),
                      ),
                    ),
                  ),
                  child: Text(
                    '${meta.alerts.length} '
                    '${meta.alerts.length == 1 ? 'member' : 'members'} behind',
                    style: KuralviTypography.caption.copyWith(
                      color: KuralviColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: KuralviSpacing.s12),
      child: isCompleted ? Opacity(opacity: 0.78, child: card) : card,
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: KuralviSpacing.s8,
        vertical: KuralviSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: KuralviColors.background,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
        border: Border.all(color: KuralviColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: KuralviColors.textSecondary),
          const SizedBox(width: KuralviSpacing.s4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: KuralviTypography.caption.copyWith(
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ManualOrderSheet extends ConsumerStatefulWidget {
  const _ManualOrderSheet();

  @override
  ConsumerState<_ManualOrderSheet> createState() => _ManualOrderSheetState();
}

class _ManualOrderSheetState extends ConsumerState<_ManualOrderSheet> {
  final _productCtrl = TextEditingController(text: 'Jute Bags (Handicraft)');
  final _qtyCtrl = TextEditingController(text: '100');
  final _daysCtrl = TextEditingController(text: '14');
  final _rateCtrl = TextEditingController(text: '70');
  final _buyerCtrl = TextEditingController();

  @override
  void dispose() {
    _productCtrl.dispose();
    _qtyCtrl.dispose();
    _daysCtrl.dispose();
    _rateCtrl.dispose();
    _buyerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        KuralviSpacing.screenPadding,
        KuralviSpacing.s16,
        KuralviSpacing.screenPadding,
        MediaQuery.viewInsetsOf(context).bottom + KuralviSpacing.s24,
      ),
      child: SingleChildScrollView(
        child: Column(
          key: const Key('l12_manual_order_sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('New order (manual)', style: KuralviTypography.title),
            const SizedBox(height: KuralviSpacing.s12),
            TextField(
              key: const Key('l12_manual_product'),
              controller: _productCtrl,
              decoration: const InputDecoration(labelText: 'Product'),
            ),
            const SizedBox(height: KuralviSpacing.s12),
            TextField(
              key: const Key('l12_manual_qty'),
              controller: _qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Quantity'),
            ),
            const SizedBox(height: KuralviSpacing.s12),
            TextField(
              key: const Key('l12_manual_days'),
              controller: _daysCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Deadline (days)'),
            ),
            const SizedBox(height: KuralviSpacing.s12),
            TextField(
              key: const Key('l12_manual_rate'),
              controller: _rateCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Member rate (₹)'),
            ),
            const SizedBox(height: KuralviSpacing.s12),
            TextField(
              key: const Key('l12_manual_buyer'),
              controller: _buyerCtrl,
              decoration: const InputDecoration(labelText: 'Buyer (optional)'),
            ),
            const SizedBox(height: KuralviSpacing.s16),
            PrimaryButton(
              key: const Key('l12_manual_create_btn'),
              label: 'Create order',
              onPressed: () async {
                final product = _productCtrl.text.trim().isEmpty
                    ? 'Jute Bags (Handicraft)'
                    : _productCtrl.text.trim();
                final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 100;
                final days = int.tryParse(_daysCtrl.text.trim()) ?? 14;
                final rate = int.tryParse(_rateCtrl.text.trim()) ?? 70;
                final now = ref.read(nowProvider)();
                final order = await ref
                    .read(kuralviRepositoryProvider)
                    .createOrder(
                      Order(
                        id: '',
                        product: product,
                        productTa: product,
                        quantity: math.max(1, qty),
                        unit: 'bags',
                        ratePerUnit: math.max(1, rate),
                        buyerName: _buyerCtrl.text.trim(),
                        buyerPricePerUnit: math.max(1, rate) * 2,
                        createdAt: now,
                        deadline: now.add(Duration(days: math.max(1, days))),
                        status: KuralviOrderStatus.active,
                        allocations: const <Allocation>[],
                        createdVia: OrderSource.manual,
                      ),
                    );
                ref.read(dataRevisionProvider.notifier).state += 1;
                if (context.mounted) {
                  Navigator.of(context).pop(order);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
