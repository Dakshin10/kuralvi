import 'package:flutter/material.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

const List<String> _months = <String>[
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

String formatShortDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';

/// Whole days from [now] to [deadline], rounded up and never negative.
int daysLeftUntil(DateTime deadline, DateTime now) {
  final hours = deadline.difference(now).inHours;
  return hours <= 0 ? 0 : (hours / 24).ceil();
}

/// Label shown on the order status pill.
enum OrderStatusLabel { active, suggested, draft, completed }

extension OrderStatusLabelText on OrderStatusLabel {
  String get text => switch (this) {
    OrderStatusLabel.active => 'Active',
    OrderStatusLabel.suggested => 'Suggested',
    OrderStatusLabel.draft => 'Draft',
    OrderStatusLabel.completed => 'Completed',
  };
}

OrderStatusLabel resolveStatusLabel(
  KuralviOrderStatus status, {
  required bool hasPendingSuggestion,
}) {
  if (status == KuralviOrderStatus.completed) return OrderStatusLabel.completed;
  if (hasPendingSuggestion) return OrderStatusLabel.suggested;
  if (status == KuralviOrderStatus.draft) return OrderStatusLabel.draft;
  return OrderStatusLabel.active;
}

IconData _iconFor(String product) {
  final lower = product.toLowerCase();
  if (lower.contains('basket')) return Icons.inventory_2_outlined;
  if (lower.contains('mask')) return Icons.masks_outlined;
  return Icons.shopping_bag_outlined;
}

/// White card under the header: product tile, quantity/deadline, status.
class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({
    required this.order,
    required this.daysLeft,
    required this.status,
    super.key,
  });

  final Order order;
  final int daysLeft;
  final OrderStatusLabel status;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      key: const Key('od_summary_card'),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: KuralviColors.tintPeach,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              _iconFor(order.product),
              color: KuralviColors.primary,
              size: 28,
            ),
          ),
          const SizedBox(width: KuralviSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.product, style: KuralviTypography.subtitle),
                const SizedBox(height: KuralviSpacing.s4),
                Text(
                  'Qty: ${order.quantity} · Deadline: '
                  '${formatShortDate(order.deadline)} ($daysLeft days left)',
                  key: const Key('od_summary_line'),
                  style: KuralviTypography.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: KuralviSpacing.s8),
          StatusPill(
            key: const Key('od_status_pill'),
            variant: switch (status) {
              OrderStatusLabel.active ||
              OrderStatusLabel.completed => StatusPillVariant.done,
              _ => StatusPillVariant.pending,
            },
            label: status.text,
          ),
        ],
      ),
    );
  }
}
