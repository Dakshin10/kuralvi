import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';
import 'package:kuralvi_ui/src/widgets/k_progress_bar.dart';
import 'package:kuralvi_ui/src/widgets/member_avatar.dart';

/// Row showing member avatar, name, "done / assigned", percentage, and thin progress bar.
class MemberProgressRow extends StatelessWidget {
  const MemberProgressRow({
    required this.name,
    required this.done,
    required this.assigned,
    this.isBehind = false,
    this.subtitle,
    this.trailing,
    this.onTap,
    super.key,
  });

  final String name;
  final int done;
  final int assigned;
  final bool isBehind;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pct = assigned > 0 ? ((done * 100) ~/ assigned).clamp(0, 100) : 0;
    final frac = assigned > 0 ? (done / assigned).clamp(0.0, 1.0) : 0.0;

    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: KuralviSpacing.s8),
      child: Row(
        children: [
          MemberAvatar(name: name),
          const SizedBox(width: KuralviSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: KuralviSpacing.s8,
                    runSpacing: KuralviSpacing.s4,
                    children: [
                      Text(
                        name,
                        style: KuralviTypography.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '$done / $assigned · $pct%',
                        style: KuralviTypography.label.copyWith(
                          color: isBehind
                              ? KuralviColors.warning500
                              : KuralviColors.primary,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: KuralviTypography.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: KuralviSpacing.s8),
                KProgressBar(value: frac, isBehind: isBehind),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: KuralviSpacing.s8),
            trailing!,
          ],
        ],
      ),
    );

    if (onTap == null) return row;

    return Semantics(
      button: true,
      label: '$name $done of $assigned',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusInput),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: KuralviSpacing.minTouchTarget,
          ),
          child: row,
        ),
      ),
    );
  }
}
