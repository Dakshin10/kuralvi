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
    super.key,
  });

  final StatusPillVariant variant;
  final String? label;
  final VoidCallback? onTap;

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
        KuralviColors.success,
        KuralviColors.onPrimary,
        null,
        Icons.check_rounded,
      ),
      StatusPillVariant.payNow => (
        'Pay Now',
        KuralviColors.accent,
        KuralviColors.textPrimary,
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
      StatusPillVariant.behind => (
        'Behind',
        KuralviColors.accentLight,
        KuralviColors.textPrimary,
        KuralviColors.accent,
        Icons.warning_amber_rounded,
      ),
      StatusPillVariant.done => (
        'Done',
        KuralviColors.tintMint,
        KuralviColors.primary,
        KuralviColors.border,
        Icons.check_circle_outline_rounded,
      ),
    };

    final displayText = label ?? defaultLabel;
    final pill = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: KuralviSpacing.s12,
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
            color: variant == StatusPillVariant.behind
                ? KuralviColors.accent
                : fg,
          ),
          const SizedBox(width: KuralviSpacing.s4),
          Flexible(
            child: Text(
              displayText,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: KuralviTypography.caption.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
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
