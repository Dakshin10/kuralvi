import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart' as dom;
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/repositories/role_scoped_repository.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

final class _CurrentOrderEarnings {
  const _CurrentOrderEarnings({
    required this.orderId,
    required this.shortProduct,
    required this.unit,
    required this.ratePerUnit,
    required this.assignedUnits,
    required this.completedUnits,
    required this.earnedSoFar,
    required this.paid,
    required this.stillToCome,
    required this.total,
  });

  final String orderId;
  final String shortProduct;
  final String unit;
  final int ratePerUnit;
  final int assignedUnits;
  final int completedUnits;
  final int earnedSoFar;
  final int paid;
  final int stillToCome;
  final int total;
}

final class _CalculationLine {
  const _CalculationLine({
    required this.orderId,
    required this.shortProduct,
    required this.ratePerUnit,
    required this.units,
    required this.amount,
  });

  final String orderId;
  final String shortProduct;
  final int ratePerUnit;
  final int units;
  final int amount;
}

final class _PaymentHistoryEntry {
  const _PaymentHistoryEntry({
    required this.id,
    required this.orderId,
    required this.orderTitle,
    required this.amount,
    required this.isPaid,
    required this.date,
    required this.method,
    required this.referenceNumber,
  });

  final String id;
  final String orderId;
  final String orderTitle;
  final int amount;
  final bool isPaid;
  final DateTime date;
  final String method;
  final String referenceNumber;
}

final class _EarningsViewData {
  const _EarningsViewData({
    required this.currentOrder,
    required this.totalEarnings,
    required this.last30DaysEarnings,
    required this.calculations,
    required this.history,
    this.dbEarningLineId,
  });

  final _CurrentOrderEarnings? currentOrder;
  final int totalEarnings;
  final int last30DaysEarnings;
  final List<_CalculationLine> calculations;
  final List<_PaymentHistoryEntry> history;
  final String? dbEarningLineId;
}

/// M06 — Member My Earnings screen showing current order breakdown,
/// lifetime/30-day totals, calculation formula, and UPI (demo) payment history.
class M06MyEarningsScreen extends ConsumerStatefulWidget {
  const M06MyEarningsScreen({super.key});

  @override
  ConsumerState<M06MyEarningsScreen> createState() =>
      _M06MyEarningsScreenState();
}

class _M06MyEarningsScreenState extends ConsumerState<M06MyEarningsScreen> {
  bool _calcExpanded = false;
  bool _spokenOnOpen = false;

  Future<_EarningsViewData> _load() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final repo = ref.read(kuralviRepositoryProvider);
    final now = ref.read(nowProvider)();
    final isTa = ref.read(localeProvider).languageCode == 'ta';

    final dbLedgers = await db.getLedgersForGroup(profile.groupId);
    final dbOrders = await db.getOrdersForGroup(profile.groupId);
    if (dbLedgers.isNotEmpty || dbOrders.isNotEmpty) {
      return _loadFromDb(
        profile: profile,
        db: db,
        dbLedgers: dbLedgers,
        dbOrders: dbOrders,
        now: now,
        isTa: isTa,
      );
    }

    final allOrders = await repo.getOrders();
    final activeOrders = allOrders
        .where((o) => o.status == KuralviOrderStatus.active)
        .toList();
    final payments = await repo.getPayments(memberId: profile.id);

    _CurrentOrderEarnings? currentOrder;
    for (final o in activeOrders) {
      final alloc = o.allocations
          .where((a) => a.memberId == profile.id && a.assigned > 0)
          .firstOrNull;
      if (alloc == null) continue;
      final earnedSoFar = alloc.completed * o.ratePerUnit;
      final total = alloc.assigned * o.ratePerUnit;
      final paid = payments
          .where((p) => p.orderId == o.id && p.status == PaymentStatus.paid)
          .fold<int>(0, (s, p) => s + p.amount);
      final stillToCome = math.max<int>(0, total - math.max(earnedSoFar, paid));
      final rawProduct = isTa ? o.productTa : o.product;
      currentOrder = _CurrentOrderEarnings(
        orderId: o.id,
        shortProduct: rawProduct.split(' (').first.trim(),
        unit: o.unit,
        ratePerUnit: o.ratePerUnit,
        assignedUnits: alloc.assigned,
        completedUnits: alloc.completed,
        earnedSoFar: earnedSoFar,
        paid: paid,
        stillToCome: stillToCome,
        total: total,
      );
      break;
    }

