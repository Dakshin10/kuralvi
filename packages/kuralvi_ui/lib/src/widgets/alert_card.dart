import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

/// Amber-tinted alert card with warning icon, bold title, body, and action.
class AlertCard extends StatelessWidget {
  const AlertCard({
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.onTap,
    this.leadingIcon = Icons.warning_amber_rounded,
    super.key,
  });

  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onTap;
  final IconData leadingIcon;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(KuralviSpacing.s16),
      decoration: BoxDecoration(
        color: KuralviColors.accentLight,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        border: Border.all(color: KuralviColors.accent.withValues(alpha: 0.45)),
        boxShadow: KuralviSpacing.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              leadingIcon,
              color: KuralviColors.warning500,
              size: 24,
            ),
          ),
          const SizedBox(width: KuralviSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: KuralviTypography.subtitle.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s4),
                Text(
                  body,
                  style: KuralviTypography.body.copyWith(
                    color: KuralviColors.textSecondary,
                  ),
                ),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: KuralviSpacing.s12),
                  OutlinedButton(
                    onPressed: onAction,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(
                        KuralviSpacing.minTouchTarget,
                        KuralviSpacing.minTouchTarget,
                      ),
                      backgroundColor: KuralviColors.surface,
                      foregroundColor: KuralviColors.primary,
                      side: const BorderSide(color: KuralviColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          KuralviSpacing.radiusButton,
                        ),
                      ),
                    ),
                    child: Text(actionLabel!),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return content;

    return Material(
      color: KuralviColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        child: content,
      ),
    );
  }
}
