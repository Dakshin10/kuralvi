import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/data/repositories/skill_inference.dart';
import 'package:kuralvi_mobile/features/leader/order_detail/allocation_math.dart';
import 'package:kuralvi_mobile/features/leader/order_detail/allocation_tab.dart';
import 'package:kuralvi_mobile/features/leader/order_detail/details_tab.dart';
import 'package:kuralvi_mobile/features/leader/order_detail/order_summary_card.dart';
import 'package:kuralvi_mobile/features/leader/order_detail/progress_math.dart';
import 'package:kuralvi_mobile/features/leader/order_detail/progress_tab.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';
import 'package:kuralvi_mobile/widgets/leader_ui_chrome.dart';

enum OrderDetailTab { allocation, progress, details }

OrderDetailTab orderDetailTabFromQuery(String? raw) => switch (raw) {
  'progress' => OrderDetailTab.progress,
  'details' => OrderDetailTab.details,
  _ => OrderDetailTab.allocation,
};

enum _MenuAction { edit, cancel, share }

/// Order Detail for repository orders: header, summary card, three tabs and
/// the sticky Approve / Notify bar on the Allocation tab.
class RepoOrderDetailView extends ConsumerStatefulWidget {
  const RepoOrderDetailView({
    required this.order,
    required this.members,
    required this.alerts,
    this.initialTab,
    super.key,
  });

  final Order order;
  final List<Member> members;
  final List<OrderDelayAlert> alerts;
  final String? initialTab;

  @override
  ConsumerState<RepoOrderDetailView> createState() =>
      _RepoOrderDetailViewState();
}

class _RepoOrderDetailViewState extends ConsumerState<RepoOrderDetailView> {
  late OrderDetailTab _tab = orderDetailTabFromQuery(widget.initialTab);
  AllocationMode _mode = AllocationMode.auto;

  /// Allocation the leader is working on, and the source it came from.
  List<Allocation> _lines = const <Allocation>[];
  List<Allocation> _baseline = const <Allocation>[];
  int _editRevision = 0;
  bool _busy = false;

