import 'package:flutter/material.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

/// Explicit badge marking Simulated/Sandbox integrations (non-negotiable #5).
class SandboxBadge extends StatelessWidget {
  const SandboxBadge({
    this.label,
    this.isSimulatedDisclosure = false,
    super.key,
  });

  final String? label;
  final bool isSimulatedDisclosure;

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final text = label ??
        (isSimulatedDisclosure ? l10n.simulatedDisclosure : l10n.sandboxBadge);

    return Semantics(
      label: text,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: KuralviSpacing.s12,
          vertical: KuralviSpacing.s4,
        ),
        decoration: BoxDecoration(
          color: KuralviColors.accentLight,
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
          border: Border.all(color: KuralviColors.accent.withValues(alpha: 0.45)),
        ),
        child: Text.rich(
          TextSpan(
            children: [
              const WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: EdgeInsets.only(right: KuralviSpacing.s8),
                  child: Icon(
                    Icons.science_outlined,
                    size: 16,
                    color: KuralviColors.warning500,
                  ),
                ),
              ),
              TextSpan(
                text: text,
                style: KuralviTypography.caption.copyWith(
                  color: KuralviColors.warning500,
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
