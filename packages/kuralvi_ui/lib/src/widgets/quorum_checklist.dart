import 'package:flutter/material.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

final class QuorumItem {
  const QuorumItem({
    required this.label,
    required this.actor,
    required this.completed,
    this.timeLabel,
  });

  final String label;
  final String actor;
  final bool completed;
  final String? timeLabel;
}

/// Group payout approval checklist (`docs/15` §5); explains why release is disabled.
class QuorumChecklist extends StatelessWidget {
  const QuorumChecklist({
    required this.items,
    required this.primaryLabel,
    required this.onPrimaryPressed,
    this.disabledReason,
    super.key,
  });

  final List<QuorumItem> items;
  final String primaryLabel;
  final VoidCallback? onPrimaryPressed;
  final String? disabledReason;

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final allDone = items.every((e) => e.completed);
    final canPress = allDone && onPrimaryPressed != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(KuralviSpacing.s16),
      decoration: BoxDecoration(
        color: KuralviColors.surface,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        border: Border.all(color: KuralviColors.border),
        boxShadow: KuralviSpacing.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.quorumTitle, style: KuralviTypography.title),
          const SizedBox(height: KuralviSpacing.s12),
          for (var i = 0; i < items.length; i++) ...[
            _QuorumRow(item: items[i]),
            if (i < items.length - 1) const SizedBox(height: KuralviSpacing.s8),
          ],
          const SizedBox(height: KuralviSpacing.s16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: canPress ? onPrimaryPressed : null,
              child: Text(primaryLabel),
            ),
          ),
          if (!canPress &&
              disabledReason != null &&
              disabledReason!.isNotEmpty) ...[
            const SizedBox(height: KuralviSpacing.s8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: KuralviColors.warning500,
                ),
                const SizedBox(width: KuralviSpacing.s8),
                Expanded(
                  child: Text(
                    disabledReason!,
                    style: KuralviTypography.caption.copyWith(
                      color: KuralviColors.warning500,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _QuorumRow extends StatelessWidget {
  const _QuorumRow({required this.item});

  final QuorumItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          item.completed
              ? Icons.check_box_rounded
              : Icons.check_box_outline_blank_rounded,
          color: item.completed
              ? KuralviColors.success500
              : KuralviColors.textSecondary,
          size: 24,
        ),
        const SizedBox(width: KuralviSpacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.label,
                style: KuralviTypography.body.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                item.timeLabel == null
                    ? item.actor
                    : '${item.actor} · ${item.timeLabel}',
                style: KuralviTypography.caption,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
