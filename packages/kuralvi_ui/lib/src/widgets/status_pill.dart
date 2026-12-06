import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

enum StatusPillVariant { paid, payNow, pending, behind, done }

/// Pill-shaped status badge supporting paid, payNow, pending, behind, and done.
class StatusPill extends StatelessWidget {
  const StatusPill({
    required this.variant,
    this.label,
    this.onTap,
    this.fontSize,
    super.key,
  });

  final StatusPillVariant variant;
  final String? label;
  final VoidCallback? onTap;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final (
      String defaultLabel,
      Color bg,
      Color fg,
      Color? borderColor,
      IconData icon,
    ) = switch (variant) {
      StatusPillVariant.paid => (
        'Paid',
        KuralviColors.tintMint,
        KuralviColors.success,
        null,
        Icons.check_rounded,
      ),
      StatusPillVariant.payNow => (
        'Pay now',
        KuralviColors.primaryLight,
        KuralviColors.primary,
        null,
        Icons.payments_outlined,
      ),
      StatusPillVariant.pending => (
        'Pending',
        KuralviColors.background,
        KuralviColors.textSecondary,
        KuralviColors.border,
        Icons.schedule_rounded,
      ),
      // Turmeric fill, always with ink text on top (8.0:1).
      StatusPillVariant.behind => (
        'Behind',
        KuralviColors.accent,
        KuralviColors.textPrimary,
        null,
        Icons.warning_amber_rounded,
      ),
      StatusPillVariant.done => (
        'Done',
        KuralviColors.tintMint,
        KuralviColors.success,
        null,
        Icons.check_circle_outline_rounded,
      ),
    };

    final displayText = label ?? defaultLabel;
    final pill = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: KuralviSpacing.s8,
        vertical: KuralviSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
        border: borderColor == null ? null : Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: fg,
          ),
          const SizedBox(width: KuralviSpacing.s4),
          Flexible(
            child: Text(
              displayText,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: KuralviTypography.labelSm.copyWith(
                color: fg,
                fontSize: fontSize,
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) {
      return Semantics(label: displayText, child: pill);
    }

    return Semantics(
      button: true,
      label: displayText,
      child: Material(
        color: KuralviColors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: KuralviSpacing.minTouchTarget,
              minHeight: KuralviSpacing.minTouchTarget,
            ),
            child: Center(widthFactor: 1, child: pill),
          ),
        ),
      ),
    );
  }
}
