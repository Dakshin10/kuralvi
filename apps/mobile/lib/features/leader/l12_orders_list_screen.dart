import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/features/leader/shared/order_progress.dart';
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
  Future<_OrdersListViewData>? _future;
  int _loadedRevision = -1;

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
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: KuralviColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(KuralviSpacing.radiusSheet),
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

  Widget _buildEmptyState({required bool noMatch}) {
    if (noMatch) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        title: "No order matches '${_query.trim()}'.",
        hint: 'Check the product name or order ID.',
      );
    }
    return switch (_tab) {
      _OrdersTab.active => EmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'No active orders',
        hint: 'Tap the mic and say the order.',
        actionLabel: 'Speak a new order',
        actionIcon: Icons.mic_rounded,
        onAction: () => context.push('/l/intake'),
        onActionLongPress: () => unawaited(_openManualOrderSheet()),
        actionKey: const Key('l12_speak_order_btn'),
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
    final revision = ref.watch(dataRevisionProvider);
    if (_future == null || revision != _loadedRevision) {
      _loadedRevision = revision;
      _future = _load();
    }
    final now = ref.watch(nowProvider)();

    return FutureBuilder<_OrdersListViewData>(
      future: _future,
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
        final searching = _query.trim().isNotEmpty;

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
              tooltip: _showSearch ? 'Close search' : 'Search orders',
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
          body: RefreshIndicator(
            color: KuralviColors.primary,
            onRefresh: () async {
              setState(() => _future = _load());
              await _future;
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: kuralviScreenPadding(context),
              children: [
                if (_showSearch) ...[
                  SearchBar(
                    key: const Key('l12_search_field'),
                    controller: _searchCtrl,
                    autoFocus: true,
                    hintText: 'Search by product or order ID',
                    leading: const Icon(Icons.search_rounded),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                  const SizedBox(height: KuralviSpacing.s12),
                ],
                SegmentedTabs<_OrdersTab>(
                  selected: _tab,
                  onChanged: (tab) => setState(() => _tab = tab),
                  items: [
                    SegmentedTabItem(
                      value: _OrdersTab.active,
                      label: 'Active ${active.length}',
                    ),
                    SegmentedTabItem(
                      value: _OrdersTab.completed,
                      label: 'Completed ${completed.length}',
                    ),
                    SegmentedTabItem(
                      value: _OrdersTab.drafts,
                      label: 'Drafts ${drafts.length}',
                    ),
                  ],
                ),
                const SizedBox(height: KuralviSpacing.s16),
                if (snapshot.hasError)
                  const EmptyState(
                    icon: Icons.cloud_off_rounded,
                    title: "Couldn't load orders",
                    hint: 'Pull down to try again.',
                  )
                else if (data == null)
                  const SkeletonRows(rows: 2, leading: false)
                else if (visible.isEmpty)
                  _buildEmptyState(
                    noMatch: searching && selectedList.isNotEmpty,
                  )
                else
                  for (final item in visible) _OrderCard(meta: item, now: now),
                if (_tab == _OrdersTab.active && visible.isNotEmpty)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      key: const Key('l12_manual_btn'),
                      onPressed: () => unawaited(_openManualOrderSheet()),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Add an order by typing'),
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

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.meta, required this.now});

  final _OrderCardMeta meta;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final status = KuralviStatus.of(context);
    final o = meta.order;
    final isBehind = orderIsBehind(meta.alerts);
    final isCompleted = o.status == KuralviOrderStatus.completed;
    final frac = o.quantity > 0
        ? (o.totalCompleted / o.quantity).clamp(0.0, 1.0)
        : 0.0;
    final days = daysLeft(o.deadline, now);
    final completedDaysAgo = o.completedAt == null
        ? 0
        : math.max(0, now.difference(o.completedAt!).inDays);
    final memberCount = o.allocations.length;
    final behindText =
        '${meta.alerts.length} '
        '${meta.alerts.length == 1 ? 'member' : 'members'} behind';

    final (
      StatusPillVariant pillVariant,
      String pillLabel,
    ) = switch (o.status) {
      KuralviOrderStatus.completed => (StatusPillVariant.done, 'Completed'),
      KuralviOrderStatus.draft => (StatusPillVariant.pending, 'Draft'),
      KuralviOrderStatus.active =>
        isBehind
            ? (StatusPillVariant.behind, 'Behind')
            : (StatusPillVariant.done, 'On track'),
    };

    final targetTab = isBehind ? 'progress' : 'allocation';
    final dueText = '${formatInr(meta.dueNow)} due';
    final semanticLabel = [
      o.product,
      'order ${o.id.replaceFirst('ORD-', '')}',
      '${o.totalCompleted} of ${o.quantity} ${o.unit}',
      '${o.completionPercent} percent',
      if (!isCompleted) daysLeftText(days, isTa: false),
      if (isBehind) behindText,
      if (isCompleted)
        'completed $completedDaysAgo days ago'
      else if (meta.dueNow > 0)
        '${formatInr(meta.dueNow).replaceFirst('₹', '')} rupees due',
    ].join(', ');

    return Padding(
      padding: const EdgeInsets.only(bottom: KuralviSpacing.s12),
      child: Semantics(
        button: true,
        label: semanticLabel,
        excludeSemantics: true,
        child: Material(
          color: KuralviColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
            side: const BorderSide(color: KuralviColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('l12_order_${o.id}'),
            onTap: () => context.push('/l/orders/${o.id}?tab=$targetTab'),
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
                          o.product,
                          style: KuralviTypography.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: KuralviSpacing.s8),
                      Flexible(
                        child: StatusPill(
                          variant: pillVariant,
                          label: pillLabel,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Flexible(
                        child: Text(o.id, style: KuralviTypography.caption),
                      ),
                      const SizedBox(width: KuralviSpacing.s4),
                      ItemSyncBadge(itemId: o.id),
                    ],
                  ),
                  const SizedBox(height: KuralviSpacing.s12),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: KuralviSpacing.s8,
                      children: [
                        Text(
                          '${o.totalCompleted} of ${o.quantity} ${o.unit}',
                          style: KuralviTypography.bodyMd.copyWith(
                            color: KuralviColors.textPrimary,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                        Text(
                          '${o.completionPercent}%',
                          style: KuralviTypography.subtitle.copyWith(
                            color: isBehind
                                ? status.warnText
                                : KuralviColors.primary,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: KuralviSpacing.s8),
                  KProgressBar(value: frac, isBehind: isBehind),
                  const SizedBox(height: KuralviSpacing.s12),
                  if (isCompleted)
                    Row(
                      children: [
                        Icon(
                          meta.allPaid
                              ? Icons.check_rounded
                              : Icons.schedule_rounded,
                          size: 18,
                          color: meta.allPaid
                              ? status.paidText
                              : KuralviColors.textSecondary,
                        ),
                        const SizedBox(width: KuralviSpacing.s4),
                        Expanded(
                          child: Text(
                            meta.allPaid
                                ? 'Completed $completedDaysAgo days ago, '
                                      'all members paid'
                                : 'Completed $completedDaysAgo days ago, '
                                      '$dueText',
                            style: KuralviTypography.bodyMd,
                          ),
                        ),
                      ],
                    )
                  else
                    Wrap(
                      spacing: KuralviSpacing.s16,
                      runSpacing: KuralviSpacing.s4,
                      children: [
                        _Fact(
                          icon: Icons.calendar_today_outlined,
                          text: daysLeftText(days, isTa: false),
                        ),
                        _Fact(
                          icon: Icons.people_outline_rounded,
                          text: '$memberCount members',
                        ),
                        _Fact(
                          // The rupee sign is the icon.
                          text: dueText,
                          color: meta.dueNow > 0
                              ? status.oweText
                              : KuralviColors.textSecondary,
                          bold: meta.dueNow > 0,
                        ),
                      ],
                    ),
                  if (isBehind) ...[
                    const SizedBox(height: KuralviSpacing.s4),
                    _Fact(
                      icon: Icons.warning_amber_rounded,
                      text: behindText,
                      color: status.warnText,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Plain fact: optional small leading icon + text. Not a chip.
class _Fact extends StatelessWidget {
  const _Fact({
    required this.text,
    this.icon,
    this.color = KuralviColors.textSecondary,
    this.bold = false,
  });

  final IconData? icon;
  final String text;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: color),
          const SizedBox(width: KuralviSpacing.s4),
        ],
        Flexible(
          child: Text(
            text,
            style: KuralviTypography.bodyMd.copyWith(
              color: color,
              fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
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
