import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

/// Empty-state card with an icon in a tinted circle, title, hint, and
/// optional action button.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    required this.hint,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
    this.onActionLongPress,
    this.actionKey,
    super.key,
  });

  final IconData icon;
  final String title;
  final String hint;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? actionIcon;
  final VoidCallback? onActionLongPress;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(KuralviSpacing.s24),
      decoration: BoxDecoration(
        color: KuralviColors.surface,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        border: Border.all(color: KuralviColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: KuralviColors.textSecondary),
          const SizedBox(height: KuralviSpacing.s12),
          Text(
            title,
            style: KuralviTypography.subtitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: KuralviSpacing.s4),
          Text(
            hint,
            style: KuralviTypography.bodyMd,
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: KuralviSpacing.s16),
            GestureDetector(
              onLongPress: onActionLongPress,
              child: FilledButton.tonalIcon(
                key: actionKey,
                onPressed: onAction,
                icon: actionIcon == null ? null : Icon(actionIcon),
                label: Text(actionLabel!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