    final totalEarnings = await repo.getMemberLifetimeEarnings(profile.id);
    final last30Days = payments
        .where(
          (p) =>
              p.status == PaymentStatus.paid &&
              p.paidAt != null &&
              now.difference(p.paidAt!).inDays <= 30,
        )
        .fold<int>(0, (s, p) => s + p.amount);

    final calculations = <_CalculationLine>[];
    for (final o in allOrders) {
      final alloc = o.allocations
          .where((a) => a.memberId == profile.id && a.completed > 0)
          .firstOrNull;
      if (alloc == null) continue;
      final rawProduct = isTa ? o.productTa : o.product;
      calculations.add(
        _CalculationLine(
          orderId: o.id,
          shortProduct: rawProduct.split(' (').first.trim(),
          ratePerUnit: o.ratePerUnit,
          units: alloc.completed,
          amount: alloc.completed * o.ratePerUnit,
        ),
      );
    }

    final orderById = {for (final o in allOrders) o.id: o};
    final sortedPayments = [...payments]
      ..sort((a, b) {
        final ad = a.paidAt ?? now;
        final bd = b.paidAt ?? now;
        return bd.compareTo(ad);
      });

    final history = <_PaymentHistoryEntry>[];
    for (final p in sortedPayments) {
      final order = orderById[p.orderId];
      final rawProduct = order == null
          ? p.orderId
          : (isTa ? order.productTa : order.product).split(' (').first.trim();
      history.add(
        _PaymentHistoryEntry(
          id: p.id,
          orderId: p.orderId,
          orderTitle: rawProduct,
          amount: p.amount,
          isPaid: p.status == PaymentStatus.paid,
          date: p.paidAt ?? order?.deadline ?? now,
          method: p.method,
          referenceNumber: 'UPI-DEMO-${p.id.toUpperCase()}',
        ),
      );
    }

