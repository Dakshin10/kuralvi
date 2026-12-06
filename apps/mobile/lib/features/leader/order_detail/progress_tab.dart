import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/features/leader/order_detail/order_summary_card.dart';
import 'package:kuralvi_mobile/features/leader/order_detail/progress_math.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/item_sync_badge.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

String _dotted(String name) => name.endsWith('.') ? name : '$name.';

String _alertBody(OrderDelayAlert a, String unit) {
  final move = a.suggestedTargetMemberName == null
      ? ''
      : ' Move ${a.suggestedTransferUnits} $unit to '
            '${_dotted(a.suggestedTargetMemberName!)}?';
  return '${_dotted(a.memberName)} is behind by ${a.behindUnits} $unit.$move';
}

/// Progress tab: production card, per-member progress, delay alerts and the
/// assisted-entry shortcut.
class ProgressTab extends ConsumerStatefulWidget {
  const ProgressTab({
    required this.order,
    required this.members,
    required this.alerts,
    required this.onOpenAllocation,
    super.key,
  });

  final Order order;
  final List<Member> members;
  final List<OrderDelayAlert> alerts;
  final VoidCallback onOpenAllocation;

  @override
  ConsumerState<ProgressTab> createState() => _ProgressTabState();
}

class _ProgressTabState extends ConsumerState<ProgressTab> {
  bool _showMore = false;

  Order get _order => widget.order;

