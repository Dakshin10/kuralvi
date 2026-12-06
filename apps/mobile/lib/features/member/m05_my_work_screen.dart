import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

final class _ActiveWorkItem {
  const _ActiveWorkItem({
    required this.order,
    required this.shortProduct,
    required this.assigned,
    required this.completed,
    required this.daysLeft,
    required this.perDayTarget,
    required this.isBehind,
  });

  final Order order;
  final String shortProduct;
  final int assigned;
  final int completed;
  final int daysLeft;
  final int perDayTarget;
  final bool isBehind;

  double get progress =>
      assigned <= 0 ? 0.0 : (completed / assigned).clamp(0, 1);

  int get totalEarnInr => assigned * order.ratePerUnit;
}

final class _FinishedWorkItem {
  const _FinishedWorkItem({
    required this.order,
    required this.shortProduct,
    required this.assigned,
    required this.completed,
    required this.paidInr,
    required this.isPaid,
  });

  final Order order;
  final String shortProduct;
  final int assigned;
  final int completed;
  final int paidInr;
  final bool isPaid;
}

final class _MyWorkViewData {
  const _MyWorkViewData({
    required this.active,
    required this.finished,
  });

  final List<_ActiveWorkItem> active;
  final List<_FinishedWorkItem> finished;
}

/// Member "My Work" tab showing active assignments and finished work.
class M05MyWorkScreen extends ConsumerStatefulWidget {
  const M05MyWorkScreen({super.key});

  @override
  ConsumerState<M05MyWorkScreen> createState() => _M05MyWorkScreenState();
}

class _M05MyWorkScreenState extends ConsumerState<M05MyWorkScreen> {
  bool _finishedExpanded = true;

  Future<_MyWorkViewData> _load(WidgetRef ref) async {
    final profile = ref.read(activeProfileProvider);
    final repo = ref.read(kuralviRepositoryProvider);
    final now = ref.read(nowProvider)();
    final isTa = ref.read(localeProvider).languageCode == 'ta';
    final today = DateTime.utc(now.year, now.month, now.day);

    final activeOrders = await repo.getOrders(
      status: KuralviOrderStatus.active,
    );
    final completedOrders = await repo.getOrders(
      status: KuralviOrderStatus.completed,
    );
    final payments = await repo.getPayments(memberId: profile.id);

    final active = <_ActiveWorkItem>[];
    for (final order in activeOrders) {
      final alloc = order.allocations
          .where((a) => a.memberId == profile.id && a.assigned > 0)
          .firstOrNull;
      if (alloc == null) continue;

      final remaining = math.max(0, alloc.assigned - alloc.completed);
      final due = DateTime.utc(
        order.deadline.year,
        order.deadline.month,
        order.deadline.day,
      );
      final daysLeft = math.max(1, due.difference(today).inDays);
      final perDay = remaining == 0
          ? 0
          : (remaining + daysLeft - 1) ~/ daysLeft;

      final alerts = await repo.delayAlerts(order.id);
      final isBehind = alerts.any((a) => a.memberId == profile.id);

      final rawProduct = isTa ? order.productTa : order.product;
      active.add(
        _ActiveWorkItem(
          order: order,
          shortProduct: rawProduct.split(' (').first.trim(),
          assigned: alloc.assigned,
          completed: alloc.completed,
          daysLeft: daysLeft,
          perDayTarget: perDay,
          isBehind: isBehind,
        ),
      );
    }

    final sortedCompleted = [...completedOrders]
      ..sort((a, b) {
        final aTime = a.completedAt ?? a.deadline;
        final bTime = b.completedAt ?? b.deadline;
        return bTime.compareTo(aTime);
      });

    final finished = <_FinishedWorkItem>[];
    for (final order in sortedCompleted) {
      final alloc = order.allocations
          .where((a) => a.memberId == profile.id && a.assigned > 0)
          .firstOrNull;
      if (alloc == null) continue;

      final orderPayments = payments.where((p) => p.orderId == order.id);
      final paidInr = orderPayments
          .where((p) => p.status == PaymentStatus.paid)
          .fold<int>(0, (sum, p) => sum + p.amount);
      final isPaid =
          paidInr > 0 ||
          orderPayments.any((p) => p.status == PaymentStatus.paid);
      final displayInr = paidInr > 0
          ? paidInr
          : alloc.completed * order.ratePerUnit;

      final rawProduct = isTa ? order.productTa : order.product;
      finished.add(
        _FinishedWorkItem(
          order: order,
          shortProduct: rawProduct.split(' (').first.trim(),
          assigned: alloc.assigned,
          completed: alloc.completed,
          paidInr: displayInr,
          isPaid: isPaid,
        ),
      );
    }

    return _MyWorkViewData(active: active, finished: finished);
  }

