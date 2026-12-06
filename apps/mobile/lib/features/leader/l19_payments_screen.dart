import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/oplog/uuidv7.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

enum _PaymentsTab { thisOrder, allPayments, ledger }

enum _AllPaymentsFilter { all, due, paid }

final class _OrderPayoutSummary {
  const _OrderPayoutSummary({
    required this.totalPayout,
    required this.paid,
    required this.dueNow,
    required this.remainingOnCompletion,
  });

  final int totalPayout;
  final int paid;
  final int dueNow;
  final int remainingOnCompletion;
}

final class _MemberOrderPaymentRow {
  const _MemberOrderPaymentRow({
    required this.member,
    required this.completedUnits,
    required this.amount,
    this.payment,
  });

  final Member member;
  final int completedUnits;
  final int amount;
  final Payment? payment;
}

final class _LedgerEntry {
  const _LedgerEntry({
    required this.date,
    required this.title,
    required this.subtitle,
    required this.delta,
    required this.runningBalance,
  });

  final DateTime date;
  final String title;
  final String subtitle;
  final int delta;
  final int runningBalance;
}

final class _PaymentsViewData {
  const _PaymentsViewData({
    required this.orders,
    required this.membersById,
    required this.allPayments,
    required this.pendingTotal,
    required this.dueMemberCount,
    required this.summaryByOrder,
    required this.ledgerEntries,
    required this.monthIn,
    required this.monthOut,
  });

