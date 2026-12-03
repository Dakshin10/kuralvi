import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';

/// Typography scale and bundled offline font families (`docs/15` §2).
abstract final class KuralviTypography {
  static const String package = 'kuralvi_ui';
  static const String tamilFontFamily = 'NotoSansTamil';
  static const String latinFontFamily = 'NotoSans';
  static const String displayFontFamily = 'BalooThambi2';

  static const List<String> fallbackFamilies = [latinFontFamily];

  static const TextStyle caption = TextStyle(
    fontFamily: tamilFontFamily,
    package: package,
    fontFamilyFallback: fallbackFamilies,
    fontSize: 13,
    height: 1.5,
    fontWeight: FontWeight.w500,
    color: KuralviColors.textSecondary,
  );

  static const TextStyle body = TextStyle(
    fontFamily: tamilFontFamily,
    package: package,
    fontFamilyFallback: fallbackFamilies,
    fontSize: 16,
    height: 1.55,
    fontWeight: FontWeight.w400,
    color: KuralviColors.textPrimary,
  );

  static const TextStyle bodyLg = TextStyle(
    fontFamily: tamilFontFamily,
    package: package,
    fontFamilyFallback: fallbackFamilies,
    fontSize: 18,
    height: 1.55,
    fontWeight: FontWeight.w500,
    color: KuralviColors.textPrimary,
  );

  static const TextStyle title = TextStyle(
    fontFamily: tamilFontFamily,
    package: package,
    fontFamilyFallback: fallbackFamilies,
    fontSize: 20,
    height: 1.5,
    fontWeight: FontWeight.w600,
    color: KuralviColors.textPrimary,
  );

  static const TextStyle headline = TextStyle(
    fontFamily: displayFontFamily,
    package: package,
    fontFamilyFallback: [tamilFontFamily, latinFontFamily],
    fontSize: 24,
    height: 1.45,
    fontWeight: FontWeight.w700,
    color: KuralviColors.textPrimary,
  );

  static const TextStyle moneyLg = TextStyle(
    fontFamily: displayFontFamily,
    package: package,
    fontFamilyFallback: [tamilFontFamily, latinFontFamily],
    fontSize: 32,
    height: 1.25,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
    color: KuralviColors.textPrimary,
  );

  static const TextStyle moneyXl = TextStyle(
    fontFamily: displayFontFamily,
    package: package,
    fontFamilyFallback: [tamilFontFamily, latinFontFamily],
    fontSize: 40,
    height: 1.2,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
    color: KuralviColors.onPrimary,
  );
}
