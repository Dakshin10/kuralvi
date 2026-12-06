import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';

/// Animated equalizer bars shown while voice capture is listening.
class WaveformBar extends StatefulWidget {
  const WaveformBar({
    this.isListening = false,
    this.audioLevel = 0.4,
    this.barCount = 9,
    this.height = 36,
    this.activeColor,
    this.inactiveColor,
    super.key,
  });

  final bool isListening;
  final double audioLevel;
  final int barCount;
  final double height;
  final Color? activeColor;
  final Color? inactiveColor;

  @override
  State<WaveformBar> createState() => _WaveformBarState();
}

class _WaveformBarState extends State<WaveformBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _sync();
  }

  @override
  void didUpdateWidget(covariant WaveformBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isListening != widget.isListening) {
      _sync();
    }
  }

  void _sync() {
    if (widget.isListening) {
      _controller.repeat();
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

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final level = widget.audioLevel.clamp(0.15, 1.0);

    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < widget.barCount; i += 1) ...[
                if (i > 0) const SizedBox(width: KuralviSpacing.s4),
                () {
                  final double factor;
                  if (!widget.isListening) {
                    factor = 0.25;
                  } else if (reduceMotion) {
                    factor = 0.35 + 0.45 * ((i % 3) / 2.0) * level;
                  } else {
                    final phase =
                        (_controller.value * 2 * math.pi) + (i * 0.65);
                    factor = (0.28 + 0.72 * ((math.sin(phase) + 1) / 2)) *
                        (0.55 + 0.45 * level);
                  }
                  final barHeight = (widget.height * factor).clamp(
                    6.0,
                    widget.height,
                  );
                  return Container(
                    width: 4,
                    height: barHeight,
                    decoration: BoxDecoration(
                      color: widget.isListening
                          ? (widget.activeColor ?? KuralviColors.primary)
                          : (widget.inactiveColor ?? KuralviColors.border),
                      borderRadius: BorderRadius.circular(
                        KuralviSpacing.radiusPill,
                      ),
                    ),
                  );
                }(),
              ],
            ],
          );
        },
      ),
    );
  }
}