  final List<Order> orders;
  final Map<String, Member> membersById;
  final List<Payment> allPayments;
  final int pendingTotal;
  final int dueMemberCount;
  final Map<String, _OrderPayoutSummary> summaryByOrder;
  final List<_LedgerEntry> ledgerEntries;
  final int monthIn;
  final int monthOut;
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

String _maskUpiId(String upiId) {
  final trimmed = upiId.trim();
  if (trimmed.isEmpty) return 'shg••@mockupi';
  final atIdx = trimmed.indexOf('@');
  if (atIdx < 0) return '$trimmed••';
  final local = trimmed.substring(0, atIdx);
  final domain = trimmed.substring(atIdx);
  final keep = math.min(5, local.length);
  return '${local.substring(0, keep)}••$domain';
}

String _shortOrderLabel(Order order) {
  final shortProduct = order.product.replaceAll(RegExp(r'\s*\([^)]*\)'), '');
  return '${order.id} – $shortProduct';
}

String _formatShortDate(DateTime dt) {
  const months = <String>[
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
  return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
}

/// Leader Payments tab: This order, All payments, and Ledger with mock UPI.
class L19PaymentsScreen extends ConsumerStatefulWidget {
  const L19PaymentsScreen({super.key});

  @override
  ConsumerState<L19PaymentsScreen> createState() => _L19PaymentsScreenState();
}

class _L19PaymentsScreenState extends ConsumerState<L19PaymentsScreen> {
  _PaymentsTab _tab = _PaymentsTab.thisOrder;
  _AllPaymentsFilter _allFilter = _AllPaymentsFilter.all;
  String? _selectedOrderId;

  Future<_PaymentsViewData> _load() async {
    final repo = ref.read(kuralviRepositoryProvider);
    final now = ref.read(nowProvider)();
    final orders = await repo.getOrders();
    final members = await repo.getMembers();
    final allPayments = await repo.getPayments();
    final pendingTotal = await repo.getPendingPayoutsTotal();
    final membersById = {for (final m in members) m.id: m};

    final dueMemberIds = <String>{
      for (final p in allPayments)
        if (p.status == PaymentStatus.due) p.memberId,
    };

    final summaryByOrder = <String, _OrderPayoutSummary>{};
    for (final o in orders) {
      final s = await repo.getOrderPayoutSummary(o.id);
      summaryByOrder[o.id] = _OrderPayoutSummary(
        totalPayout: s.totalPayout,
        paid: s.paid,
        dueNow: s.dueNow,
        remainingOnCompletion: s.remainingOnCompletion,
      );
    }

    // Build chronological ledger entries (money in + money out).
    final rawEvents =
        <({DateTime date, String title, String subtitle, int delta})>[];
    for (final o in orders) {
      if (o.status == KuralviOrderStatus.completed) {
        final dt = o.completedAt ?? o.deadline;
        rawEvents.add((
          date: dt,
          title: o.buyerName.isEmpty ? o.product : o.buyerName,
          subtitle: '${o.id} · ${o.product} (Buyer)',
          delta: o.buyerRevenue,
        ));
      }
    }
    for (final p in allPayments) {
      if (p.status == PaymentStatus.paid) {
        final dt = p.paidAt ?? now;
        final memberName = membersById[p.memberId]?.name ?? p.memberId;
        rawEvents.add((
          date: dt,
          title: memberName,
          subtitle: '${p.orderId} · ${p.method}',
          delta: -p.amount,
        ));
      }
    }
    rawEvents.sort((a, b) => a.date.compareTo(b.date));

    var balance = 0;
    final ledgerEntries = <_LedgerEntry>[];
    final cutoff = now.subtract(const Duration(days: 30));
    var monthIn = 0;
    var monthOut = 0;
    for (final ev in rawEvents) {
      balance += ev.delta;
      if (!ev.date.isBefore(cutoff)) {
        if (ev.delta >= 0) {
          monthIn += ev.delta;
        } else {
          monthOut += ev.delta.abs();
        }
      }
      ledgerEntries.add(
        _LedgerEntry(
          date: ev.date,
          title: ev.title,
          subtitle: ev.subtitle,
          delta: ev.delta,
          runningBalance: balance,
        ),
      );
    }

    return _PaymentsViewData(
      orders: orders,
      membersById: membersById,
      allPayments: allPayments,
      pendingTotal: pendingTotal,
      dueMemberCount: dueMemberIds.length,
      summaryByOrder: summaryByOrder,
      ledgerEntries: ledgerEntries.reversed.toList(growable: false),
      monthIn: monthIn,
      monthOut: monthOut,
    );
  }

  Future<void> _openPaySheet({
    required Order order,
    required List<Payment> paymentsToPay,
    required String recipientLabel,
    required String maskedUpi,
    required String note,
    required String firstName,
    bool payAll = false,
  }) async {
    if (paymentsToPay.isEmpty) return;
    final totalAmount = paymentsToPay.fold<int>(0, (s, p) => s + p.amount);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: KuralviColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(KuralviSpacing.radiusHeaderBottom),
        ),
      ),
      builder: (_) => _UpiPaySheet(
        recipientLabel: recipientLabel,
        maskedUpi: maskedUpi,
        amount: totalAmount,
        note: note,
        firstName: firstName,
        onExecute: () async {
          final isOnline = ref.read(onlineConnectivityProvider);
          if (!isOnline) {
            final db = ref.read(appDbProvider);
            final profile = ref.read(activeProfileProvider);
            final now = ref.read(nowProvider)();
            final queued = Set<String>.from(ref.read(queuedPaymentIdsProvider));
            for (final p in paymentsToPay) {
              queued.add(p.id);
              await db.runOpTransaction((exec) async {
                await exec.insertOpLog(
                  OpLogsCompanion.insert(
                    opId: UuidV7.generate(now: now),
                    deviceId: 'local_device',
                    profileId: profile.id,
                    entity: 'payment',
                    entityId: p.id,
                    baseVersion: 1,
                    opType: 'upi_payout_demo',
                    payloadJson: jsonEncode(<String, Object?>{
                      'orderId': p.orderId,
                      'memberId': p.memberId,
                      'amount': p.amount,
                    }),
                    createdAt: now.toUtc().millisecondsSinceEpoch,
                    state: 'queued',
                  ),
                );
              });
            }
            ref.read(queuedPaymentIdsProvider.notifier).state = queued;
            ref.read(dataRevisionProvider.notifier).state += 1;
            return false;
          }

          final repo = ref.read(kuralviRepositoryProvider);
          if (payAll) {
            await repo.payAllDue(order.id);
          } else {
            for (final p in paymentsToPay) {
              await repo.markPaid(p.id);
            }
          }
          ref.read(dataRevisionProvider.notifier).state += 1;
          return true;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(dataRevisionProvider);
    final queuedIds = ref.watch(queuedPaymentIdsProvider);

    return FutureBuilder<_PaymentsViewData>(
      future: _load(),
      builder: (context, snapshot) {
        final data = snapshot.data;
        final orders = data?.orders ?? const <Order>[];
        final pendingTotal = data?.pendingTotal ?? 0;
        final dueMembers = data?.dueMemberCount ?? 0;

        Order? selectedOrder;
        if (orders.isNotEmpty) {
          selectedOrder = orders.firstWhere(
            (o) => o.id == _selectedOrderId,
            orElse: () => orders.first,
          );
        }

        final spoken =
            '${_formatRupeesIndian(pendingTotal)} to pay to '
            '$dueMembers members';

        return KuralviPageScaffold(
          title: 'Payments',
          titleWidget: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Payments',
                  style: KuralviTypography.title.copyWith(
                    color: KuralviColors.onPrimary,
                  ),
                ),
                const SizedBox(width: KuralviSpacing.s8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KuralviSpacing.s8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: KuralviColors.onPrimaryMuted,
                    borderRadius: BorderRadius.circular(
                      KuralviSpacing.radiusPill,
                    ),
                  ),
                  child: Text(
                    'UPI (demo)',
                    style: KuralviTypography.caption.copyWith(
                      color: KuralviColors.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          spokenSummary: spoken,
          isTabRoot: true,
          body: data == null
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        KuralviSpacing.screenPadding,
                        KuralviSpacing.s12,
                        KuralviSpacing.screenPadding,
                        KuralviSpacing.s8,
                      ),
                      child: SegmentedTabs<_PaymentsTab>(
                        selected: _tab,
                        onChanged: (t) => setState(() => _tab = t),
                        items: const [
                          SegmentedTabItem(
                            value: _PaymentsTab.thisOrder,
                            label: 'This order',
                          ),
                          SegmentedTabItem(
                            value: _PaymentsTab.allPayments,
                            label: 'All payments',
                          ),
                          SegmentedTabItem(
                            value: _PaymentsTab.ledger,
                            label: 'Ledger',
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: switch (_tab) {
                        _PaymentsTab.thisOrder => _buildThisOrderTab(
                          data: data,
                          selectedOrder: selectedOrder,
                          queuedIds: queuedIds,
                        ),
                        _PaymentsTab.allPayments => _buildAllPaymentsTab(
                          data: data,
                          queuedIds: queuedIds,
                        ),
                        _PaymentsTab.ledger => _buildLedgerTab(data: data),
                      },
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildThisOrderTab({
    required _PaymentsViewData data,
    required Order? selectedOrder,
    required Set<String> queuedIds,
  }) {
    if (selectedOrder == null) {
      return ListView(
        padding: kuralviScreenPadding(context),
        children: const [
          EmptyState(
            icon: Icons.account_balance_wallet_outlined,
            title: 'No orders yet',
            hint: 'Create an order to view member payouts.',
          ),
        ],
      );
    }

    final summary =
        data.summaryByOrder[selectedOrder.id] ??
        const _OrderPayoutSummary(
          totalPayout: 0,
          paid: 0,
          dueNow: 0,
          remainingOnCompletion: 0,
        );
    final orderPayments = data.allPayments
        .where((p) => p.orderId == selectedOrder.id)
        .toList(growable: false);

    // Build rows per allocated member (preserving allocation order).
    final rows = <_MemberOrderPaymentRow>[];
    final seenMemberIds = <String>{};
    for (final alloc in selectedOrder.allocations) {
      seenMemberIds.add(alloc.memberId);
      final member = data.membersById[alloc.memberId];
      if (member == null) continue;
      final memberPays = orderPayments
          .where((p) => p.memberId == alloc.memberId)
          .toList(growable: false);
      Payment? preferred;
      for (final p in memberPays) {
        if (p.status == PaymentStatus.due) {
          preferred = p;
          break;
        }
      }
      preferred ??= memberPays.isNotEmpty ? memberPays.first : null;
      final amount = memberPays.fold<int>(0, (s, p) => s + p.amount);
      rows.add(
        _MemberOrderPaymentRow(
          member: member,
          completedUnits: alloc.completed,
          amount: amount,
          payment: preferred,
        ),
      );
    }
    for (final p in orderPayments) {
      if (seenMemberIds.contains(p.memberId)) continue;
      final member = data.membersById[p.memberId];
      if (member == null) continue;
      rows.add(
        _MemberOrderPaymentRow(
          member: member,
          completedUnits: 0,
          amount: p.amount,
          payment: p,
        ),
      );
    }

    final duePayments = orderPayments
        .where(
          (p) => p.status == PaymentStatus.due && !queuedIds.contains(p.id),
        )
        .toList(growable: false);
    final dueButtonAmount = duePayments.fold<int>(0, (s, p) => s + p.amount);
    final scope = KuralviShellScope.of(context);
    final bottomPad = scope != null && scope.isInsideShell
        ? scope.navBarHeight + KuralviSpacing.s24
        : KuralviSpacing.s24;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              KuralviSpacing.screenPadding,
              KuralviSpacing.s4,
              KuralviSpacing.screenPadding,
              KuralviSpacing.s16,
            ),
            children: [
              // Order picker dropdown
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: KuralviSpacing.s12,
                  vertical: KuralviSpacing.s4,
                ),
                decoration: BoxDecoration(
                  color: KuralviColors.surface,
                  borderRadius: BorderRadius.circular(
                    KuralviSpacing.radiusInput,
                  ),
                  border: Border.all(color: KuralviColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      size: 20,
                      color: KuralviColors.primary,
                    ),
                    const SizedBox(width: KuralviSpacing.s8),
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          key: const Key('l19_order_dropdown'),
                          isExpanded: true,
                          value: selectedOrder.id,
                          items: [
                            for (final o in data.orders)
                              DropdownMenuItem<String>(
                                value: o.id,
                                child: Text(
                                  _shortOrderLabel(o),
                                  overflow: TextOverflow.ellipsis,
                                  style: KuralviTypography.subtitle,
                                ),
                              ),
                          ],
                          onChanged: (id) {
                            if (id != null) {
                              setState(() => _selectedOrderId = id);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: KuralviSpacing.s12),

              // Summary card with stacked bar
              SectionCard(
                key: const Key('l19_summary_card'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SummaryAmountRow(
                      label: 'Total payout',
                      amount: summary.totalPayout,
                      valueColor: KuralviColors.textPrimary,
                    ),
                    _SummaryAmountRow(
                      label: 'Paid',
                      amount: summary.paid,
                      valueColor: KuralviColors.success,
                    ),
                    _SummaryAmountRow(
                      label: 'Due now',
                      amount: summary.dueNow,
                      valueColor: summary.dueNow > 0
                          ? KuralviColors.danger
                          : KuralviColors.textPrimary,
                    ),
                    _SummaryAmountRow(
                      label: 'On completion',
                      amount: summary.remainingOnCompletion,
                      valueColor: KuralviColors.textSecondary,
                    ),
                    const SizedBox(height: KuralviSpacing.s8),
                    _StackedPayoutBar(summary: summary),
                  ],
                ),
              ),
              const SizedBox(height: KuralviSpacing.s16),

              const Text(
                'Member payments',
                style: KuralviTypography.subtitle,
              ),
              const SizedBox(height: KuralviSpacing.s8),
              for (final row in rows)
                _buildMemberPaymentCard(
                  order: selectedOrder,
                  row: row,
                  isQueued:
                      row.payment != null &&
                      queuedIds.contains(row.payment!.id),
                ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            KuralviSpacing.screenPadding,
            KuralviSpacing.s8,
            KuralviSpacing.screenPadding,
            bottomPad,
          ),
          child: PrimaryButton(
            key: const Key('l19_pay_all_due_btn'),
            icon: Icons.account_balance_wallet_outlined,
            label:
                'Pay all due (${_formatRupeesIndian(dueButtonAmount)})',
            onPressed: duePayments.isEmpty
                ? null
                : () => unawaited(
                    _openPaySheet(
                      order: selectedOrder,
                      paymentsToPay: duePayments,
                      recipientLabel:
                          '${duePayments.length} members · ${selectedOrder.id}',
                      maskedUpi: 'batch••@mockupi',
                      note: '${selectedOrder.product} – all due',
                      firstName: '${duePayments.length} members',
                      payAll: true,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildMemberPaymentCard({
    required Order order,
    required _MemberOrderPaymentRow row,
    required bool isQueued,
  }) {
    final p = row.payment;
    final Widget pill;
    if (isQueued) {
      pill = const StatusPill(
        variant: StatusPillVariant.pending,
        label: 'Will pay when online',
      );
    } else if (p != null && p.status == PaymentStatus.paid) {
      pill = StatusPill(
        key: Key('l19_paid_${row.member.id}'),
        variant: StatusPillVariant.paid,
        label: 'Paid ✓',
        onTap: () {
          final dateStr = p.paidAt != null
              ? _formatShortDate(p.paidAt!)
              : 'recently';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Paid on $dateStr (${p.method})')),
          );
        },
      );
    } else if (p != null && p.status == PaymentStatus.due) {
      pill = StatusPill(
        key: Key('l19_pay_now_${row.member.id}'),
        variant: StatusPillVariant.payNow,
        label: 'Pay now',
        onTap: () => unawaited(
          _openPaySheet(
            order: order,
            paymentsToPay: [p],
            recipientLabel: row.member.name,
            maskedUpi: _maskUpiId(row.member.upiId),
            note: '${order.product} – ${row.completedUnits} ${order.unit}',
            firstName: row.member.name.split(' ').first,
          ),
        ),
      );
    } else {
      pill = const StatusPill(
        variant: StatusPillVariant.pending,
        label: 'On completion',
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: KuralviSpacing.s12),
      child: SectionCard(
        key: Key('l19_row_${row.member.id}'),
        padding: const EdgeInsets.all(KuralviSpacing.s12),
        child: Row(
          children: [
            MemberAvatar(name: row.member.name),
            const SizedBox(width: KuralviSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.member.name, style: KuralviTypography.subtitle),
                  const SizedBox(height: 2),
                  Text(
                    '${row.completedUnits} ${order.unit} done',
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
                  _formatRupeesIndian(row.amount),
                  style: KuralviTypography.subtitle.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s4),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 145),
                  child: FittedBox(fit: BoxFit.scaleDown, child: pill),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAllPaymentsTab({
    required _PaymentsViewData data,
    required Set<String> queuedIds,
  }) {
    final orderById = {for (final o in data.orders) o.id: o};
    final filtered = data.allPayments
        .where((p) {
          return switch (_allFilter) {
            _AllPaymentsFilter.all => true,
            _AllPaymentsFilter.due => p.status == PaymentStatus.due,
            _AllPaymentsFilter.paid => p.status == PaymentStatus.paid,
          };
        })
        .toList(growable: false)
      ..sort((a, b) {
        if (a.status != b.status) {
          return a.status == PaymentStatus.due ? -1 : 1;
        }
        final ad = a.paidAt ?? DateTime(2000);
        final bd = b.paidAt ?? DateTime(2000);
        return bd.compareTo(ad);
      });

    return ListView(
      padding: kuralviScreenPadding(context),
      children: [
        Wrap(
          spacing: KuralviSpacing.s8,
          runSpacing: KuralviSpacing.s8,
          children: [
            _FilterChipPill(
              label: 'All',
              selected: _allFilter == _AllPaymentsFilter.all,
              onTap: () => setState(() => _allFilter = _AllPaymentsFilter.all),
            ),
            _FilterChipPill(
              label: 'Due',
              selected: _allFilter == _AllPaymentsFilter.due,
              onTap: () => setState(() => _allFilter = _AllPaymentsFilter.due),
            ),
            _FilterChipPill(
              label: 'Paid',
              selected: _allFilter == _AllPaymentsFilter.paid,
              onTap: () => setState(() => _allFilter = _AllPaymentsFilter.paid),
            ),
          ],
        ),
        const SizedBox(height: KuralviSpacing.s12),
        if (filtered.isEmpty)
          const EmptyState(
            icon: Icons.payments_outlined,
            title: 'No matching payments',
            hint: 'Try switching the filter above.',
          )
        else
          for (final p in filtered)
            () {
              final member = data.membersById[p.memberId];
              final order = orderById[p.orderId];
              final memberName = member?.name ?? p.memberId;
              final isQueued = queuedIds.contains(p.id);
              return Padding(
                padding: const EdgeInsets.only(bottom: KuralviSpacing.s12),
                child: SectionCard(
                  padding: const EdgeInsets.all(KuralviSpacing.s12),
                  child: Row(
                    children: [
                      MemberAvatar(name: memberName),
                      const SizedBox(width: KuralviSpacing.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(memberName, style: KuralviTypography.subtitle),
                            const SizedBox(height: 2),
                            Text(
                              '${p.orderId} · ${order?.product ?? ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
                            _formatRupeesIndian(p.amount),
                            style: KuralviTypography.subtitle.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: KuralviSpacing.s4),
                          if (isQueued)
                            const StatusPill(
                              variant: StatusPillVariant.pending,
                              label: 'Will pay when online',
                            )
                          else if (p.status == PaymentStatus.paid)
                            const StatusPill(
                              variant: StatusPillVariant.paid,
                              label: 'Paid ✓',
                            )
                          else
                            StatusPill(
                              variant: StatusPillVariant.payNow,
                              label: 'Pay now',
                              onTap: order == null || member == null
                                  ? null
                                  : () => unawaited(
                                      _openPaySheet(
                                        order: order,
                                        paymentsToPay: [p],
                                        recipientLabel: member.name,
                                        maskedUpi: _maskUpiId(member.upiId),
                                        note: order.product,
                                        firstName: member.name.split(' ').first,
                                      ),
                                    ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }(),
      ],
    );
  }

  Widget _buildLedgerTab({required _PaymentsViewData data}) {
    final netMonth = data.monthIn - data.monthOut;
    return ListView(
      padding: kuralviScreenPadding(context),
      children: [
        SectionCard(
          key: const Key('l19_ledger_month_card'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'This month summary',
                style: KuralviTypography.subtitle,
              ),
              const SizedBox(height: KuralviSpacing.s8),
              _SummaryAmountRow(
                label: 'Money in',
                amount: data.monthIn,
                valueColor: KuralviColors.success,
              ),
              _SummaryAmountRow(
                label: 'Money out',
                amount: data.monthOut,
                valueColor: KuralviColors.danger,
              ),
              const Divider(color: KuralviColors.border),
              _SummaryAmountRow(
                label: 'Month net',
                amount: netMonth,
                valueColor: KuralviColors.primary,
              ),
            ],
          ),
        ),
        const SizedBox(height: KuralviSpacing.s12),
        for (final entry in data.ledgerEntries)
          Padding(
            padding: const EdgeInsets.only(bottom: KuralviSpacing.s8),
            child: SectionCard(
              padding: const EdgeInsets.all(KuralviSpacing.s12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.title, style: KuralviTypography.subtitle),
                        const SizedBox(height: 2),
                        Text(
                          '${_formatShortDate(entry.date)} · '
                          '${entry.subtitle}',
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
                        '${entry.delta >= 0 ? '+' : '-'}'
                        '${_formatRupeesIndian(entry.delta.abs())}',
                        style: KuralviTypography.subtitle.copyWith(
                          fontWeight: FontWeight.w700,
                          color: entry.delta >= 0
                              ? KuralviColors.success
                              : KuralviColors.textPrimary,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Bal ${_formatRupeesIndian(entry.runningBalance)}',
                        style: KuralviTypography.caption.copyWith(
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _SummaryAmountRow extends StatelessWidget {
  const _SummaryAmountRow({
    required this.label,
    required this.amount,
    required this.valueColor,
  });

  final String label;
  final int amount;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: KuralviSpacing.s4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: KuralviTypography.body)),
          Text(
            _formatRupeesIndian(amount),
            style: KuralviTypography.subtitle.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w700,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _StackedPayoutBar extends StatelessWidget {
  const _StackedPayoutBar({required this.summary});

  final _OrderPayoutSummary summary;

  @override
  Widget build(BuildContext context) {
    final total = summary.totalPayout;
    if (total <= 0) {
      return const KProgressBar(value: 0);
    }
    final paidFlex = math.max(0, summary.paid);
    final dueFlex = math.max(0, summary.dueNow);
    final remFlex = math.max(0, summary.remainingOnCompletion);
    return ClipRRect(
      borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
      child: SizedBox(
        height: 8,
        child: Row(
          children: [
            if (paidFlex > 0)
              Expanded(
                flex: paidFlex,
                child: const ColoredBox(color: KuralviColors.success),
              ),
            if (dueFlex > 0)
              Expanded(
                flex: dueFlex,
                child: const ColoredBox(color: KuralviColors.danger),
              ),
            if (remFlex > 0)
              Expanded(
                flex: remFlex,
                child: const ColoredBox(color: KuralviColors.border),
              ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? KuralviColors.primaryLight : KuralviColors.surface,
      borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(
            horizontal: KuralviSpacing.s16,
            vertical: KuralviSpacing.s8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
            border: Border.all(
              color: selected ? KuralviColors.primary : KuralviColors.border,
            ),
          ),
          child: Text(
            label,
            style: KuralviTypography.label.copyWith(
              color: selected
                  ? KuralviColors.primary
                  : KuralviColors.textSecondary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

enum _UpiStep { confirm, processing, success }

class _UpiPaySheet extends StatefulWidget {
  const _UpiPaySheet({
    required this.recipientLabel,
    required this.maskedUpi,
    required this.amount,
    required this.note,
    required this.firstName,
    required this.onExecute,
  });

  final String recipientLabel;
  final String maskedUpi;
  final int amount;
  final String note;
  final String firstName;
  final Future<bool> Function() onExecute;

  @override
  State<_UpiPaySheet> createState() => _UpiPaySheetState();
}

class _UpiPaySheetState extends State<_UpiPaySheet> {
  _UpiStep _step = _UpiStep.confirm;
  late final String _utr =
      'KRV2612${1000 + DateTime.now().millisecond * 8 % 9000}';

  Future<void> _submit() async {
    setState(() => _step = _UpiStep.processing);
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    final paidOnline = await widget.onExecute();
    if (!mounted) return;
    if (!paidOnline) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Offline: queued — will pay when online.'),
        ),
      );
      return;
    }
    setState(() => _step = _UpiStep.success);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        key: const Key('l19_upi_sheet'),
        padding: const EdgeInsets.all(KuralviSpacing.s20),
        child: switch (_step) {
          _UpiStep.confirm => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.recipientLabel,
                      style: KuralviTypography.title,
                    ),
                  ),
                  const StatusPill(
                    variant: StatusPillVariant.pending,
                    label: 'UPI (demo)',
                  ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s8),
              Text(
                'UPI ID: ${widget.maskedUpi}',
                style: KuralviTypography.body,
              ),
              const SizedBox(height: KuralviSpacing.s4),
              Text(
                widget.note,
                style: KuralviTypography.caption,
              ),
              const SizedBox(height: KuralviSpacing.s16),
              Text(
                _formatRupeesIndian(widget.amount),
                style: KuralviTypography.display.copyWith(
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              const SizedBox(height: KuralviSpacing.s16),
              PrimaryButton(
                key: const Key('l19_upi_pay_btn'),
                label: 'Pay with UPI',
                onPressed: () => unawaited(_submit()),
              ),
            ],
          ),
          _UpiStep.processing => const Padding(
            padding: EdgeInsets.symmetric(vertical: KuralviSpacing.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: KuralviColors.primary),
                SizedBox(height: KuralviSpacing.s16),
                Text(
                  'Processing UPI (demo)…',
                  style: KuralviTypography.subtitle,
                ),
              ],
            ),
          ),
          _UpiStep.success => Column(
            key: const Key('l19_upi_success'),
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.4, end: 1),
                duration: const Duration(milliseconds: 350),
                builder: _scaleTick,
              ),
              const SizedBox(height: KuralviSpacing.s12),
              Text(
                _formatRupeesIndian(widget.amount),
                style: KuralviTypography.display.copyWith(
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              const SizedBox(height: KuralviSpacing.s4),
              Text('Ref $_utr · UPI (demo)', style: KuralviTypography.caption),
              const SizedBox(height: KuralviSpacing.s8),
              Text(
                'Message sent to ${widget.firstName}',
                style: KuralviTypography.subtitle.copyWith(
                  color: KuralviColors.success,
                ),
              ),
              const SizedBox(height: KuralviSpacing.s16),
              PrimaryButton(
                key: const Key('l19_upi_done_btn'),
                label: 'Done',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        },
      ),
    );
  }

  static Widget _scaleTick(BuildContext _, double value, Widget? __) {
    return Transform.scale(
      scale: value,
      child: const Icon(
        Icons.check_circle_rounded,
        size: 64,
        color: KuralviColors.success,
      ),
    );
  }
}
