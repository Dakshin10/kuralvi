import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

enum VoiceOrbState { idle, listening, processing }

/// The ONE bold element of the app: a flat forest mic.
///
/// idle        -> static
/// listening   -> two soft forest rings pulse outward (1200 ms loop), the
///                mic morphs to a stop square, medium haptic on start and a
///                light haptic on stop
/// processing  -> rings stop, a progress ring traces the button
/// reduce-motion -> no rings; the "Listening" label stays visible instead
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
    this.hapticsOnStop = true,
    super.key,
  });

  final VoidCallback? onPressed;
  final VoiceOrbState state;
  final double size;
  final double audioLevel;
  final String? semanticLabel;
  final bool showLabel;

  /// Ignored since design v2 (one mic colour). Kept so call sites compile.
  final bool useAccentColor;
  final bool onDarkSurface;
  final bool hapticsOnStop;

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
      duration: KuralviSpacing.micRingLoop,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant VoiceOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _syncAnimation();
      if (widget.state == VoiceOrbState.listening) {
        unawaited(HapticFeedback.mediumImpact());
      } else if (oldWidget.state == VoiceOrbState.listening &&
          widget.hapticsOnStop) {
        unawaited(HapticFeedback.lightImpact());
      }
    }
  }

  void _syncAnimation() {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.state == VoiceOrbState.listening && !reduce) {
      if (!_controller.isAnimating) _controller.repeat();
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
    final isLarge = widget.size >= 96;
    final listening = widget.state == VoiceOrbState.listening;

    final label = switch (widget.state) {
      VoiceOrbState.idle => widget.semanticLabel ?? l10n.micTapToSpeak,
      VoiceOrbState.listening => l10n.micListening,
      VoiceOrbState.processing => l10n.micProcessing,
    };

    final iconSize = widget.size >= 140 ? 52.0 : (isLarge ? 40.0 : 28.0);
    final fill = widget.onDarkSurface
        ? KuralviColors.surface
        : KuralviColors.primary;
    final iconColor = widget.onDarkSurface
        ? KuralviColors.primary
        : KuralviColors.onPrimary;
    final ringColor = widget.onDarkSurface
        ? KuralviColors.onPrimary
        : KuralviColors.primary;

    final core = SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (listening && !reduceMotion)
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    for (final phase in const [0.0, 0.5])
                      _Ring(
                        t: (_controller.value + phase) % 1.0,
                        size: widget.size,
                        color: ringColor,
                      ),
                  ],
                );
              },
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fill,
              boxShadow: listening
                  ? const [
                      BoxShadow(
                        color: KuralviColors.micGlow,
                        blurRadius: 24,
                        spreadRadius: 4,
                      ),
                    ]
                  : const [
                      BoxShadow(
                        color: KuralviColors.sheetShadowColor,
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
            ),
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: Material(
                color: KuralviColors.transparent,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: widget.onPressed == null ? null : _handleTap,
                  child: Center(
                    child: widget.state == VoiceOrbState.processing
                        ? SizedBox(
                            width: iconSize * 0.9,
                            height: iconSize * 0.9,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: iconColor,
                            ),
                          )
                        : Icon(
                            listening ? Icons.stop_rounded : Icons.mic_rounded,
                            size: iconSize,
                            color: iconColor,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    final showStateLabel =
        (isLarge && widget.showLabel) || (listening && reduceMotion);

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          core,
          if (showStateLabel) ...[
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

class _Ring extends StatelessWidget {
  const _Ring({required this.t, required this.size, required this.color});

  final double t;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final curved = Curves.easeOutCubic.transform(t);
    final scale = 1.0 + 0.7 * curved;
    return IgnorePointer(
      child: Opacity(
        opacity: (1 - curved) * 0.35,
        child: Container(
          width: size * scale,
          height: size * scale,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
        ),
      ),
    );
  }
}
