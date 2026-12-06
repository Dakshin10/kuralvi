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
  static const double radiusButton = 12;
  static const double radiusPill = 999;
  static const double radiusInput = 12;
  static const double radiusHeaderBottom = 0; // flat app bar in design v2
  static const double radiusChip = radiusPill;
  static const double radiusSheet = 28;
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

  // Elevation: level0 = hairline border, level1 = the one hero card per
  // screen, level3 = mic + sheets.
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: KuralviColors.cardShadowColor,
      blurRadius: 6,
      offset: Offset(0, 1),
    ),
  ];

  static const List<BoxShadow> sheetShadow = [
    BoxShadow(
      color: KuralviColors.sheetShadowColor,
      blurRadius: 24,
      offset: Offset(0, -4),
    ),
  ];

  // Motion tokens: short 150 / medium 250 / long 400, easeOutCubic.
  // Resolve through [effectiveDuration] so reduce-motion yields zero.
  static const Duration motionShort = Duration(milliseconds: 150);
  static const Duration motionMedium = Duration(milliseconds: 250);
  static const Duration motionLong = Duration(milliseconds: 400);
  static const Duration motionDuration = motionMedium;
  static const Duration motionFast = motionShort;
  static const Duration motionPulse = motionMedium;
  static const Duration micRingLoop = Duration(milliseconds: 1200);
  static const Curve motionCurve = Curves.easeOutCubic;

  static Duration effectiveDuration(
    BuildContext context, [
    Duration base = motionDuration,
  ]) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return reduceMotion ? Duration.zero : base;
  }
}
