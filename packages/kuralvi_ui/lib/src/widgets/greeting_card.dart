import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

/// Home greeting card showing member/leader name, SHG details, and optional illustration.
class GreetingCard extends StatelessWidget {
  const GreetingCard({
    required this.name,
    required this.shgName,
    this.village,
    this.subtitle,
    this.caption,
    this.greetingOverride,
    this.illustration,
    super.key,
  });

  final String name;
  final String shgName;
  final String? village;
  final String? subtitle;
  final String? caption;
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
                if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                  Text(
                    subtitle!,
                    style: KuralviTypography.label.copyWith(
                      color: KuralviColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (caption != null && caption!.trim().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(caption!, style: KuralviTypography.caption),
                  ],
                ] else
                  Text(
                    (caption?.trim().isNotEmpty ?? false)
                        ? caption!
                        : locationLabel,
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
