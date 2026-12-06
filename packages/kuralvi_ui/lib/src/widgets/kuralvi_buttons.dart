import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

/// Full-width primary filled action button (52px height, radius 14).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.fullWidth = true,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: KuralviColors.onPrimary,
            ),
          )
        : Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );

    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(
          fullWidth ? double.infinity : KuralviSpacing.minTouchTarget,
          KuralviSpacing.primaryButtonHeight,
        ),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return KuralviColors.border;
        if (states.contains(WidgetState.pressed)) {
          return KuralviColors.primaryDark;
        }
        return KuralviColors.primary;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return KuralviColors.textSecondary;
        }
        return KuralviColors.onPrimary;
      }),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusButton),
        ),
      ),
      textStyle: WidgetStatePropertyAll(
        KuralviTypography.subtitle.copyWith(color: KuralviColors.onPrimary),
      ),
      elevation: const WidgetStatePropertyAll(0),
    );

    final button = icon != null && !isLoading
        ? FilledButton(
            onPressed: onPressed,
            style: style,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: KuralviSpacing.s8),
                Flexible(child: child),
              ],
            ),
          )
        : FilledButton(
            onPressed: isLoading ? null : onPressed,
            style: style,
            child: child,
          );

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Outlined green secondary button (52px height, radius 14).
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.fullWidth = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final style = OutlinedButton.styleFrom(
      minimumSize: Size(
        fullWidth ? double.infinity : KuralviSpacing.minTouchTarget,
        KuralviSpacing.primaryButtonHeight,
      ),
      foregroundColor: KuralviColors.primary,
      backgroundColor: KuralviColors.surface,
      side: BorderSide(
        color: onPressed == null ? KuralviColors.border : KuralviColors.primary,
        width: 1.5,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusButton),
      ),
      textStyle: KuralviTypography.subtitle.copyWith(
        color: KuralviColors.primary,
      ),
    );

    final labelWidget = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    final button = icon != null
        ? OutlinedButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(icon, size: 20),
            label: labelWidget,
          )
        : OutlinedButton(
            onPressed: onPressed,
            style: style,
            child: labelWidget,
          );

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}
