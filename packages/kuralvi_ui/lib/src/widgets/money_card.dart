import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';
import 'package:kuralvi_ui/src/widgets/read_aloud_button.dart';
import 'package:kuralvi_ui/src/widgets/sandbox_badge.dart';
import 'package:kuralvi_ui/src/widgets/status_chip.dart';

/// Violet gradient earnings card (`docs/15` §5): 40 sp amount, status chip, 🔊.
class MoneyCard extends StatelessWidget {
  const MoneyCard({
    required this.title,
    required this.amountText,
    required this.subtitle,
    required this.status,
    required this.onReadAloud,
    this.showSimulatedBadge = false,
    super.key,
  });

  final String title;
  final String amountText;
  final String subtitle;
  final StatusChipKind status;
  final VoidCallback onReadAloud;
  final bool showSimulatedBadge;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(KuralviSpacing.s20),
      decoration: BoxDecoration(
        gradient: KuralviColors.gradientEarn,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        boxShadow: KuralviSpacing.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: KuralviTypography.body.copyWith(
                    color: KuralviColors.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ReadAloudButton(
                onPressed: onReadAloud,
                color: KuralviColors.onPrimary,
              ),
            ],
          ),
          const SizedBox(height: KuralviSpacing.s4),
          Text(
            amountText,
            style: KuralviTypography.moneyXl,
          ),
          const SizedBox(height: KuralviSpacing.s4),
          Text(
            subtitle,
            style: KuralviTypography.caption.copyWith(
              color: KuralviColors.primary100,
            ),
          ),
          const SizedBox(height: KuralviSpacing.s12),
          Wrap(
            spacing: KuralviSpacing.s8,
            runSpacing: KuralviSpacing.s8,
            children: [
              StatusChip(kind: status),
              if (showSimulatedBadge)
                const SandboxBadge(isSimulatedDisclosure: true),
            ],
          ),
        ],
      ),
    );
  }
}
