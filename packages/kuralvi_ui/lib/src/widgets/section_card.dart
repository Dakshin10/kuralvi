import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

/// White card with optional title row and trailing action text.
class SectionCard extends StatelessWidget {
  const SectionCard({
    required this.child,
    this.title,
    this.actionLabel,
    this.onActionTap,
    this.onTap,
    this.elevated = false,
    this.padding = const EdgeInsets.all(KuralviSpacing.s16),
    super.key,
  });

  /// level1 shadow. Only the one hero card per screen sets this; every
  /// other surface is level0 (hairline border, no shadow).
  final bool elevated;

  final Widget child;
  final String? title;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  /// Makes the whole card tappable when set.
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        boxShadow: elevated ? KuralviSpacing.cardShadow : null,
      ),
      child: Material(
        color: KuralviColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
          side: const BorderSide(color: KuralviColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null || actionLabel != null) ...[
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: KuralviSpacing.s8,
                      runSpacing: KuralviSpacing.s4,
                      children: [
                        if (title != null)
                          Text(title!, style: KuralviTypography.subtitle),
                        if (actionLabel != null && onActionTap != null)
                          TextButton(
                            onPressed: onActionTap,
                            style: TextButton.styleFrom(
                              minimumSize: const Size(
                                KuralviSpacing.minTouchTarget,
                                KuralviSpacing.minTouchTarget,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: KuralviSpacing.s8,
                              ),
                            ),
                            child: Text(actionLabel!),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: KuralviSpacing.s8),
                ],
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
