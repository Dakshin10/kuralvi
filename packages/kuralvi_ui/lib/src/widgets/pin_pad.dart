import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

/// 4-digit PIN keypad with 64 dp keys, haptics, no digit echo, and spoken count (`docs/15` §5).
class PinPad extends StatefulWidget {
  const PinPad({
    required this.onCompleted,
    this.pinLength = 4,
    this.onSpokenCount,
    this.errorText,
    super.key,
  });

  final ValueChanged<String> onCompleted;
  final int pinLength;
  final ValueChanged<String>? onSpokenCount;
  final String? errorText;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';

  void _pressDigit(String digit) {
    if (_pin.length >= widget.pinLength) return;
    HapticFeedback.lightImpact();
    setState(() {
      _pin = '$_pin$digit';
    });
    final l10n = KuralviLocalizations.of(context);
    widget.onSpokenCount?.call(
      l10n.pinCountProgress(_pin.length, widget.pinLength),
    );
    if (_pin.length == widget.pinLength) {
      final completed = _pin;
      widget.onCompleted(completed);
    }
  }

  void _pressBackspace() {
    if (_pin.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
    });
    final l10n = KuralviLocalizations.of(context);
    widget.onSpokenCount?.call(
      l10n.pinCountProgress(_pin.length, widget.pinLength),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final spokenStatus = l10n.pinCountProgress(_pin.length, widget.pinLength);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: spokenStatus,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < widget.pinLength; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KuralviSpacing.s8,
                  ),
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < _pin.length
                          ? KuralviColors.primary500
                          : KuralviColors.transparent,
                      border: Border.all(
                        color: KuralviColors.primary500,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: KuralviSpacing.s8),
        Text(spokenStatus, style: KuralviTypography.caption),
        if (widget.errorText != null && widget.errorText!.isNotEmpty) ...[
          const SizedBox(height: KuralviSpacing.s8),
          Text(
            widget.errorText!,
            style: KuralviTypography.caption.copyWith(
              color: KuralviColors.danger500,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: KuralviSpacing.s16),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ]) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final d in row)
                Padding(
                  padding: const EdgeInsets.all(KuralviSpacing.s8),
                  child: _PinKey(
                    label: d,
                    onTap: () => _pressDigit(d),
                  ),
                ),
            ],
          ),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Padding(
              padding: EdgeInsets.all(KuralviSpacing.s8),
              child: SizedBox(
                width: KuralviSpacing.pinKeySize,
                height: KuralviSpacing.pinKeySize,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(KuralviSpacing.s8),
              child: _PinKey(
                label: '0',
                onTap: () => _pressDigit('0'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(KuralviSpacing.s8),
              child: SizedBox(
                width: KuralviSpacing.pinKeySize,
                height: KuralviSpacing.pinKeySize,
                child: Semantics(
                  button: true,
                  label: 'Backspace',
                  child: OutlinedButton(
                    onPressed: _pressBackspace,
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      shape: const CircleBorder(),
                    ),
                    child: const Icon(Icons.backspace_outlined),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: KuralviSpacing.pinKeySize,
      height: KuralviSpacing.pinKeySize,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: KuralviColors.surface,
          shape: const CircleBorder(),
          side: const BorderSide(color: KuralviColors.border, width: 1.5),
        ),
        child: Text(
          label,
          style: KuralviTypography.headline,
        ),
      ),
    );
  }
}
