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

/// Leader Payments overview screen (`Payments` bottom tab).
class L19PaymentsScreen extends ConsumerWidget {
  const L19PaymentsScreen({super.key});

  Future<
    ({
      int pendingPaise,
      int paidPaise,
      List<({OrderData order, LedgerData? ledger})> items,
    })
  >
  _load(WidgetRef ref) async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final orders = await db.getOrdersForGroup(profile.groupId);
    final ledgers = await db.getLedgersForGroup(profile.groupId);
    final ledgerByOrder = {for (final l in ledgers) l.orderId: l};

    var pendingPaise = 0;
    var paidPaise = 0;
    final items = <({OrderData order, LedgerData? ledger})>[];

    for (final order in orders) {
      final ledger = ledgerByOrder[order.id];
      if (ledger != null) {
        if (ledger.status == 'paid') {
          paidPaise += ledger.totalNetPaise;
        } else {
          pendingPaise += ledger.totalNetPaise;
        }
      }
      items.add((order: order, ledger: ledger));
    }

    return (
      pendingPaise: pendingPaise,
      paidPaise: paidPaise,
      items: items,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    ref.watch(dataRevisionProvider);

    return FutureBuilder(
      future: _load(ref),
      builder: (context, snapshot) {
        final data = snapshot.data;
        final pendingPaise = data?.pendingPaise ?? 0;
        final paidPaise = data?.paidPaise ?? 0;
        final items =
            data?.items ?? const <({OrderData order, LedgerData? ledger})>[];

        return KuralviPageScaffold(
          title: l10n.l01PendingPayouts,
          isTabRoot: true,
          spokenSummary: '${l10n.l01PendingPayouts}: ₹${pendingPaise ~/ 100}',
          body: ListView(
            padding: kuralviScreenPadding(context),
            children: [
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: l10n.l01PendingPayouts,
                      value: '₹${pendingPaise ~/ 100}',
                      backgroundColor: KuralviColors.tintPeach,
                      isMoneyOwed: true,
                      numericValue: pendingPaise,
                    ),
                  ),
                  const SizedBox(width: KuralviSpacing.s12),
                  Expanded(
                    child: StatTile(
                      label: l10n.statusPaidSimulated,
                      value: '₹${paidPaise ~/ 100}',
                      backgroundColor: KuralviColors.tintMint,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s16),
              if (items.isEmpty)
                EmptyState(
                  icon: Icons.account_balance_wallet_outlined,
                  title: l10n.l01PendingPayouts,
                  hint: 'Create or complete an order to compute payouts.',
                  actionLabel: l10n.navOrders,
                  onAction: () => context.go('/l/orders'),
                )
              else
                for (final entry in items) ...[
                  SectionCard(
                    child: InkWell(
                      onTap: () {
                        if (entry.ledger != null) {
                          context.push('/l/orders/${entry.order.id}/payout');
                        } else {
                          context.push('/l/orders/${entry.order.id}/ledger');
                        }
                      },
                      borderRadius: BorderRadius.circular(
                        KuralviSpacing.radiusCard,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.order.productName,
                                  style: KuralviTypography.subtitle,
                                ),
                                const SizedBox(height: KuralviSpacing.s4),
                                Text(
                                  entry.ledger == null
                                      ? '${entry.order.quantity} units · Compute ledger'
                                      : 'Net ₹${entry.ledger!.totalNetPaise ~/ 100} · ${entry.ledger!.status}',
                                  style: KuralviTypography.caption,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: KuralviSpacing.s8),
                          if (entry.ledger?.status == 'paid')
                            const StatusPill(variant: StatusPillVariant.paid)
                          else if (entry.ledger?.status == 'published' ||
                              entry.ledger?.status == 'approved')
                            StatusPill(
                              variant: StatusPillVariant.payNow,
                              onTap: () => context.push(
                                '/l/orders/${entry.order.id}/payout',
                              ),
                            )
                          else
                            StatusPill(
                              variant: StatusPillVariant.pending,
                              label: entry.order.status == OrderStatus.draft.name
                                  ? 'Draft'
                                  : 'Pending',
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: KuralviSpacing.s12),
                ],
            ],
          ),
        );
      },
    );
  }
}