  String _nameOf(String id) {
    for (final m in widget.members) {
      if (m.id == id) return m.name;
    }
    return id;
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _remind(OrderDelayAlert alert) async {
    await ref
        .read(kuralviRepositoryProvider)
        .sendReminder(orderId: _order.id, memberId: alert.memberId);
    ref.read(dataRevisionProvider.notifier).state += 1;
    if (!mounted) return;
    _snack('Reminder sent to ${alert.memberName}');
  }

  Future<void> _viewSuggestion(OrderDelayAlert alert) async {
    final toId = alert.suggestedTargetMemberId;
    if (toId == null) {
      _snack('No on-track member can take this work yet');
      return;
    }
    final from = _order.allocations.firstWhere(
      (a) => a.memberId == alert.memberId,
    );
    final to = _order.allocations.firstWhere((a) => a.memberId == toId);
    final units = alert.suggestedTransferUnits;

    final apply = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      backgroundColor: KuralviColors.surface,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          key: const Key('od_suggestion_sheet'),
          padding: const EdgeInsets.all(KuralviSpacing.s16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Move $units ${_order.unit}',
                style: KuralviTypography.title,
              ),
              const SizedBox(height: KuralviSpacing.s12),
              Text(
                '${alert.memberName}: ${from.assigned} → '
                '${from.assigned - units} ${_order.unit}',
                key: const Key('od_sugg_from'),
                style: KuralviTypography.body,
              ),
              const SizedBox(height: KuralviSpacing.s8),
              Text(
                '${alert.suggestedTargetMemberName}: ${to.assigned} → '
                '${to.assigned + units} ${_order.unit}',
                key: const Key('od_sugg_to'),
                style: KuralviTypography.body,
              ),
              const SizedBox(height: KuralviSpacing.s16),
              PrimaryButton(
                key: const Key('od_apply_btn'),
                icon: Icons.check_rounded,
                label: 'Apply',
                onPressed: () => Navigator.of(sheetCtx).pop(true),
              ),
              TextButton(
                onPressed: () => Navigator.of(sheetCtx).pop(false),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
    if (apply != true || !mounted) return;

    try {
      await ref
          .read(kuralviRepositoryProvider)
          .applyReassignment(
            orderId: _order.id,
            fromMemberId: alert.memberId,
            toMemberId: toId,
            units: units,
          );
      // The repository rejects invalid moves with ArgumentError; show its text.
    } on ArgumentError catch (e) {
      // ignore: avoid_catching_errors (repository signals invalid moves this way)
      if (mounted) _snack('${e.message}');
      return;
    }
    ref.read(dataRevisionProvider.notifier).state += 1;
    if (!mounted) return;
    _snack('Work moved. Both members notified.');
  }

  Future<void> _showHistory(Allocation line) async {
    final member = widget.members.where((m) => m.id == line.memberId);
    final name = _nameOf(line.memberId);
    final phone = member.isEmpty ? '' : member.first.phone;
    final reports = await ref
        .read(kuralviRepositoryProvider)
        .getProgressReports(orderId: _order.id, memberId: line.memberId);
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: KuralviColors.surface,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          key: const Key('od_history_sheet'),
          padding: const EdgeInsets.all(KuralviSpacing.s16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(name, style: KuralviTypography.title),
              const SizedBox(height: KuralviSpacing.s4),
              Text(
                '${line.completed} / ${line.assigned} ${_order.unit}',
                style: KuralviTypography.caption,
              ),
              const SizedBox(height: KuralviSpacing.s12),
              if (reports.isEmpty)
                const Text('No reports yet.', style: KuralviTypography.body),
              for (final r in reports)
                Padding(
                  padding: const EdgeInsets.only(bottom: KuralviSpacing.s12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 56,
                        child: Text(
                          formatShortDate(r.reportedAt),
                          style: KuralviTypography.caption,
                        ),
                      ),
                      Text(
                        '+${r.units} ${_order.unit}',
                        style: KuralviTypography.subtitle,
                      ),
                      const SizedBox(width: KuralviSpacing.s4),
                      ItemSyncBadge(itemId: r.id),
                      const SizedBox(width: KuralviSpacing.s12),
                      Expanded(
                        child: Text(
                          r.transcript,
                          style: KuralviTypography.body,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: KuralviSpacing.s8),
              SecondaryButton(
                key: const Key('od_call_btn'),
                icon: Icons.call_rounded,
                label: 'Call',
                // Copies the number: no dialer plugin (url_launcher) is in
                // the app yet.
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: phone));
                  if (!sheetCtx.mounted) return;
                  ScaffoldMessenger.of(sheetCtx).showSnackBar(
                    SnackBar(content: Text('Number copied: $phone')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _alertActions(OrderDelayAlert a, {required bool primary}) {
    final id = primary ? '' : '_${a.memberId}';
    return Wrap(
      spacing: KuralviSpacing.s8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        OutlinedButton(
          key: Key('od_view_suggestion${id.isEmpty ? '_btn' : id}'),
          style: OutlinedButton.styleFrom(
            backgroundColor: KuralviColors.surface,
          ),
          onPressed: () => unawaited(_viewSuggestion(a)),
          child: const Text('View suggestion'),
        ),
        TextButton(
          key: Key('od_remind${id.isEmpty ? '_btn' : id}'),
          onPressed: () => unawaited(_remind(a)),
          child: Text('Remind ${a.memberName.split(' ').first}'),
        ),
      ],
    );
  }

  Widget _buildAlerts() {
    final alerts = widget.alerts;
    if (alerts.isEmpty) return const SizedBox.shrink();
    final first = alerts.first;
    final extra = alerts.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: const Key('od_alert_card'),
          padding: const EdgeInsets.all(KuralviSpacing.s16),
          decoration: BoxDecoration(
            color: const Color(0xFFFDF0E6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF0CDB6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFC93B2B),
                  ),
                  const SizedBox(width: KuralviSpacing.s8),
                  Text(
                    'Delay alert',
                    style: KuralviTypography.subtitle.copyWith(
                      color: const Color(0xFFC93B2B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s8),
              Text(
                _alertBody(first, _order.unit),
                style: KuralviTypography.body,
              ),
              const SizedBox(height: KuralviSpacing.s12),
              _alertActions(first, primary: true),
              if (extra > 0) ...[
                const SizedBox(height: KuralviSpacing.s8),
                InkWell(
                  key: const Key('od_more_alerts'),
                  onTap: () => setState(() => _showMore = !_showMore),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: KuralviSpacing.minTouchTarget,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '+$extra more member${extra == 1 ? '' : 's'} behind',
                        style: KuralviTypography.caption.copyWith(
                          color: KuralviColors.warning500,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              if (_showMore && extra > 0)
                Column(
                  key: const Key('od_extra_alerts'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final a in alerts.skip(1)) ...[
                      const Divider(color: KuralviColors.border),
                      Text(
                        _alertBody(a, _order.unit),
                        style: KuralviTypography.body,
                      ),
                      const SizedBox(height: KuralviSpacing.s8),
                      _alertActions(a, primary: false),
                    ],
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: KuralviSpacing.s12),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    final now = ref.read(nowProvider)();
    final pace = computePace(order, now);
    final behindById = {for (final a in widget.alerts) a.memberId: a};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          key: const Key('od_prod_card'),
          title: 'Production progress',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${pace.completed} / ${order.quantity} ${order.unit}',
                      key: const Key('od_prod_title'),
                      style: KuralviTypography.title,
                    ),
                  ),
                  Text(
                    '${pace.percent}%',
                    key: const Key('od_prod_percent'),
                    style: KuralviTypography.title,
                  ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s8),
              KProgressBar(
                key: const Key('od_prod_bar'),
                value: order.quantity > 0
                    ? (pace.completed / order.quantity).clamp(0.0, 1.0)
                    : 0,
                isBehind: pace.isBehindPace,
              ),
              const SizedBox(height: KuralviSpacing.s8),
              Text(
                'Day ${pace.dayNumber} of ${pace.totalDays} · '
                'expected by today: ${pace.expectedUnits}',
                key: const Key('od_prod_caption'),
                style: KuralviTypography.caption,
              ),
            ],
          ),
        ),
        const SizedBox(height: KuralviSpacing.s12),
        _buildAlerts(),
        if (order.allocations.isEmpty)
          EmptyState(
            icon: Icons.assignment_outlined,
            title: 'Work not assigned yet',
            hint: 'Review the suggested work split in the Allocation tab.',
            actionLabel: 'Open Allocation',
            onAction: widget.onOpenAllocation,
          )
        else
          for (final line in sortByPercentDesc(order.allocations)) ...[
            SectionCard(
              key: Key('od_prog_row_${line.memberId}'),
              padding: const EdgeInsets.symmetric(
                horizontal: KuralviSpacing.s16,
                vertical: KuralviSpacing.s4,
              ),
              child: MemberProgressRow(
                name: _nameOf(line.memberId),
                done: line.completed,
                assigned: line.assigned,
                isBehind: behindById.containsKey(line.memberId),
                onTap: () => unawaited(_showHistory(line)),
                trailing: StatusPill(
                  variant: behindById.containsKey(line.memberId)
                      ? StatusPillVariant.behind
                      : StatusPillVariant.done,
                  label: behindById.containsKey(line.memberId)
                      ? 'Behind ${behindById[line.memberId]!.behindUnits}'
                      : 'On track',
                ),
              ),
            ),
            const SizedBox(height: KuralviSpacing.s8),
          ],
        const SizedBox(height: KuralviSpacing.s8),
        // Recording still goes through the existing Assisted Entry screen.
        SecondaryButton(
          key: const Key('od_record_progress_btn'),
          icon: Icons.edit_note_rounded,
          label: 'Record progress for a member',
          onPressed: () => context.push('/l/group/assist'),
        ),
      ],
    );
  }
}
