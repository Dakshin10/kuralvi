import 'package:flutter/widgets.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';

/// Spacing, radii, touch targets, elevations, and motion (`docs/15` §3-4, §7).
abstract final class KuralviSpacing {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;

  static const double radiusChip = 8;
  static const double radiusCard = 16;
  static const double radiusSheet = 24;
  static const double radiusFull = 999;

  // Touch targets
  static const double minTouchMember = 56;
  static const double minTouchLeaderWeb = 48;
  static const double micCaptureSize = 120;
  static const double micFabSize = 64;
  static const double pinKeySize = 64;
  static const double languageCardHeight = 72;

  // Elevations (no backdrop blur)
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: KuralviColors.cardShadowColor,
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> sheetShadow = [
    BoxShadow(
      color: KuralviColors.sheetShadowColor,
      blurRadius: 24,
      offset: Offset(0, -4),
    ),
  ];

  // Motion (150-250 ms ease-out, respects reduce-motion)
  static const Duration motionDuration = Duration(milliseconds: 200);
  static const Duration motionFast = Duration(milliseconds: 150);
  static const Duration motionPulse = Duration(milliseconds: 250);
  static const Curve motionCurve = Curves.easeOut;

  static Duration effectiveDuration(
    BuildContext context, [
    Duration base = motionDuration,
  ]) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return reduceMotion ? Duration.zero : base;
  }
}
