import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

/// The member's assigned and completed units on every active group order, read
/// from the repository so leader changes (allocation, work moved) show up.
/// Renders nothing when the member has no work.
class MyRepoWorkSection extends ConsumerWidget {
  const MyRepoWorkSection({required this.memberId, super.key});

  final String memberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref
        .watch(ordersProvider(KuralviOrderStatus.active))
        .valueOrNull;
    final mine = <(Order, Allocation)>[
      for (final o in orders ?? const <Order>[])
        for (final a in o.allocations)
          if (a.memberId == memberId && a.assigned > 0) (o, a),
    ];
    if (mine.isEmpty) return const SizedBox.shrink();

    return Column(
      key: const Key('m04_repo_work'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (order, line) in mine) ...[
          SectionCard(
            key: Key('m04_work_${order.id}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${order.id} · ${order.product}',
                  style: KuralviTypography.subtitle,
                ),
                const SizedBox(height: KuralviSpacing.s8),
                Text(
                  '${line.completed} / ${line.assigned} ${order.unit}',
                  style: KuralviTypography.body,
                ),
                const SizedBox(height: KuralviSpacing.s8),
                KProgressBar(value: line.completionFraction.clamp(0.0, 1.0)),
              ],
            ),
          ),
          const SizedBox(height: KuralviSpacing.s12),
        ],
      ],
    );
  }
}
