import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

/// Light card showing quoted Tamil/English speech transcript.
class TranscriptBubble extends StatelessWidget {
  const TranscriptBubble({
    required this.text,
    this.placeholder,
    this.onDarkSurface = false,
    super.key,
  });

  final String text;
  final String? placeholder;
  final bool onDarkSurface;

  @override
  Widget build(BuildContext context) {
    final trimmed = text.trim();
    final isEmpty = trimmed.isEmpty;
    final display = isEmpty ? (placeholder ?? '...') : '"$trimmed"';

    final bgColor = onDarkSurface
        ? KuralviColors.onPrimary.withValues(alpha: 0.12)
        : (isEmpty ? KuralviColors.surface : KuralviColors.primaryLight);
    final borderColor = onDarkSurface
        ? KuralviColors.onPrimary.withValues(alpha: 0.22)
        : KuralviColors.border;
    final quoteColor = onDarkSurface
        ? KuralviColors.onPrimary.withValues(alpha: 0.85)
        : (isEmpty ? KuralviColors.textSecondary : KuralviColors.primary);
    final textColor = onDarkSurface
        ? KuralviColors.onPrimary
        : (isEmpty ? KuralviColors.textSecondary : KuralviColors.textPrimary);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(KuralviSpacing.s16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        border: Border.all(color: borderColor),
        boxShadow: onDarkSurface ? null : KuralviSpacing.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.format_quote_rounded, size: 20, color: quoteColor),
          const SizedBox(width: KuralviSpacing.s8),
          Expanded(
            child: Text(
              display,
              style: KuralviTypography.body.copyWith(
                color: textColor,
                fontStyle: isEmpty ? FontStyle.normal : FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
