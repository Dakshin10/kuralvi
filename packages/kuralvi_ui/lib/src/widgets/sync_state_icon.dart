import 'package:flutter/material.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

enum SyncVisualState { savedLocally, queued, synced, delivered }

/// Sync state indicator with icon + text label (`docs/09` §2, `docs/15` §5).
class SyncStateIcon extends StatelessWidget {
  const SyncStateIcon({
    required this.state,
    this.showLabel = true,
    super.key,
  });

  final SyncVisualState state;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final duration = KuralviSpacing.effectiveDuration(
      context,
      KuralviSpacing.motionFast,
    );

    final (IconData icon, String label, Color color) = switch (state) {
      SyncVisualState.savedLocally => (
          Icons.smartphone_rounded,
          l10n.syncSavedLocally,
          KuralviColors.textSecondary,
        ),
      SyncVisualState.queued => (
          Icons.hourglass_top_rounded,
          l10n.syncQueued,
          KuralviColors.warning500,
        ),
      SyncVisualState.synced => (
          Icons.cloud_done_outlined,
          l10n.syncSynced,
          KuralviColors.success500,
        ),
      SyncVisualState.delivered => (
          Icons.done_all_rounded,
          l10n.syncDelivered,
          KuralviColors.success500,
        ),
    };

    return Semantics(
      label: label,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: KuralviSpacing.motionCurve,
        child: showLabel
            ? Text.rich(
                key: ValueKey((state, showLabel)),
                TextSpan(
                  children: [
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Padding(
                        padding:
                            const EdgeInsets.only(right: KuralviSpacing.s4),
                        child: Icon(icon, size: 18, color: color),
                      ),
                    ),
                    TextSpan(
                      text: label,
                      style: KuralviTypography.caption.copyWith(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              )
            : Icon(
                key: ValueKey((state, showLabel)),
                icon,
                size: 18,
                color: color,
              ),
      ),
    );
  }
}
