import 'package:flutter/material.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

/// Dashed-border banner labelling roadmap/unimplemented areas (`docs/15` §5).
class RoadmapBanner extends StatelessWidget {
  const RoadmapBanner({
    this.title,
    this.subtitle,
    super.key,
  });

  final String? title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final heading = title ?? l10n.roadmapBanner;

    return Semantics(
      label: heading,
      child: CustomPaint(
        painter: _DashedBorderPainter(
          color: KuralviColors.primary400,
          radius: KuralviSpacing.radiusCard,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(KuralviSpacing.s16),
          decoration: BoxDecoration(
            color: KuralviColors.primary50,
            borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.route_rounded,
                color: KuralviColors.primary700,
                size: 24,
              ),
              const SizedBox(width: KuralviSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      heading,
                      style: KuralviTypography.body.copyWith(
                        color: KuralviColors.primary700,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: KuralviSpacing.s4),
                      Text(
                        subtitle!,
                        style: KuralviTypography.caption.copyWith(
                          color: KuralviColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dashWidth = 8.0;
    const dashSpace = 5.0;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(
          metric.extractPath(
            distance,
            next < metric.length ? next : metric.length,
          ),
          paint,
        );
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      color != oldDelegate.color || radius != oldDelegate.radius;
}
