import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';

/// Loading placeholder with the same shape as the real content. It pulses
/// softly and is completely static when the system asks to remove
/// animations.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({
    this.width,
    this.height = 16,
    this.radius = KuralviSpacing.radiusInput,
    super.key,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final color = Color.lerp(
            KuralviColors.border,
            KuralviColors.outline,
            _controller.value * 0.6,
          );
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(widget.radius),
            ),
          );
        },
      ),
    );
  }
}

/// A grouped surface made of [rows] skeleton rows (avatar/icon + two lines).
class SkeletonRows extends StatelessWidget {
  const SkeletonRows({this.rows = 3, this.leading = true, super.key});

  final int rows;
  final bool leading;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: Container(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        decoration: BoxDecoration(
          color: KuralviColors.surface,
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
          border: Border.all(color: KuralviColors.border),
        ),
        child: Column(
          children: [
            for (var i = 0; i < rows; i++) ...[
              if (i > 0) const SizedBox(height: KuralviSpacing.s16),
              Row(
                children: [
                  if (leading) ...[
                    const SkeletonBox(
                      width: 44,
                      height: 44,
                      radius: KuralviSpacing.radiusPill,
                    ),
                    const SizedBox(width: KuralviSpacing.s12),
                  ],
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(width: 160),
                        SizedBox(height: KuralviSpacing.s8),
                        SkeletonBox(height: 12),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