  @override
  Widget build(BuildContext context) {
    final isTa = ref.watch(localeProvider).languageCode == 'ta';
    ref.watch(dataRevisionProvider);

    return FutureBuilder<_MyWorkViewData>(
      future: _load(ref),
      builder: (context, snapshot) {
        final data = snapshot.data;
        final active = data?.active ?? const <_ActiveWorkItem>[];
        final finished = data?.finished ?? const <_FinishedWorkItem>[];

        final spokenSummary = _buildSpokenSummary(active, isTa: isTa);

        return KuralviPageScaffold(
          title: isTa ? 'என் வேலை' : 'My Work',
          spokenSummary: spokenSummary,
          isTabRoot: true,
          body: snapshot.connectionState == ConnectionState.waiting &&
                  data == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: kuralviScreenPadding(context),
                  children: [
                    if (active.isEmpty)
                      EmptyState(
                        icon: Icons.work_outline_rounded,
                        title: isTa ? 'என் வேலை' : 'My Work',
                        hint: isTa
                            ? 'இன்னும் வேலை இல்லை. தலைவி இங்கே அனுப்புவார்.'
                            : 'No work yet. Your leader will send it here.',
                      )
                    else
                      for (final item in active) ...[
                        _ActiveWorkCard(
                          item: item,
                          isTa: isTa,
                          onSpeak: () => unawaited(
                            speakUiSummary(
                              ref,
                              _cardSpeech(item, isTa: isTa),
                            ),
                          ),
                          onUpdateProgress: () => context.push(
                            '/m/work/${item.order.id}/report',
                          ),
                        ),
                        const SizedBox(height: KuralviSpacing.cardGap),
                      ],
                    if (finished.isNotEmpty) ...[
                      SectionCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            InkWell(
                              key: const Key('m05_finished_toggle'),
                              borderRadius: BorderRadius.circular(
                                KuralviSpacing.radiusCard,
                              ),
                              onTap: () {
                                setState(
                                  () => _finishedExpanded = !_finishedExpanded,
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(
                                  KuralviSpacing.s16,
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.check_circle_outline_rounded,
                                      color: KuralviColors.success,
                                      size: 20,
                                    ),
                                    const SizedBox(width: KuralviSpacing.s8),
                                    Expanded(
                                      child: Text(
                                        isTa
                                            ? 'முடித்த வேலைகள் '
                                                '(${finished.length})'
                                            : 'Finished work '
                                                '(${finished.length})',
                                        style: KuralviTypography.subtitle,
                                      ),
                                    ),
                                    Icon(
                                      _finishedExpanded
                                          ? Icons.expand_less_rounded
                                          : Icons.expand_more_rounded,
                                      color: KuralviColors.textSecondary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (_finishedExpanded)
                              for (var i = 0; i < finished.length; i++) ...[
                                const Divider(
                                  height: 1,
                                  color: KuralviColors.border,
                                ),
                                _FinishedWorkRow(
                                  item: finished[i],
                                  isTa: isTa,
                                ),
                              ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
        );
      },
    );
  }

  static String _buildSpokenSummary(
    List<_ActiveWorkItem> active, {
    required bool isTa,
  }) {
    if (active.isEmpty) {
      return isTa
          ? 'என் வேலை. இன்னும் வேலை இல்லை.'
          : 'My Work. No work yet.';
    }
    final first = active.first;
    return _cardSpeech(first, isTa: isTa);
  }

  static String _cardSpeech(_ActiveWorkItem item, {required bool isTa}) {
    final pct = (item.progress * 100).round();
    if (isTa) {
      return '${item.shortProduct}. உங்கள் பங்கு ${item.assigned}. '
          '${item.completed} முடிந்தது ($pct%). '
          'மொத்த வருமானம் ₹${_formatInr(item.totalEarnInr)}.';
    }
    return '${item.order.id}, ${item.shortProduct}. '
        'Your assignment ${item.assigned} ${item.order.unit}. '
        '${item.completed} of ${item.assigned} completed, $pct percent. '
        'You will earn ₹${_formatInr(item.totalEarnInr)}.';
  }
}

class _ActiveWorkCard extends StatelessWidget {
  const _ActiveWorkCard({
    required this.item,
    required this.isTa,
    required this.onSpeak,
    required this.onUpdateProgress,
  });

  final _ActiveWorkItem item;
  final bool isTa;
  final VoidCallback onSpeak;
  final VoidCallback onUpdateProgress;

  @override
  Widget build(BuildContext context) {
    final order = item.order;
    final pct = (item.progress * 100).round();
    final singularUnit = order.unit.endsWith('s')
        ? order.unit.substring(0, order.unit.length - 1)
        : order.unit;

    return SectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: KuralviSpacing.s16,
              vertical: KuralviSpacing.s12,
            ),
            decoration: const BoxDecoration(
              color: KuralviColors.tintMint,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(KuralviSpacing.radiusCard),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.shopping_bag_outlined,
                  color: KuralviColors.primary,
                  size: 20,
                ),
                const SizedBox(width: KuralviSpacing.s8),
                Expanded(
                  child: Text(
                    '${order.id} – ${item.shortProduct}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KuralviTypography.subtitle.copyWith(
                      color: KuralviColors.primaryDark,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: isTa ? 'வாசிக்க' : 'Read aloud',
                  onPressed: onSpeak,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  icon: const Icon(
                    Icons.volume_up_rounded,
                    color: KuralviColors.primary,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(KuralviSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isTa ? 'உங்கள் பங்கு' : 'Your assignment',
                  style: KuralviTypography.label,
                ),
                const SizedBox(height: KuralviSpacing.s4),
                Text(
                  '${item.assigned} ${order.unit}',
                  style: KuralviTypography.display,
                ),
                const SizedBox(height: KuralviSpacing.s12),
                KProgressBar(
                  value: item.progress,
                  isBehind: item.isBehind,
                ),
                const SizedBox(height: KuralviSpacing.s8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isTa
                            ? '${item.completed} / ${item.assigned} முடிந்தது'
                            : '${item.completed} / ${item.assigned} completed',
                        style: KuralviTypography.caption.copyWith(
                          color: KuralviColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '$pct%',
                      style: KuralviTypography.label.copyWith(
                        color: KuralviColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: KuralviSpacing.s12),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: KuralviColors.textSecondary,
                    ),
                    const SizedBox(width: KuralviSpacing.s8),
                    Expanded(
                      child: Text(
                        isTa
                            ? 'கடைசி நாள் ${_formatShortDate(order.deadline)} '
                                '(${item.daysLeft} நாள் மீதம்)'
                            : 'Deadline ${_formatShortDate(order.deadline)} '
                                '(${item.daysLeft} days left)',
                        style: KuralviTypography.caption,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: KuralviSpacing.s8),
                Row(
                  children: [
                    const Icon(
                      Icons.currency_rupee_rounded,
                      size: 16,
                      color: KuralviColors.textSecondary,
                    ),
                    const SizedBox(width: KuralviSpacing.s8),
                    Expanded(
                      child: Text(
                        isTa
                            ? 'ஒரு $singularUnit ₹${order.ratePerUnit} · '
                                'மொத்தம் ₹${_formatInr(item.totalEarnInr)}'
                            : '₹${order.ratePerUnit} per $singularUnit · '
                                'you will earn '
                                '₹${_formatInr(item.totalEarnInr)}',
                        style: KuralviTypography.caption.copyWith(
                          color: KuralviColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                if (item.isBehind) ...[
                  const SizedBox(height: KuralviSpacing.s12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: KuralviSpacing.s12,
                      vertical: KuralviSpacing.s8,
                    ),
                    decoration: BoxDecoration(
                      color: KuralviColors.accentLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      isTa
                          ? 'கொஞ்சம் பின்தங்கியுள்ளீர்கள். தினமும் '
                              '${item.perDayTarget} ${order.unit} செய்தால் '
                              'சரியான நேரத்தில் முடிக்கலாம்.'
                          : 'You are a little behind. '
                              '${item.perDayTarget} ${order.unit} a day '
                              'will finish on time.',
                      style: KuralviTypography.caption.copyWith(
                        color: KuralviColors.warning500,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: KuralviSpacing.s16),
                PrimaryButton(
                  key: Key('m05_update_btn_${order.id}'),
                  label: isTa ? 'முன்னேற்றம் பதிவு செய்' : 'Update progress',
                  icon: Icons.mic_rounded,
                  onPressed: onUpdateProgress,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FinishedWorkRow extends StatelessWidget {
  const _FinishedWorkRow({required this.item, required this.isTa});

  final _FinishedWorkItem item;
  final bool isTa;

  @override
  Widget build(BuildContext context) {
    final paidLabel = item.isPaid
        ? (isTa
              ? '₹${_formatInr(item.paidInr)} செலுத்தப்பட்டது ✓'
              : '₹${_formatInr(item.paidInr)} paid ✓')
        : '₹${_formatInr(item.paidInr)}';

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: KuralviSpacing.s16,
        vertical: KuralviSpacing.s12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.order.id} ${item.shortProduct}',
                  style: KuralviTypography.label.copyWith(
                    color: KuralviColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.completed}/${item.assigned}',
                  style: KuralviTypography.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: KuralviSpacing.s8),
          Flexible(
            child: Text(
              paidLabel,
              textAlign: TextAlign.end,
              style: KuralviTypography.label.copyWith(
                color: item.isPaid
                    ? KuralviColors.success
                    : KuralviColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _formatShortDate(DateTime dt) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final local = dt.toLocal();
  return '${local.day} ${months[local.month - 1]}';
}

String _formatInr(int amount) {
  final s = amount.toString();
  if (s.length <= 3) return s;
  final last3 = s.substring(s.length - 3);
  var rest = s.substring(0, s.length - 3);
  final groups = <String>[];
  while (rest.length > 2) {
    groups.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) groups.insert(0, rest);
  return '${groups.join(',')},$last3';
}
