import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

enum MicButtonState { idle, listening, processing, error }

/// Giant capture mic (120 dp) or FAB mic (64 dp) with haptics & states (`docs/15` §5).
class MicButton extends StatefulWidget {
  const MicButton({
    required this.onPressed,
    this.state = MicButtonState.idle,
    this.size = KuralviSpacing.micCaptureSize,
    this.audioLevel = 0.0,
    this.semanticLabel,
    super.key,
  });

  final VoidCallback? onPressed;
  final MicButtonState state;
  final double size;
  final double audioLevel;
  final String? semanticLabel;

  @override
  State<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<MicButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: KuralviSpacing.micRingLoop,
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant MicButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _syncAnimation();
      // Haptics vocabulary: start = medium, stop = light.
      if (widget.state == MicButtonState.listening) {
        unawaited(HapticFeedback.mediumImpact());
      } else if (oldWidget.state == MicButtonState.listening) {
        unawaited(HapticFeedback.lightImpact());
      } else if (widget.state == MicButtonState.error) {
        unawaited(HapticFeedback.vibrate());
      }
    }
  }

  void _syncAnimation() {
    if (widget.state == MicButtonState.listening) {
      _controller.repeat(reverse: true);
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final duration = KuralviSpacing.effectiveDuration(context);

    final (Color bg, Color ring, String label, IconData icon) =
        switch (widget.state) {
      MicButtonState.idle => (
          KuralviColors.primary,
          KuralviColors.primary.withValues(alpha: 0.16),
          widget.semanticLabel ?? l10n.micTapToSpeak,
          Icons.mic_rounded,
        ),
      MicButtonState.listening => (
          KuralviColors.primary,
          KuralviColors.primary.withValues(alpha: 0.26),
          l10n.micListening,
          Icons.graphic_eq_rounded,
        ),
      MicButtonState.processing => (
          KuralviColors.primaryDark,
          KuralviColors.primary.withValues(alpha: 0.18),
          l10n.micProcessing,
          Icons.hourglass_top_rounded,
        ),
      MicButtonState.error => (
          KuralviColors.danger,
          KuralviColors.tintPeach,
          l10n.micErrorRetry,
          Icons.mic_off_rounded,
        ),
    };

    final iconSize = widget.size >= 100 ? 44.0 : 28.0;

    return Semantics(
      button: true,
      label: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final pulseScale = reduceMotion ||
                      widget.state != MicButtonState.listening
                  ? 1.0
                  : 1.0 +
                      (0.08 * _controller.value) +
                      (0.04 * widget.audioLevel);
              final shakeOffset = reduceMotion ||
                      widget.state != MicButtonState.error
                  ? 0.0
                  : 4.0;
              return Transform.translate(
                offset: Offset(shakeOffset, 0),
                child: Transform.scale(
                  scale: pulseScale,
                  child: child,
                ),
              );
            },
            child: AnimatedContainer(
              duration: duration,
              curve: KuralviSpacing.motionCurve,
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ring,
              ),
              padding: EdgeInsets.all(widget.size >= 100 ? 10 : 6),
              child: Material(
                color: bg,
                shape: const CircleBorder(),
                elevation: 2,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: widget.onPressed == null ? null : _handleTap,
                  child: Center(
                    child: widget.state == MicButtonState.processing
                        ? SizedBox(
                            width: iconSize * 0.75,
                            height: iconSize * 0.75,
                            child: const CircularProgressIndicator(
                              strokeWidth: 3,
                              color: KuralviColors.onPrimary,
                            ),
                          )
                        : Icon(
                            icon,
                            size: iconSize,
                            color: KuralviColors.onPrimary,
                          ),
                  ),
                ),
              ),
            ),
          ),
          if (widget.size >= 100) ...[
            const SizedBox(height: KuralviSpacing.s8),
            Text(
              label,
              style: KuralviTypography.caption.copyWith(
                color: widget.state == MicButtonState.error
                    ? KuralviColors.danger500
                    : KuralviColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