    return _EarningsViewData(
      currentOrder: currentOrder,
      totalEarnings: totalEarnings,
      last30DaysEarnings: last30Days,
      calculations: calculations,
      history: history,
    );
  }

  Future<_EarningsViewData> _loadFromDb({
    required ActiveProfile profile,
    required KuralviDatabase db,
    required List<LedgerData> dbLedgers,
    required List<OrderData> dbOrders,
    required DateTime now,
    required bool isTa,
  }) async {
    final scopedRepo = ref.read(roleScopedRepoProvider);
    final viewer = ActiveViewer(
      profileId: profile.id,
      groupId: profile.groupId,
      role: profile.role,
    );
    final ledger = dbLedgers.firstOrNull;
    String? earningLineId;
    var earnedInr = 0;
    var units = 0;
    var rateInr = 70;
    if (ledger != null) {
      final linesRes = await scopedRepo.getLedgerLines(viewer, ledger.id);
      if (linesRes is dom.Ok<List<LedgerLineData>>) {
        final earningLine = linesRes.value
            .where((l) => l.kind == 'earning')
            .firstOrNull;
        earningLineId = earningLine?.id;
        units = earningLine?.units ?? 0;
        rateInr = (earningLine?.ratePaise ?? 7000) ~/ 100;
        earnedInr = linesRes.value.fold<int>(0, (s, l) => s + l.amountPaise) ~/
            100;
      }
    }
    final ord = dbOrders.firstOrNull;
    final ordName = ord == null
        ? 'Order'
        : (isTa ? ord.productNameTa : ord.productName);
    final current = ord == null
        ? null
        : _CurrentOrderEarnings(
            orderId: ord.id,
            shortProduct: ordName,
            unit: 'bags',
            ratePerUnit: rateInr,
            assignedUnits: units,
            completedUnits: units,
            earnedSoFar: earnedInr,
            paid: ledger?.status == 'paid' ? earnedInr : 0,
            stillToCome: ledger?.status == 'paid' ? 0 : earnedInr,
            total: earnedInr,
          );
    final txnsRes = await scopedRepo.getPayoutTxnsForMember(viewer);
    final txns = switch (txnsRes) {
      dom.Ok(:final value) => value,
      dom.Err() => const <PayoutTxnData>[],
    };
    final firstTxnRef = txns.firstOrNull?.providerRef;
    final methodLabel = firstTxnRef != null && firstTxnRef.isNotEmpty
        ? 'Simulated UPI ($firstTxnRef)'
        : 'UPI (demo)';

    return _EarningsViewData(
      currentOrder: current,
      totalEarnings: earnedInr,
      last30DaysEarnings: earnedInr,
      calculations: [
        if (ord != null && units > 0)
          _CalculationLine(
            orderId: ord.id,
            shortProduct: ordName,
            ratePerUnit: rateInr,
            units: units,
            amount: earnedInr,
          ),
      ],
      history: [
        if (earnedInr > 0)
          _PaymentHistoryEntry(
            id: ledger?.id ?? 'db_pay',
            orderId: ord?.id ?? 'ord',
            orderTitle: ordName,
            amount: earnedInr,
            isPaid: ledger?.status == 'paid',
            date: now,
            method: methodLabel,
            referenceNumber: firstTxnRef ??
                'UPI-DEMO-${(ledger?.id ?? '001').toUpperCase()}',
          ),
      ],
      dbEarningLineId: earningLineId,
    );
  }

  void _showReceiptSheet(_PaymentHistoryEntry entry, DateTime now, bool isTa) {
    final statusWord = entry.isPaid
        ? (isTa ? 'செலுத்தப்பட்டது' : 'Paid')
        : (isTa ? 'வரவிருக்கிறது' : 'Coming');
    final speech = isTa
        ? '${entry.orderTitle}. ₹${_formatInr(entry.amount)} $statusWord. '
            'எண் ${entry.referenceNumber}.'
        : '${entry.orderTitle}. ₹${_formatInr(entry.amount)} $statusWord. '
            'Reference ${entry.referenceNumber}.';

    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (ctx) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(KuralviSpacing.s20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isTa ? 'ரசீது விவரம்' : 'Payment receipt',
                        style: KuralviTypography.title,
                      ),
                    ),
                    IconButton(
                      key: const Key('m06_receipt_speak_btn'),
                      tooltip: isTa ? 'வாசிக்க' : 'Read aloud',
                      onPressed: () => unawaited(speakUiSummary(ref, speech)),
                      icon: const Icon(
                        Icons.volume_up_rounded,
                        color: KuralviColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: KuralviSpacing.s12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '₹${_formatInr(entry.amount)}',
                        style: KuralviTypography.display.copyWith(
                          color: KuralviColors.primary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    StatusPill(
                      label: statusWord,
                      variant: entry.isPaid
                          ? StatusPillVariant.paid
                          : StatusPillVariant.pending,
                    ),
                  ],
                ),
                const SizedBox(height: KuralviSpacing.s16),
                _ReceiptDetailRow(
                  label: isTa ? 'ஆர்டர்' : 'Order',
                  value: '${entry.orderId} · ${entry.orderTitle}',
                ),
                _ReceiptDetailRow(
                  label: isTa ? 'தேதி' : 'Date',
                  value: _relativeDate(entry.date, now, isTa: isTa),
                ),
                _ReceiptDetailRow(
                  label: isTa ? 'முறை' : 'Method',
                  value: entry.method,
                ),
                _ReceiptDetailRow(
                  label: isTa ? 'குறிப்பு எண்' : 'Reference number',
                  value: entry.referenceNumber,
                ),
                const SizedBox(height: KuralviSpacing.s12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTa = ref.watch(localeProvider).languageCode == 'ta';
    final now = ref.watch(nowProvider)();
    ref.watch(dataRevisionProvider);

    return FutureBuilder<_EarningsViewData>(
      future: _load(),
      builder: (context, snapshot) {
        final data =
            snapshot.data ??
            const _EarningsViewData(
              currentOrder: null,
              totalEarnings: 0,
              last30DaysEarnings: 0,
              calculations: <_CalculationLine>[],
              history: <_PaymentHistoryEntry>[],
            );

        final current = data.currentOrder;
        final spokenSummary = _buildSpokenSummary(data, isTa: isTa);

        if (snapshot.hasData && !_spokenOnOpen && data.totalEarnings > 0) {
          _spokenOnOpen = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              unawaited(speakUiSummary(ref, spokenSummary));
            }
          });
        }

        final isNewMemberEmpty =
            data.totalEarnings == 0 &&
            data.history.isEmpty &&
            current == null;

        return KuralviPageScaffold(
          title: isTa ? 'என் வருமானம்' : 'My Earnings',
          isTabRoot: true,
          spokenSummary: spokenSummary,
          body: ListView(
            padding: kuralviScreenPadding(context),
            children: [
              _CurrentOrderEarningsCard(
                current: current,
                isTa: isTa,
              ),
              if (data.dbEarningLineId != null) ...[
                const SizedBox(height: KuralviSpacing.s8),
                SecondaryButton(
                  key: const Key('m06_why_btn'),
                  label: isTa ? 'விவரமாகப் பார்க்க' : 'Why this amount?',
                  onPressed: () => context.push(
                    '/m/earnings/${data.dbEarningLineId}',
                  ),
                ),
              ],
              const SizedBox(height: KuralviSpacing.cardGap),
              _TotalEarningsCard(
                totalEarnings: data.totalEarnings,
                last30DaysEarnings: data.last30DaysEarnings,
                isTa: isTa,
              ),
              const SizedBox(height: KuralviSpacing.cardGap),
              if (data.calculations.isNotEmpty ||
                  data.dbEarningLineId != null) ...[
                SectionCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      InkWell(
                        key: const Key('m06_calc_toggle'),
                        borderRadius: BorderRadius.circular(
                          KuralviSpacing.radiusCard,
                        ),
                        onTap: () =>
                            setState(() => _calcExpanded = !_calcExpanded),
                        child: Padding(
                          padding: const EdgeInsets.all(KuralviSpacing.s16),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calculate_outlined,
                                color: KuralviColors.primary,
                                size: 20,
                              ),
                              const SizedBox(width: KuralviSpacing.s8),
                              Expanded(
                                child: Text(
                                  isTa
                                      ? 'எப்படி கணக்கிடப்பட்டது?'
                                      : 'How it is calculated',
                                  style: KuralviTypography.subtitle,
                                ),
                              ),
                              Icon(
                                _calcExpanded
                                    ? Icons.expand_less_rounded
                                    : Icons.expand_more_rounded,
                                color: KuralviColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_calcExpanded) ...[
                        const Divider(height: 1, color: KuralviColors.border),
                        Padding(
                          padding: const EdgeInsets.all(KuralviSpacing.s16),
                          child: Column(
                            children: [
                              for (final line in data.calculations)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: KuralviSpacing.s8,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${line.orderId} · '
                                          '${line.shortProduct}',
                                          style: KuralviTypography.caption
                                              .copyWith(
                                                color:
                                                    KuralviColors.textPrimary,
                                              ),
                                        ),
                                      ),
                                      Text(
                                        '₹${line.ratePerUnit} × '
                                        '${line.units} = '
                                        '₹${_formatInr(line.amount)}',
                                        style: KuralviTypography.label.copyWith(
                                          color: KuralviColors.primaryDark,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s24),
              ],
              Text(
                isTa ? 'பணம் பெற்ற வரலாறு' : 'Payment history',
                style: KuralviTypography.subtitle,
              ),
              const SizedBox(height: KuralviSpacing.s8),
              if (isNewMemberEmpty || data.history.isEmpty)
                EmptyState(
                  icon: Icons.account_balance_wallet_outlined,
                  title: isTa ? 'பணம் பெற்ற வரலாறு' : 'Payment history',
                  hint: isTa
                      ? 'இன்னும் வருமானம் இல்லை. '
                          'வேலை முடித்ததும் இங்கே காட்டும்.'
                      : 'No earnings yet. When you finish work, '
                          'your money shows here.',
                )
              else
                SectionCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < data.history.length; i++) ...[
                        if (i > 0)
                          const Divider(
                            height: 1,
                            color: KuralviColors.border,
                          ),
                        _PaymentHistoryTile(
                          entry: data.history[i],
                          now: now,
                          isTa: isTa,
                          onTap: () =>
                              _showReceiptSheet(data.history[i], now, isTa),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  static String _buildSpokenSummary(
    _EarningsViewData data, {
    required bool isTa,
  }) {
    final total = _formatInr(data.totalEarnings);
    final current = data.currentOrder;
    if (current == null || current.paid <= 0) {
      return isTa
          ? 'மொத்த வருமானம் ₹$total.'
          : 'You earned ₹$total in total.';
    }
    final paid = _formatInr(current.paid);
    final productLower = current.shortProduct.toLowerCase();
    final refSuffix = data.history.firstOrNull?.method.contains('SIM_') ?? false
        ? ' ${data.history.first.method}.'
        : '';
    return isTa
        ? 'மொத்த வருமானம் ₹$total. '
            '${current.shortProduct} ₹$paid செலுத்தப்பட்டது.$refSuffix'
        : 'You earned ₹$total in total. '
            '₹$paid from $productLower is paid.$refSuffix';
  }
}

class _CurrentOrderEarningsCard extends StatelessWidget {
  const _CurrentOrderEarningsCard({
    required this.current,
    required this.isTa,
  });

  final _CurrentOrderEarnings? current;
  final bool isTa;

  @override
  Widget build(BuildContext context) {
    final c = current;
    final headerTitle = c == null
        ? (isTa ? 'இந்த ஆர்டர்' : 'This order')
        : (isTa
              ? 'இந்த ஆர்டர் (${c.orderId} · ${c.shortProduct})'
              : 'This order (${c.orderId} · ${c.shortProduct})');
    final singularUnit = c == null
        ? 'bag'
        : (c.unit.endsWith('s')
              ? c.unit.substring(0, c.unit.length - 1)
              : c.unit);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(KuralviSpacing.s16),
      decoration: BoxDecoration(
        color: KuralviColors.tintSand,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        border: Border.all(color: KuralviColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(headerTitle, style: KuralviTypography.subtitle),
          const SizedBox(height: KuralviSpacing.s12),
          _MoneyRow(
            label: isTa ? 'இதுவரை சம்பாதித்தது' : 'Earned so far',
            value: '₹${_formatInr(c?.earnedSoFar ?? 0)}',
          ),
          _MoneyRow(
            label: isTa ? 'செலுத்தப்பட்டது' : 'Paid',
            value: (c?.paid ?? 0) > 0
                ? '₹${_formatInr(c!.paid)} ✓'
                : '₹0',
            valueColor: (c?.paid ?? 0) > 0
                ? KuralviColors.success
                : KuralviColors.textPrimary,
          ),
          _MoneyRow(
            label: isTa
                ? 'முடிந்ததும் வரவிருப்பது'
                : 'Still to come on completion',
            value: '₹${_formatInr(c?.stillToCome ?? 0)}',
          ),
          const Divider(
            height: KuralviSpacing.s16,
            color: KuralviColors.border,
          ),
          _MoneyRow(
            label: isTa ? 'மொத்தம்' : 'Total',
            value: '₹${_formatInr(c?.total ?? 0)}',
            isBoldLabel: true,
          ),
          if (c != null) ...[
            const SizedBox(height: KuralviSpacing.s4),
            Text(
              isTa
                  ? 'ஒரு $singularUnit ₹${c.ratePerUnit} × '
                        '${c.completedUnits} ${c.unit}'
                  : '₹${c.ratePerUnit} per $singularUnit × '
                        '${c.completedUnits} ${c.unit}',
              style: KuralviTypography.caption,
            ),
          ],
        ],
      ),
    );
  }
}

class _MoneyRow extends StatelessWidget {
  const _MoneyRow({
    required this.label,
    required this.value,
    this.valueColor = KuralviColors.textPrimary,
    this.isBoldLabel = false,
  });

  final String label;
  final String value;
  final Color valueColor;
  final bool isBoldLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: isBoldLabel
                  ? KuralviTypography.subtitle
                  : KuralviTypography.body,
            ),
          ),
          Text(
            value,
            style: KuralviTypography.title.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalEarningsCard extends StatelessWidget {
  const _TotalEarningsCard({
    required this.totalEarnings,
    required this.last30DaysEarnings,
    required this.isTa,
  });

  final int totalEarnings;
  final int last30DaysEarnings;
  final bool isTa;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isTa ? 'மொத்த வருமானம்' : 'Total earnings',
            style: KuralviTypography.label,
          ),
          const SizedBox(height: KuralviSpacing.s4),
          Text(
            '₹${_formatInr(totalEarnings)}',
            style: KuralviTypography.display.copyWith(
              fontWeight: FontWeight.w700,
              color: KuralviColors.primary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: KuralviSpacing.s12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: KuralviSpacing.s12,
              vertical: KuralviSpacing.s8,
            ),
            decoration: BoxDecoration(
              color: KuralviColors.tintMint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.bar_chart_rounded,
                  size: 18,
                  color: KuralviColors.primary,
                ),
                const SizedBox(width: KuralviSpacing.s8),
                Flexible(
                  child: Text(
                    isTa
                        ? 'கடந்த 30 நாட்கள் ₹${_formatInr(last30DaysEarnings)}'
                        : 'Last 30 days ₹${_formatInr(last30DaysEarnings)}',
                    style: KuralviTypography.label.copyWith(
                      color: KuralviColors.primaryDark,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentHistoryTile extends StatelessWidget {
  const _PaymentHistoryTile({
    required this.entry,
    required this.now,
    required this.isTa,
    required this.onTap,
  });

  final _PaymentHistoryEntry entry;
  final DateTime now;
  final bool isTa;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: Key('m06_pay_row_${entry.id}'),
      onTap: onTap,
      child: Padding(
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
                    entry.orderTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KuralviTypography.subtitle,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_relativeDate(entry.date, now, isTa: isTa)} · '
                    '${entry.method}',
                    style: KuralviTypography.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: KuralviSpacing.s8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${_formatInr(entry.amount)}',
                  style: KuralviTypography.title.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: entry.isPaid
                        ? KuralviColors.success
                        : KuralviColors.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 4),
                StatusPill(
                  label: entry.isPaid
                      ? (isTa ? 'செலுத்தப்பட்டது' : 'Paid')
                      : (isTa ? 'வரவிருக்கிறது' : 'Coming'),
                  variant: entry.isPaid
                      ? StatusPillVariant.paid
                      : StatusPillVariant.pending,
                ),
              ],
            ),
            const SizedBox(width: KuralviSpacing.s4),
            const Icon(
              Icons.chevron_right_rounded,
              color: KuralviColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptDetailRow extends StatelessWidget {
  const _ReceiptDetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: KuralviTypography.caption),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: KuralviTypography.label.copyWith(
                color: KuralviColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _relativeDate(DateTime dt, DateTime now, {required bool isTa}) {
  final days = math.max(0, now.difference(dt).inDays);
  if (days == 0) return isTa ? 'இன்று' : 'Today';
  if (days == 1) return isTa ? 'நேற்று' : '1 day ago';
  return isTa ? '$days நாட்களுக்கு முன்' : '$days days ago';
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
