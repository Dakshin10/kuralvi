import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';

/// Thin 8px pill progress bar (green fill, or amber when behind schedule).
class KProgressBar extends StatelessWidget {
  const KProgressBar({
    required this.value,
    this.isBehind = false,
    super.key,
  });

  final double value;
  final bool isBehind;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    final duration = KuralviSpacing.effectiveDuration(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: clamped, end: clamped),
        duration: duration,
        curve: KuralviSpacing.motionCurve,
        builder: (context, animatedValue, _) {
          return LinearProgressIndicator(
            value: animatedValue,
            minHeight: KuralviSpacing.s8,
            backgroundColor: KuralviColors.border,
            color: isBehind ? KuralviColors.accent : KuralviColors.primary,
          );
        },
      ),
    );
  }
}
