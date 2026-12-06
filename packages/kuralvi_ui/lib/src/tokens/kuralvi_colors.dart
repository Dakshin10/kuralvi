import 'package:flutter/material.dart';

/// All Kuralvi colour tokens.
/// This is the ONLY file permitted to contain raw colour literals.
abstract final class KuralviColors {
  // Core brand palette
  static const Color primary = Color(0xFF0F5E4B);
  static const Color primaryDark = Color(0xFF0A4537);
  static const Color primaryLight = Color(0xFFE3F2EC);
  static const Color accent = Color(0xFFF5A524);
  static const Color accentLight = Color(0xFFFFF4E2);
  static const Color danger = Color(0xFFD64545);
  static const Color success = Color(0xFF2E9E5B);
  static const Color background = Color(0xFFF4F7F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF14231D);
  static const Color textSecondary = Color(0xFF5B6B64);
  static const Color border = Color(0xFFE2E8E4);

  // Tile tints
  static const Color tintMint = Color(0xFFE6F4EE);
  static const Color tintSky = Color(0xFFE4F0F7);
  static const Color tintPeach = Color(0xFFFDEDE3);
  static const Color tintSand = Color(0xFFF7F2E8);
  static const Color tintLilac = Color(0xFFEFEBF8);

  // Avatar palette (8 colors, picked by hash of member name)
  static const List<Color> avatarPalette = [
    Color(0xFFE57373),
    Color(0xFFFFB74D),
    Color(0xFF81C784),
    Color(0xFF4FC3F7),
    Color(0xFFBA68C8),
    Color(0xFFF06292),
    Color(0xFF4DB6AC),
    Color(0xFF9575CD),
  ];

  /// Deterministically picks an avatar color from [avatarPalette] by [name].
  static Color avatarColorFor(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return avatarPalette.first;
    var hash = 0;
    for (final unit in trimmed.codeUnits) {
      hash = ((hash << 5) - hash + unit) & 0x7FFFFFFF;
    }
    return avatarPalette[hash % avatarPalette.length];
  }

  // Derived semantic & compatibility aliases
  // (re-themed automatically from core tokens)
  static const Color bg = background;
  static const Color surfaceRaised = surface;
  static const Color onPrimary = surface;
  static const Color transparent = Color(0x00000000);
  static const Color overlay = Color.fromRGBO(20, 35, 29, 0.55);
  static const Color onPrimaryMuted = Color.fromRGBO(255, 255, 255, 0.22);

  static const Color primary50 = primaryLight;
  static const Color primary100 = primaryLight;
  static const Color primary200 = primaryLight;
  static const Color primary300 = primary;
  static const Color primary400 = primary;
  static const Color primary500 = primary;
  static const Color primary600 = primaryDark;
  static const Color primary700 = primaryDark;
  static const Color primary800 = primaryDark;
  static const Color primary900 = primaryDark;
  static const Color primaryGradientEnd = primaryDark;
  static const Color focus = primary;

  static const Color accent500 = accent;
  static const Color accent100 = accentLight;

  static const Color textDisabled = textSecondary;

  // Status
  static const Color success500 = primary;
  static const Color success100 = tintMint;
  static const Color warning500 = Color(0xFF8A5200);
  static const Color warning100 = accentLight;
  static const Color danger500 = danger;
  static const Color danger100 = tintPeach;
  static const Color info500 = primaryDark;
  static const Color info100 = tintSky;

  // Money emphasis
  static const Color moneyDue = danger;
  static const Color moneyPaid = success;

  // Shadows
  static const Color cardShadowColor = Color.fromRGBO(0, 0, 0, 0.06);
  static const Color sheetShadowColor = Color.fromRGBO(0, 0, 0, 0.12);

  // Gradients
  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );

  static const LinearGradient gradientEarn = headerGradient;
}