  @override
  void didUpdateWidget(covariant RepoOrderDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _tab = orderDetailTabFromQuery(widget.initialTab);
    }
  }

  Order get _order => widget.order;

  int _daysLeft() => daysLeftUntil(_order.deadline, ref.read(nowProvider)());

  /// Keeps the working copy in step with the saved or suggested allocation.
  void _syncSource(List<Allocation> source) {
    if (!sameAllocation(source, _baseline)) {
      _baseline = source;
      _lines = source;
      _editRevision += 1;
    }
  }

  void _setLines(List<Allocation> next, {bool refreshFields = false}) {
    setState(() {
      _lines = next;
      if (refreshFields) _editRevision += 1;
    });
  }

  Future<void> _suggest() async {
    final order = _order;
    final suggested = await ref
        .read(kuralviRepositoryProvider)
        .suggestAllocation(
          order.quantity,
          _daysLeft() > 0 ? _daysLeft() : 14,
          product: order.product,
        );
    if (!mounted) return;
    final current = ref.read(suggestedAllocationsByOrderProvider);
    ref.read(suggestedAllocationsByOrderProvider.notifier).state =
        <String, List<Allocation>>{...current, order.id: suggested};
  }

  void _onModeChanged(AllocationMode mode) {
    if (mode == _mode) return;
    setState(() => _mode = mode);
    if (mode == AllocationMode.auto) unawaited(_suggest());
  }

  Future<void> _addMember() async {
    final skill = inferSkillForProduct(_order.product);
    final taken = {for (final l in _lines) l.memberId};
    final free = widget.members
        .where((m) => m.role == MemberRole.member && !taken.contains(m.id))
        .toList(growable: false);
    final matching = skill == null
        ? free
        : free.where((m) => m.skills.contains(skill)).toList(growable: false);
    final choices = matching.isEmpty ? free : matching;

    final picked = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      backgroundColor: KuralviColors.surface,
      builder: (sheetCtx) => SafeArea(
        child: ListView(
          key: const Key('od_picker'),
          shrinkWrap: true,
          padding: const EdgeInsets.all(KuralviSpacing.s16),
          children: [
            Text(
              skill == null
                  ? 'Add member'
                  : 'Add member · ${skill[0].toUpperCase()}${skill.substring(1)}',
              style: KuralviTypography.title,
            ),
            const SizedBox(height: KuralviSpacing.s8),
            if (choices.isEmpty)
              const Padding(
                padding: EdgeInsets.all(KuralviSpacing.s16),
                child: Text('Every member is already assigned.'),
              ),
            for (final m in choices)
              ListTile(
                key: Key('od_pick_${m.id}'),
                leading: MemberAvatar(name: m.name, size: 40),
                title: Text(m.name),
                subtitle: Text(m.skills.join(', ')),
                onTap: () => Navigator.of(sheetCtx).pop(m.id),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    _setLines(addMember(_lines, picked), refreshFields: true);
  }

  Future<void> _approve() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final order = _order;
      final repo = ref.read(kuralviRepositoryProvider);
      await repo.saveAllocation(order.id, [
        for (final l in _lines)
          if (l.assigned > 0) l,
      ]);
      final suggestions = Map<String, List<Allocation>>.from(
        ref.read(suggestedAllocationsByOrderProvider),
      )..remove(order.id);
      ref.read(suggestedAllocationsByOrderProvider.notifier).state =
          suggestions;
      ref.read(notifiedOrdersProvider.notifier).state = {
        ...ref.read(notifiedOrdersProvider),
      }..remove(order.id);
      ref.read(dataRevisionProvider.notifier).state += 1;
      unawaited(speakUiSummary(ref, 'Allocation approved'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _notify() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final count = await ref
          .read(kuralviRepositoryProvider)
          .notifyAssignedMembers(_order.id);
      ref.read(notifiedOrdersProvider.notifier).state = {
        ...ref.read(notifiedOrdersProvider),
        _order.id,
      };
      ref.read(dataRevisionProvider.notifier).state += 1;
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$count members notified')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _onMenu(_MenuAction action) async {
    switch (action) {
      case _MenuAction.edit:
        if (_tab == OrderDetailTab.details) {
          await _editDetails();
        } else {
          setState(() {
            _tab = OrderDetailTab.allocation;
            _mode = AllocationMode.manual;
          });
        }
      case _MenuAction.share:
        await Clipboard.setData(ClipboardData(text: _summaryText()));
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Order summary copied')));
      case _MenuAction.cancel:
        await _confirmCancel();
    }
  }

  Future<void> _editDetails() async {
    final edited = await showEditOrderSheet(context, _order);
    if (edited == null || !mounted) return;
    final price = edited.buyerPricePerUnit;
    final rate = edited.ratePerUnit;
    await ref
        .read(kuralviRepositoryProvider)
        .updateOrder(
          _order.copyWith(
            buyerName: edited.buyerName,
            buyerPricePerUnit: price != null && price > 0 ? price : null,
            ratePerUnit: rate != null && rate > 0 ? rate : null,
            notes: edited.notes,
          ),
        );
    ref.read(dataRevisionProvider.notifier).state += 1;
  }

  Future<void> _complete() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final done = await ref
          .read(kuralviRepositoryProvider)
          .completeOrder(_order.id);
      ref.read(dataRevisionProvider.notifier).state += 1;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            done ? '${_order.id} marked completed' : 'Work is not finished yet',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _summaryText() {
    final o = _order;
    return '${o.id}: ${o.product}, ${o.quantity} ${o.unit}, '
        'due ${formatShortDate(o.deadline)}. '
        '${o.totalAssigned} ${o.unit} assigned to '
        '${o.allocations.where((a) => a.assigned > 0).length} members.';
  }

  Future<void> _confirmCancel() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text('Cancel ${_order.id}?'),
        content: const Text(
          'The order is removed from the group. This cannot be undone.',
        ),
        actions: [
          TextButton(
            key: const Key('od_cancel_keep'),
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Keep order'),
          ),
          TextButton(
            key: const Key('od_cancel_confirm'),
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Cancel order'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final removed = await ref
        .read(kuralviRepositoryProvider)
        .cancelOrder(_order.id);
    if (!mounted) return;
    if (!removed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Work has already started, so it cannot be cancelled'),
        ),
      );
      return;
    }
    ref.read(dataRevisionProvider.notifier).state += 1;
    context.go('/l/orders');
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/l/orders');
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    final suggestion = ref.watch(suggestedAllocationsByOrderProvider)[order.id];
    final hasSuggestion = suggestion != null && suggestion.isNotEmpty;
    final notified = ref.watch(notifiedOrdersProvider).contains(order.id);
    _syncSource(hasSuggestion ? suggestion : order.allocations);

    final dirty = !sameAllocation(_lines, _baseline);
    final completed = order.status == KuralviOrderStatus.completed;
    final needsApproval = hasSuggestion || dirty;
    final daysLeft = _daysLeft();
    final summary = summarizeAllocation(_lines, order.quantity);
    final status = resolveStatusLabel(
      order.status,
      hasPendingSuggestion: hasSuggestion,
    );

    return Scaffold(
      backgroundColor: KuralviColors.primary,
      appBar: KuralviHeader(
        title: order.id,
        extraBottomPadding: 6,
        showBack: true,
        onBackPressed: _back,
        extraActions: [
          PopupMenuButton<_MenuAction>(
            key: const Key('od_menu'),
            icon: const Icon(
              Icons.more_vert_rounded,
              color: KuralviColors.onPrimary,
            ),
            onSelected: (a) => unawaited(_onMenu(a)),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: _MenuAction.edit,
                child: Text('Edit', key: Key('od_menu_edit')),
              ),
              PopupMenuItem(
                value: _MenuAction.cancel,
                child: Text('Cancel order', key: Key('od_menu_cancel')),
              ),
              PopupMenuItem(
                value: _MenuAction.share,
                child: Text('Share summary', key: Key('od_menu_share')),
              ),
            ],
          ),
        ],
      ),
      body: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: Material(
          color: KuralviColors.surface,
          child: Column(
            children: [
              if (!ref.watch(onlineConnectivityProvider))
                OfflineBanner(onTap: () => context.push('/offline')),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(KuralviSpacing.screenPadding),
                  children: [
                    OrderSummaryCard(
                      order: order,
                      daysLeft: daysLeft,
                      status: status,
                    ),
                    const SizedBox(height: KuralviSpacing.s12),
                    KuralviUnderlineTabs<OrderDetailTab>(
                      selected: _tab,
                      onChanged: (t) => setState(() => _tab = t),
                      items: const [
                        KuralviUnderlineTabItem(
                          value: OrderDetailTab.allocation,
                          label: 'Allocation',
                        ),
                        KuralviUnderlineTabItem(
                          value: OrderDetailTab.progress,
                          label: 'Progress',
                        ),
                        KuralviUnderlineTabItem(
                          value: OrderDetailTab.details,
                          label: 'Details',
                        ),
                      ],
                    ),
                const SizedBox(height: KuralviSpacing.s12),
                switch (_tab) {
                  OrderDetailTab.allocation => AllocationTab(
                    order: order,
                    lines: _lines,
                    members: widget.members,
                    mode: _mode,
                    daysLeft: daysLeft,
                    editRevision: _editRevision,
                    onModeChanged: _onModeChanged,
                    onStep: (id, delta) => _setLines(
                      adjustUnits(_lines, id, delta),
                      refreshFields: true,
                    ),
                    onSetUnits: (id, units) =>
                        _setLines(setUnits(_lines, id, units)),
                    onAddMember: () => unawaited(_addMember()),
                    onSuggest: () => unawaited(_suggest()),
                  ),
                  OrderDetailTab.progress => ProgressTab(
                    order: order,
                    members: widget.members,
                    alerts: widget.alerts,
                    onOpenAllocation: () =>
                        setState(() => _tab = OrderDetailTab.allocation),
                  ),
                  OrderDetailTab.details => DetailsTab(
                    order: order,
                    percentDone: computePace(
                      order,
                      ref.read(nowProvider)(),
                    ).percent,
                    busy: _busy,
                    onComplete: () => unawaited(_complete()),
                  ),
                },
              ],
            ),
          ),
        ],
      ),
        ),
      ),
      bottomNavigationBar: _tab == OrderDetailTab.allocation && !completed
          ? _StickyBar(
              needsApproval: needsApproval,
              notified: notified,
              busy: _busy,
              canApprove:
                  summary.memberCount > 0 && summary.fit != AllocationFit.over,
              hasAssignment: order.totalAssigned > 0,
              onApprove: () => unawaited(_approve()),
              onNotify: () => unawaited(_notify()),
            )
          : null,
    );
  }
}

