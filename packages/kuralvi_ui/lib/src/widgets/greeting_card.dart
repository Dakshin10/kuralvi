import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

/// Home greeting card showing member/leader name, SHG name & village, and optional illustration.
class GreetingCard extends StatelessWidget {
  const GreetingCard({
    required this.name,
    required this.shgName,
    this.village,
    this.greetingOverride,
    this.illustration,
    super.key,
  });

  final String name;
  final String shgName;
  final String? village;
  final String? greetingOverride;
  final Widget? illustration;

  @override
  Widget build(BuildContext context) {
    final locationLabel = (village != null && village!.trim().isNotEmpty)
        ? '$shgName · ${village!.trim()}'
        : shgName;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(KuralviSpacing.s16),
      decoration: BoxDecoration(
        color: KuralviColors.surface,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        border: Border.all(color: KuralviColors.border),
        boxShadow: KuralviSpacing.cardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  greetingOverride ?? 'Vanakkam, $name! 👋',
                  style: KuralviTypography.title,
                ),
                const SizedBox(height: KuralviSpacing.s4),
                Text(
                  locationLabel,
                  style: KuralviTypography.caption,
                ),
              ],
            ),
          ),
          if (illustration != null) ...[
            const SizedBox(width: KuralviSpacing.s12),
            Flexible(flex: 0, child: illustration!),
          ],
        ],
      ),
    );
  }
}
