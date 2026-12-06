import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

/// Light card showing quoted Tamil/English speech transcript.
class TranscriptBubble extends StatelessWidget {
  const TranscriptBubble({
    required this.text,
    this.placeholder,
    super.key,
  });

  final String text;
  final String? placeholder;

  @override
  Widget build(BuildContext context) {
    final trimmed = text.trim();
    final isEmpty = trimmed.isEmpty;
    final display = isEmpty ? (placeholder ?? '...') : '"$trimmed"';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(KuralviSpacing.s16),
      decoration: BoxDecoration(
        color: isEmpty ? KuralviColors.surface : KuralviColors.primaryLight,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        border: Border.all(color: KuralviColors.border),
        boxShadow: KuralviSpacing.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.format_quote_rounded,
            size: 20,
            color: isEmpty ? KuralviColors.textSecondary : KuralviColors.primary,
          ),
          const SizedBox(width: KuralviSpacing.s8),
          Expanded(
            child: Text(
              display,
              style: KuralviTypography.body.copyWith(
                color: isEmpty
                    ? KuralviColors.textSecondary
                    : KuralviColors.textPrimary,
                fontStyle:
                    isEmpty ? FontStyle.normal : FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
