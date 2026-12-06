import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';

/// Typography scale using NotoSans (Latin) with NotoSansTamil fallback.
abstract final class KuralviTypography {
  static const String package = 'kuralvi_ui';
  static const String latinFontFamily = 'NotoSans';
  static const String tamilFontFamily = 'NotoSansTamil';
  static const String displayFontFamily = latinFontFamily;

  static const List<String> fallbackFamilies = [tamilFontFamily];

  // Scale:
  // display 28/700, title 20/700, subtitle 16/600,
  // body 15/400, label 13/500, caption 12/400.
  static const TextStyle display = TextStyle(
    fontFamily: latinFontFamily,
    package: package,
    fontFamilyFallback: fallbackFamilies,
    fontSize: 28,
    height: 1.25,
    fontWeight: FontWeight.w700,
    color: KuralviColors.textPrimary,
  );

  static const TextStyle title = TextStyle(
    fontFamily: latinFontFamily,
    package: package,
    fontFamilyFallback: fallbackFamilies,
    fontSize: 20,
    height: 1.35,
    fontWeight: FontWeight.w700,
    color: KuralviColors.textPrimary,
  );

  static const TextStyle subtitle = TextStyle(
    fontFamily: latinFontFamily,
    package: package,
    fontFamilyFallback: fallbackFamilies,
    fontSize: 16,
    height: 1.4,
    fontWeight: FontWeight.w600,
    color: KuralviColors.textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontFamily: latinFontFamily,
    package: package,
    fontFamilyFallback: fallbackFamilies,
    fontSize: 15,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: KuralviColors.textPrimary,
  );

  static const TextStyle label = TextStyle(
    fontFamily: latinFontFamily,
    package: package,
    fontFamilyFallback: fallbackFamilies,
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: KuralviColors.textSecondary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: latinFontFamily,
    package: package,
    fontFamilyFallback: fallbackFamilies,
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: KuralviColors.textSecondary,
  );

  // Money and big counts: display/title weight 700 with tabular figures
  static const TextStyle moneyDisplay = TextStyle(
    fontFamily: latinFontFamily,
    package: package,
    fontFamilyFallback: fallbackFamilies,
    fontSize: 28,
    height: 1.2,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
    color: KuralviColors.textPrimary,
  );

  static const TextStyle moneyTitle = TextStyle(
    fontFamily: latinFontFamily,
    package: package,
    fontFamilyFallback: fallbackFamilies,
    fontSize: 20,
    height: 1.3,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
    color: KuralviColors.textPrimary,
  );

  // Compatibility aliases
  static const TextStyle headline = title;
  static const TextStyle bodyLg = subtitle;
  static const TextStyle moneyLg = moneyDisplay;
  static const TextStyle moneyXl = TextStyle(
    fontFamily: latinFontFamily,
    package: package,
    fontFamilyFallback: fallbackFamilies,
    fontSize: 28,
    height: 1.2,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
    color: KuralviColors.onPrimary,
  );

  /// Disables Google Fonts network fetching (for offline tests).
  static void disableRuntimeFetching() {
    GoogleFonts.config.allowRuntimeFetching = false;
  }

  /// Resolves a [TextStyle] with `google_fonts` NotoSans + NotoSansTamil
  /// fallback when runtime fetching is enabled, falling back safely to the
  /// bundled offline NotoSans / NotoSansTamil font assets when offline/in tests.
  static TextStyle _withGoogleFont(TextStyle base) {
    if (!GoogleFonts.config.allowRuntimeFetching) {
      return base;
    }
    final tamilFallback = GoogleFonts.notoSansTamil().fontFamily;
    final fallbacks = <String>[
      if (tamilFallback != null) tamilFallback,
      tamilFontFamily,
      latinFontFamily,
    ];
    return GoogleFonts.notoSans(
      textStyle: base,
    ).copyWith(fontFamilyFallback: fallbacks);
  }

  /// Builds the app [TextTheme] using Google Fonts NotoSans + NotoSansTamil.
  static TextTheme buildTextTheme() {
    return TextTheme(
      displaySmall: _withGoogleFont(display),
      headlineMedium: _withGoogleFont(display),
      titleLarge: _withGoogleFont(title),
      titleMedium: _withGoogleFont(subtitle),
      bodyLarge: _withGoogleFont(subtitle),
      bodyMedium: _withGoogleFont(body),
      labelLarge: _withGoogleFont(label),
      bodySmall: _withGoogleFont(caption),
    );
  }
}
