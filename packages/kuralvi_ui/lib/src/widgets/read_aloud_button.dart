import 'package:flutter/material.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_ui/src/theme/kuralvi_theme.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';

/// App-bar read-aloud trigger (`docs/15` §5).
class ReadAloudButton extends StatelessWidget {
  const ReadAloudButton({
    required this.onPressed,
    this.semanticLabel,
    this.color = KuralviColors.primary700,
    super.key,
  });

  final VoidCallback? onPressed;
  final String? semanticLabel;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final ext = Theme.of(context).extension<KuralviThemeExtension>();
    final minTouch = ext?.minTouchTarget ?? KuralviSpacing.minTouchMember;
    final label = semanticLabel ?? l10n.readAloud;

    return Semantics(
      button: true,
      label: label,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: minTouch, minHeight: minTouch),
        child: IconButton(
          onPressed: onPressed,
          tooltip: label,
          icon: Icon(Icons.volume_up_rounded, color: color),
        ),
      ),
    );
  }
}
