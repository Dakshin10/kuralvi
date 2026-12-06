import 'package:flutter/widgets.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';

/// Spacing, radii, touch targets, elevations, and motion.
abstract final class KuralviSpacing {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;

  static const double screenPadding = s16;
  static const double cardGap = s12;

  // Radii
  static const double radiusCard = 16;
  static const double radiusButton = 14;
  static const double radiusPill = 999;
  static const double radiusInput = 12;
  static const double radiusHeaderBottom = 20;
  static const double radiusChip = radiusPill;
  static const double radiusSheet = 24;
  static const double radiusFull = radiusPill;

  // Touch targets & component dimensions
  static const double minTouchTarget = 48;
  static const double minTouchMember = 56;
  static const double minTouchLeaderWeb = 48;
  static const double primaryButtonHeight = 52;
  static const double micCaptureSize = 120;
  static const double micFabSize = 64;
  static const double pinKeySize = 64;
  static const double languageCardHeight = 72;

  // Elevations (1px border + soft shadow, black 6%)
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
