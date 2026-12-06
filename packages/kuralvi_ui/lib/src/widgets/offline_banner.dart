import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

/// Slim full-width banner displayed when the device is offline.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    this.message = 'Offline — your work is saved on this phone',
    this.onTap,
    super.key,
  });

  final String message;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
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
          if (onTap != null)
            const Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: KuralviColors.textSecondary,
            ),
        ],
      ),
    );

    if (onTap == null) return content;

    return Semantics(
      button: true,
      label: message,
      child: Material(
        color: KuralviColors.transparent,
        child: InkWell(
          key: const Key('offline_banner_tap'),
          onTap: onTap,
          child: content,
        ),
      ),
    );
  }
}
