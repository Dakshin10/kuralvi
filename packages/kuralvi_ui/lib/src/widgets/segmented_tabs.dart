import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

final class SegmentedTabItem<T> {
  const SegmentedTabItem({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final IconData? icon;
}

/// Pill-style segmented tabs (Material 3 segmented control). The selected
/// tab uses the leaf container, a check icon and forest text. Labels wrap
/// instead of overflowing at large font sizes.
class SegmentedTabs<T> extends StatelessWidget {
  const SegmentedTabs({
    required this.items,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<SegmentedTabItem<T>> items;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final duration = KuralviSpacing.effectiveDuration(
      context,
      KuralviSpacing.motionFast,
    );

    return Container(
      padding: const EdgeInsets.all(KuralviSpacing.s4),
      decoration: BoxDecoration(
        color: KuralviColors.surface,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
        border: Border.all(color: KuralviColors.border),
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: _SegmentedTabButton<T>(
                item: item,
                isSelected: item.value == selected,
                duration: duration,
                onTap: () => onChanged(item.value),
              ),
            ),
        ],
      ),
    );
  }
}

class _SegmentedTabButton<T> extends StatelessWidget {
  const _SegmentedTabButton({
    required this.item,
    required this.isSelected,
    required this.duration,
    required this.onTap,
  });

  final SegmentedTabItem<T> item;
  final bool isSelected;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = isSelected ? KuralviColors.primary : KuralviColors.textSecondary;

    return Semantics(
      button: true,
      selected: isSelected,
      label: item.label,
      child: Material(
        color: KuralviColors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
          child: AnimatedContainer(
            duration: duration,
            curve: KuralviSpacing.motionCurve,
            constraints: const BoxConstraints(
              minHeight: KuralviSpacing.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: KuralviSpacing.s8,
              vertical: KuralviSpacing.s8,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? KuralviColors.primaryLight
                  : KuralviColors.transparent,
              borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Selected segment shows a check (Material 3), so state is
                // never carried by colour alone.
                if (isSelected) ...[
                  Icon(Icons.check_rounded, size: 18, color: fg),
                  const SizedBox(width: KuralviSpacing.s4),
                ] else if (item.icon != null) ...[
                  Icon(item.icon, size: 18, color: fg),
                  const SizedBox(width: KuralviSpacing.s4),
                ],
                Flexible(
                  child: Text(
                    item.label,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: KuralviTypography.label.copyWith(
                      color: fg,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