class _StickyBar extends StatelessWidget {
  const _StickyBar({
    required this.needsApproval,
    required this.notified,
    required this.busy,
    required this.canApprove,
    required this.hasAssignment,
    required this.onApprove,
    required this.onNotify,
  });

  final bool needsApproval;
  final bool notified;
  final bool busy;
  final bool canApprove;
  final bool hasAssignment;
  final VoidCallback onApprove;
  final VoidCallback onNotify;

  @override
  Widget build(BuildContext context) {
    final Widget button;
    if (needsApproval) {
      button = PrimaryButton(
        key: const Key('od_approve_btn'),
        icon: Icons.check_rounded,
        label: 'Approve allocation',
        isLoading: busy,
        onPressed: busy || !canApprove ? null : onApprove,
      );
    } else if (!hasAssignment) {
      return const SizedBox.shrink();
    } else {
      button = PrimaryButton(
        key: const Key('od_notify_btn'),
        icon: notified ? Icons.done_all_rounded : Icons.send_rounded,
        label: notified ? 'Members notified' : 'Notify members',
        isLoading: busy,
        onPressed: busy || notified ? null : onNotify,
      );
    }
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        decoration: const BoxDecoration(
          color: KuralviColors.surface,
          border: Border(top: BorderSide(color: KuralviColors.border)),
        ),
        child: button,
      ),
    );
  }
}
