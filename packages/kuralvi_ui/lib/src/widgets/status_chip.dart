import 'package:flutter/material.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

enum StatusChipKind { onTrack, behind, paidSimulated, waiting }

/// Status indicator pairing icon + word + colour (`docs/15` §5).
class StatusChip extends StatelessWidget {
  const StatusChip({
    required this.kind,
    this.labelOverride,
    super.key,
  });

  final StatusChipKind kind;
  final String? labelOverride;

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final (IconData icon, String label, Color fg, Color bg) = switch (kind) {
      StatusChipKind.onTrack => (
          Icons.check_circle_outline_rounded,
          l10n.statusOnTrack,
          KuralviColors.success500,
          KuralviColors.success100,
        ),
      StatusChipKind.behind => (
          Icons.warning_amber_rounded,
          l10n.statusBehind,
          KuralviColors.danger500,
          KuralviColors.danger100,
        ),
      StatusChipKind.paidSimulated => (
          Icons.payments_outlined,
          l10n.statusPaidSimulated,
          KuralviColors.success500,
          KuralviColors.success100,
        ),
      StatusChipKind.waiting => (
          Icons.schedule_rounded,
          l10n.statusWaiting,
          KuralviColors.warning500,
          KuralviColors.warning100,
        ),
    };

    final displayLabel = labelOverride ?? label;

    return Semantics(
      label: displayLabel,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: KuralviSpacing.s12,
          vertical: KuralviSpacing.s4,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusChip),
          border: Border.all(color: fg.withValues(alpha: 0.25)),
        ),
        child: Text.rich(
          TextSpan(
            children: [
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: const EdgeInsets.only(right: KuralviSpacing.s8),
                  child: Icon(icon, size: 18, color: fg),
                ),
              ),
              TextSpan(
                text: displayLabel,
                style: KuralviTypography.caption.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
