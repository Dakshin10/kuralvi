import 'package:flutter/material.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_ui/src/theme/kuralvi_theme.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';

/// App-bar read-aloud trigger (`docs/15` §5). While speaking the icon swaps
/// to a stop icon and a tap stops speech.
class ReadAloudButton extends StatelessWidget {
  const ReadAloudButton({
    required this.onPressed,
    this.semanticLabel,
    this.color = KuralviColors.primary700,
    this.isSpeaking = false,
    super.key,
  });

  final VoidCallback? onPressed;
  final String? semanticLabel;
  final Color color;
  final bool isSpeaking;

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final ext = Theme.of(context).extension<KuralviThemeExtension>();
    final minTouch = ext?.minTouchTarget ?? KuralviSpacing.minTouchMember;
    final isTa = Localizations.localeOf(context).languageCode == 'ta';
    final label = isSpeaking
        ? (isTa ? 'வாசிப்பை நிறுத்து' : 'Stop reading')
        : (semanticLabel ?? l10n.readAloud);

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: minTouch, minHeight: minTouch),
        child: IconButton(
          onPressed: onPressed,
          tooltip: label,
          icon: Icon(
            isSpeaking ? Icons.stop_circle_outlined : Icons.volume_up_rounded,
            color: color,
          ),
        ),
      ),
    );
  }
}
