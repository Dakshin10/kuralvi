import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';
import 'package:kuralvi_ui/src/widgets/status_chip.dart';

/// Order/member progress card with labelled % bar and today's target (`docs/15` §5).
class ProgressCard extends StatelessWidget {
  const ProgressCard({
    required this.title,
    required this.assignedUnits,
    required this.completedUnits,
    required this.dueLabel,
    required this.todayTargetLabel,
    this.status = StatusChipKind.onTrack,
    this.onTap,
    super.key,
  });

  final String title;
  final int assignedUnits;
  final int completedUnits;
  final String dueLabel;
  final String todayTargetLabel;
  final StatusChipKind status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pctInt = assignedUnits <= 0
        ? 0
        : ((completedUnits * 100) ~/ assignedUnits).clamp(0, 100);
    final fraction = assignedUnits <= 0
        ? 0.0
        : (completedUnits / assignedUnits).clamp(0.0, 1.0);
    final duration = KuralviSpacing.effectiveDuration(context);

    return Material(
      color: KuralviColors.surface,
      borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
      child: InkWell(
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(KuralviSpacing.s16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
            border: Border.all(color: KuralviColors.border),
            boxShadow: KuralviSpacing.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(title, style: KuralviTypography.title),
                  ),
                  const SizedBox(width: KuralviSpacing.s8),
                  Flexible(child: StatusChip(kind: status)),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s8),
              Wrap(
                spacing: KuralviSpacing.s12,
                runSpacing: KuralviSpacing.s4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '$completedUnits / $assignedUnits',
                    style: KuralviTypography.bodyLg.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFamily: KuralviTypography.displayFontFamily,
                    ),
                  ),
                  Text(
                    '$pctInt%',
                    style: KuralviTypography.body.copyWith(
                      color: KuralviColors.primary700,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s8),
              ClipRRect(
                borderRadius: BorderRadius.circular(KuralviSpacing.radiusChip),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: fraction, end: fraction),
                  duration: duration,
                  curve: KuralviSpacing.motionCurve,
                  builder: (context, value, _) {
                    return LinearProgressIndicator(
                      value: value,
                      minHeight: 10,
                      backgroundColor: KuralviColors.primary100,
                      color: status == StatusChipKind.behind
                          ? KuralviColors.danger500
                          : KuralviColors.primary500,
                    );
                  },
                ),
              ),
              const SizedBox(height: KuralviSpacing.s12),
              Wrap(
                spacing: KuralviSpacing.s8,
                runSpacing: KuralviSpacing.s4,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: KuralviSpacing.s8,
                      vertical: KuralviSpacing.s4,
                    ),
                    decoration: BoxDecoration(
                      color: KuralviColors.primary50,
                      borderRadius:
                          BorderRadius.circular(KuralviSpacing.radiusChip),
                    ),
                    child: Text(
                      dueLabel,
                      style: KuralviTypography.caption.copyWith(
                        color: KuralviColors.primary700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    todayTargetLabel,
                    style: KuralviTypography.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
