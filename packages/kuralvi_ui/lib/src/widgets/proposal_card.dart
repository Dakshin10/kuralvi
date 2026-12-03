import 'package:flutter/material.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

enum ProposalKind { allocation, reassignment, buyerExtension, payout }

/// Agent proposal card with "Suggested by Kuralvi" badge & approval buttons (`docs/15` §5).
class ProposalCard extends StatelessWidget {
  const ProposalCard({
    required this.kind,
    required this.reason,
    required this.impactLine,
    required this.onApprove,
    this.onEdit,
    this.onNotNow,
    super.key,
  });

  final ProposalKind kind;
  final String reason;
  final String impactLine;
  final VoidCallback onApprove;
  final VoidCallback? onEdit;
  final VoidCallback? onNotNow;

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final icon = switch (kind) {
      ProposalKind.allocation => Icons.groups_2_outlined,
      ProposalKind.reassignment => Icons.swap_horiz_rounded,
      ProposalKind.buyerExtension => Icons.event_repeat_rounded,
      ProposalKind.payout => Icons.account_balance_wallet_outlined,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(KuralviSpacing.s16),
      decoration: BoxDecoration(
        color: KuralviColors.surface,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        border: Border.all(color: KuralviColors.primary200, width: 1.5),
        boxShadow: KuralviSpacing.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(KuralviSpacing.s8),
                decoration: BoxDecoration(
                  color: KuralviColors.primary100,
                  borderRadius:
                      BorderRadius.circular(KuralviSpacing.radiusChip),
                ),
                child: Icon(icon, color: KuralviColors.primary700, size: 22),
              ),
              const SizedBox(width: KuralviSpacing.s12),
              Expanded(
                child: Container(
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
                    l10n.suggestedByKuralvi,
                    style: KuralviTypography.caption.copyWith(
                      color: KuralviColors.primary700,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: KuralviSpacing.s12),
          Text(reason, style: KuralviTypography.body),
          const SizedBox(height: KuralviSpacing.s8),
          Text(
            impactLine,
            style: KuralviTypography.body.copyWith(
              color: KuralviColors.success500,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: KuralviSpacing.s16),
          Wrap(
            spacing: KuralviSpacing.s8,
            runSpacing: KuralviSpacing.s8,
            children: [
              FilledButton.icon(
                onPressed: onApprove,
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: Text(l10n.approve),
              ),
              if (onEdit != null)
                OutlinedButton(
                  onPressed: onEdit,
                  child: Text(l10n.edit),
                ),
              if (onNotNow != null)
                TextButton(
                  onPressed: onNotNow,
                  child: Text(l10n.notNow),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
