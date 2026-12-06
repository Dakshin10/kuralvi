import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';

/// Thin pill progress bar. Forest fill, or turmeric when the order/member is
/// behind schedule. ONE rule shared by Home, Orders and Members.
class KProgressBar extends StatelessWidget {
  const KProgressBar({
    required this.value,
    this.isBehind = false,
    this.height = KuralviSpacing.s8,
    super.key,
  });

  final double value;
  final bool isBehind;
  final double height;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    final duration = KuralviSpacing.effectiveDuration(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
      child: TweenAnimationBuilder<double>(
        // No begin value: Flutter animates from the previous value to the new
        // one after a save, and starts at the value on first build.
        tween: Tween<double>(end: clamped),
        duration: duration,
        curve: KuralviSpacing.motionCurve,
        builder: (context, animatedValue, _) {
          return LinearProgressIndicator(
            value: animatedValue,
            minHeight: height,
            backgroundColor: KuralviColors.border,
            color: isBehind ? KuralviColors.accent : KuralviColors.primary,
          );
        },
      ),
    );
  }
}
