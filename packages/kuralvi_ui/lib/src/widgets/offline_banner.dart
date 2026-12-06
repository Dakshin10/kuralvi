import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

/// Slim full-width banner displayed when the device is offline.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    this.message = 'Offline — your work is saved on this phone',
    super.key,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: KuralviSpacing.s16,
        vertical: KuralviSpacing.s8,
      ),
      decoration: const BoxDecoration(
        color: KuralviColors.tintSand,
        border: Border(bottom: BorderSide(color: KuralviColors.border)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            size: 16,
            color: KuralviColors.textSecondary,
          ),
          const SizedBox(width: KuralviSpacing.s8),
          Expanded(
            child: Text(
              message,
              style: KuralviTypography.caption.copyWith(
                color: KuralviColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
