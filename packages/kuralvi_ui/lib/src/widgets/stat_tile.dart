import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';
import 'package:kuralvi_ui/src/widgets/k_progress_bar.dart';

/// Tinted KPI stat tile. Value turns [KuralviColors.danger] only if
/// [isMoneyOwed] is true and [numericValue] > 0.
class StatTile extends StatelessWidget {
  const StatTile({
    required this.label,
    required this.value,
    this.backgroundColor = KuralviColors.tintMint,
    this.progress,
    this.isBehind = false,
    this.deltaText,
    this.isMoneyOwed = false,
    this.numericValue,
    this.trailing,
    this.onTap,
    super.key,
  });

  final String label;
  final String value;
  final Color backgroundColor;
  final double? progress;
  final bool isBehind;
  final String? deltaText;
  final bool isMoneyOwed;
  final num? numericValue;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final showDanger = isMoneyOwed && (numericValue ?? 0) > 0;
    final valueColor = showDanger
        ? KuralviColors.danger
        : KuralviColors.textPrimary;

    final content = Container(
      padding: const EdgeInsets.all(KuralviSpacing.s16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        border: Border.all(color: KuralviColors.border),
        boxShadow: KuralviSpacing.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: KuralviTypography.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: KuralviSpacing.s8),
          Wrap(
            spacing: KuralviSpacing.s8,
            runSpacing: KuralviSpacing.s4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                value,
                style: KuralviTypography.moneyTitle.copyWith(color: valueColor),
              ),
              if (deltaText != null && deltaText!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KuralviSpacing.s8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: KuralviColors.surface,
                    borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
                    border: Border.all(color: KuralviColors.border),
                  ),
                  child: Text(
                    deltaText!,
                    style: KuralviTypography.caption.copyWith(
                      color: KuralviColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          if (progress != null) ...[
            const SizedBox(height: KuralviSpacing.s8),
            KProgressBar(value: progress!, isBehind: isBehind),
          ],
        ],
      ),
    );

    if (onTap == null) return content;

    return Semantics(
      button: true,
      label: '$label $value',
      child: Material(
        color: KuralviColors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
          child: content,
        ),
      ),
    );
  }
}
