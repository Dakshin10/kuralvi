import 'package:flutter/material.dart';

/// All Kuralvi colour tokens (`docs/15-design-system.md` §1).
/// This is the ONLY package permitted to contain raw colour literals.
abstract final class KuralviColors {
  // Primary — Kuralvi violet
  static const Color primary50 = Color(0xFFF5F2FF);
  static const Color primary100 = Color(0xFFEBE5FF);
  static const Color primary200 = Color(0xFFD6CCFE);
  static const Color primary300 = Color(0xFFB8A6FB);
  static const Color primary400 = Color(0xFF9479F5);
  static const Color primary500 = Color(0xFF6D4AE6);
  static const Color primary600 = Color(0xFF5A37D1);
  static const Color primary700 = Color(0xFF4A2BAE);
  static const Color primary800 = Color(0xFF3B2389);
  static const Color primary900 = Color(0xFF2A1A60);
  static const Color primaryGradientEnd = Color(0xFF8E6BF2);

  // Accent — marigold
  static const Color accent500 = Color(0xFFE9A23B);
  static const Color accent100 = Color(0xFFFDF1DC);

  // Surfaces
  static const Color bg = Color(0xFFFAF8FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceRaised = Color(0xFFFFFFFF);
  static const Color overlay = Color.fromRGBO(28, 20, 56, 0.55);
  static const Color transparent = Color(0x00000000);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryMuted = Color.fromRGBO(255, 255, 255, 0.22);

  // Text
  static const Color textPrimary = Color(0xFF1C1638);
  static const Color textSecondary = Color(0xFF5B5675);
  static const Color textDisabled = Color(0xFFA6A2B8);

  // Borders & focus
  static const Color border = Color(0xFFE6E1F5);
  static const Color focus = Color(0xFF6D4AE6);

  // Status (WCAG AA >= 4.5:1 verified; see docs/DEVIATIONS.md)
  static const Color success500 = Color(0xFF156E44);
  static const Color success100 = Color(0xFFE3F5EC);
  static const Color warning500 = Color(0xFF945700);
  static const Color warning100 = Color(0xFFFFF3DC);
  static const Color danger500 = Color(0xFFC62E4A);
  static const Color danger100 = Color(0xFFFDE7EC);
  static const Color info500 = Color(0xFF2458B8);
  static const Color info100 = Color(0xFFE5EEFD);

  // Money emphasis
  static const Color moneyDue = Color(0xFFC62E4A);
  static const Color moneyPaid = Color(0xFF156E44);

  // Shadows
  static const Color cardShadowColor = Color.fromRGBO(42, 26, 96, 0.08);
  static const Color sheetShadowColor = Color.fromRGBO(42, 26, 96, 0.16);

  // Gradients
  static const LinearGradient gradientEarn = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary500, primaryGradientEnd],
  );
}
