import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

enum VoiceOrbState { idle, listening, processing }

/// Circular mic orb with two soft concentric rings; supports idle, listening
/// (pulsing), and processing (spinner) states in capture (120px) & FAB (64px).
class VoiceOrb extends StatefulWidget {
  const VoiceOrb({
    required this.onPressed,
    this.state = VoiceOrbState.idle,
    this.size = KuralviSpacing.micCaptureSize,
    this.audioLevel = 0.0,
    this.semanticLabel,
    this.showLabel = true,
    this.useAccentColor = false,
    this.onDarkSurface = false,
    super.key,
  });

  final VoidCallback? onPressed;
  final VoiceOrbState state;
  final double size;
  final double audioLevel;
  final String? semanticLabel;
  final bool showLabel;
  final bool useAccentColor;
  final bool onDarkSurface;

  @override
  State<VoiceOrb> createState() => _VoiceOrbState();
}

class _VoiceOrbState extends State<VoiceOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant VoiceOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.state == VoiceOrbState.listening) {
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
    unawaited(HapticFeedback.mediumImpact());
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final isLarge = widget.size >= 96;

    final label = switch (widget.state) {
      VoiceOrbState.idle => widget.semanticLabel ?? l10n.micTapToSpeak,
      VoiceOrbState.listening => l10n.micListening,
      VoiceOrbState.processing => l10n.micProcessing,
    };

    final outerPad = widget.size >= 140
        ? 16.0
        : (isLarge ? 12.0 : 5.0);
    final innerPad = widget.size >= 140
        ? 14.0
        : (isLarge ? 10.0 : 4.0);
    final iconSize = widget.size >= 140
        ? 52.0
        : (isLarge ? 40.0 : 26.0);
    final iconColor = widget.onDarkSurface
        ? KuralviColors.primary
        : KuralviColors.onPrimary;

    return Semantics(
      button: true,
      label: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final pulse = reduceMotion ||
                      widget.state != VoiceOrbState.listening
                  ? 1.0
                  : 1.0 +
                        (0.08 * _controller.value) +
                        (0.05 * widget.audioLevel.clamp(0.0, 1.0));
              return Transform.scale(scale: pulse, child: child);
            },
            child: Container(
              width: widget.size,
              height: widget.size,
              padding: EdgeInsets.all(outerPad),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.onDarkSurface
                    ? KuralviColors.onPrimary.withValues(alpha: 0.14)
                    : (widget.useAccentColor
                          ? KuralviColors.accent.withValues(alpha: 0.18)
                          : KuralviColors.primary.withValues(alpha: 0.12)),
              ),
              child: Container(
                padding: EdgeInsets.all(innerPad),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.onDarkSurface
                      ? KuralviColors.onPrimary.withValues(alpha: 0.24)
                      : (widget.useAccentColor
                            ? KuralviColors.accent.withValues(alpha: 0.30)
                            : KuralviColors.primary.withValues(alpha: 0.22)),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.onDarkSurface ? KuralviColors.surface : null,
                    gradient: widget.onDarkSurface
                        ? null
                        : (widget.useAccentColor
                              ? const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    KuralviColors.accent,
                                    KuralviColors.danger,
                                  ],
                                )
                              : KuralviColors.headerGradient),
                    boxShadow: KuralviSpacing.cardShadow,
                  ),
                  child: Material(
                    color: KuralviColors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: widget.onPressed == null ? null : _handleTap,
                      child: Center(
                        child: widget.state == VoiceOrbState.processing
                            ? SizedBox(
                                width: iconSize * 0.72,
                                height: iconSize * 0.72,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  color: iconColor,
                                ),
                              )
                            : Icon(
                                widget.state == VoiceOrbState.listening
                                    ? Icons.graphic_eq_rounded
                                    : Icons.mic_rounded,
                                size: iconSize,
                                color: iconColor,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (isLarge && widget.showLabel) ...[
            const SizedBox(height: KuralviSpacing.s8),
            Text(
              label,
              style: KuralviTypography.label,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
