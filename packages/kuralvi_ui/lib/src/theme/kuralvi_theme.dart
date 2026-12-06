import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

/// Custom ThemeExtension exposing Kuralvi tokens across mobile and web.
@immutable
class KuralviThemeExtension extends ThemeExtension<KuralviThemeExtension> {
  const KuralviThemeExtension({
    required this.bg,
    required this.surface,
    required this.border,
    required this.primary50,
    required this.primary100,
    required this.primary500,
    required this.primary700,
    required this.primary900,
    required this.accent100,
    required this.accent500,
    required this.success100,
    required this.success500,
    required this.warning100,
    required this.warning500,
    required this.danger100,
    required this.danger500,
    required this.info100,
    required this.info500,
    required this.moneyDue,
    required this.moneyPaid,
    required this.earnGradient,
    required this.minTouchTarget,
  });

  factory KuralviThemeExtension.standard({bool isLeaderOrWeb = false}) {
    return KuralviThemeExtension(
      bg: KuralviColors.background,
      surface: KuralviColors.surface,
      border: KuralviColors.border,
      primary50: KuralviColors.primaryLight,
      primary100: KuralviColors.primaryLight,
      primary500: KuralviColors.primary,
      primary700: KuralviColors.primaryDark,
      primary900: KuralviColors.primaryDark,
      accent100: KuralviColors.accentLight,
      accent500: KuralviColors.accent,
      success100: KuralviColors.tintMint,
      success500: KuralviColors.success,
      warning100: KuralviColors.accentLight,
      warning500: KuralviColors.warning500,
      danger100: KuralviColors.tintPeach,
      danger500: KuralviColors.danger,
      info100: KuralviColors.tintSky,
      info500: KuralviColors.primaryDark,
      moneyDue: KuralviColors.danger,
      moneyPaid: KuralviColors.success,
      earnGradient: KuralviColors.headerGradient,
      minTouchTarget: isLeaderOrWeb
          ? KuralviSpacing.minTouchLeaderWeb
          : KuralviSpacing.minTouchMember,
    );
  }

  final Color bg;
  final Color surface;
  final Color border;
  final Color primary50;
  final Color primary100;
  final Color primary500;
  final Color primary700;
  final Color primary900;
  final Color accent100;
  final Color accent500;
  final Color success100;
  final Color success500;
  final Color warning100;
  final Color warning500;
  final Color danger100;
  final Color danger500;
  final Color info100;
  final Color info500;
  final Color moneyDue;
  final Color moneyPaid;
  final LinearGradient earnGradient;
  final double minTouchTarget;

  @override
  KuralviThemeExtension copyWith({
    Color? bg,
    Color? surface,
    Color? border,
    Color? primary50,
    Color? primary100,
    Color? primary500,
    Color? primary700,
    Color? primary900,
    Color? accent100,
    Color? accent500,
    Color? success100,
    Color? success500,
    Color? warning100,
    Color? warning500,
    Color? danger100,
    Color? danger500,
    Color? info100,
    Color? info500,
    Color? moneyDue,
    Color? moneyPaid,
    LinearGradient? earnGradient,
    double? minTouchTarget,
  }) {
    return KuralviThemeExtension(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      primary50: primary50 ?? this.primary50,
      primary100: primary100 ?? this.primary100,
      primary500: primary500 ?? this.primary500,
      primary700: primary700 ?? this.primary700,
      primary900: primary900 ?? this.primary900,
      accent100: accent100 ?? this.accent100,
      accent500: accent500 ?? this.accent500,
      success100: success100 ?? this.success100,
      success500: success500 ?? this.success500,
      warning100: warning100 ?? this.warning100,
      warning500: warning500 ?? this.warning500,
      danger100: danger100 ?? this.danger100,
      danger500: danger500 ?? this.danger500,
      info100: info100 ?? this.info100,
      info500: info500 ?? this.info500,
      moneyDue: moneyDue ?? this.moneyDue,
      moneyPaid: moneyPaid ?? this.moneyPaid,
      earnGradient: earnGradient ?? this.earnGradient,
      minTouchTarget: minTouchTarget ?? this.minTouchTarget,
    );
  }

  @override
  KuralviThemeExtension lerp(
    covariant ThemeExtension<KuralviThemeExtension>? other,
    double t,
  ) {
    if (other is! KuralviThemeExtension) return this;
    return KuralviThemeExtension(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      border: Color.lerp(border, other.border, t)!,
      primary50: Color.lerp(primary50, other.primary50, t)!,
      primary100: Color.lerp(primary100, other.primary100, t)!,
      primary500: Color.lerp(primary500, other.primary500, t)!,
      primary700: Color.lerp(primary700, other.primary700, t)!,
      primary900: Color.lerp(primary900, other.primary900, t)!,
      accent100: Color.lerp(accent100, other.accent100, t)!,
      accent500: Color.lerp(accent500, other.accent500, t)!,
      success100: Color.lerp(success100, other.success100, t)!,
      success500: Color.lerp(success500, other.success500, t)!,
      warning100: Color.lerp(warning100, other.warning100, t)!,
      warning500: Color.lerp(warning500, other.warning500, t)!,
      danger100: Color.lerp(danger100, other.danger100, t)!,
      danger500: Color.lerp(danger500, other.danger500, t)!,
      info100: Color.lerp(info100, other.info100, t)!,
      info500: Color.lerp(info500, other.info500, t)!,
      moneyDue: Color.lerp(moneyDue, other.moneyDue, t)!,
      moneyPaid: Color.lerp(moneyPaid, other.moneyPaid, t)!,
      earnGradient: LinearGradient.lerp(earnGradient, other.earnGradient, t)!,
      minTouchTarget: t < 0.5 ? minTouchTarget : other.minTouchTarget,
    );
  }
}

/// Shared light ThemeData for Kuralvi.
abstract final class KuralviTheme {
  static ThemeData light({bool isLeaderOrWeb = false}) {
    final minTouch = isLeaderOrWeb
        ? KuralviSpacing.minTouchLeaderWeb
        : KuralviSpacing.minTouchMember;
    final ext = KuralviThemeExtension.standard(isLeaderOrWeb: isLeaderOrWeb);
    final textTheme = KuralviTypography.buildTextTheme();

    const colorScheme = ColorScheme.light(
      primary: KuralviColors.primary,
      primaryContainer: KuralviColors.primaryLight,
      onPrimaryContainer: KuralviColors.primaryDark,
      secondary: KuralviColors.accent,
      onSecondary: KuralviColors.textPrimary,
      secondaryContainer: KuralviColors.accentLight,
      onSecondaryContainer: KuralviColors.textPrimary,
      error: KuralviColors.danger,
      errorContainer: KuralviColors.tintPeach,
      onErrorContainer: KuralviColors.danger,
      onSurface: KuralviColors.textPrimary,
      onSurfaceVariant: KuralviColors.textSecondary,
      outline: KuralviColors.border,
      outlineVariant: KuralviColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: KuralviColors.background,
      fontFamily: KuralviTypography.latinFontFamily,
      fontFamilyFallback: KuralviTypography.fallbackFamilies,
      extensions: [ext],
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: KuralviColors.primary,
        foregroundColor: KuralviColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: KuralviTypography.latinFontFamily,
          package: KuralviTypography.package,
          fontFamilyFallback: KuralviTypography.fallbackFamilies,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: KuralviColors.surface,
        ),
      ),
      cardTheme: CardThemeData(
        color: KuralviColors.surface,
        elevation: 0,
        shadowColor: KuralviColors.cardShadowColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
          side: const BorderSide(color: KuralviColors.border),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(
            KuralviSpacing.minTouchTarget,
            KuralviSpacing.primaryButtonHeight,
          ),
          backgroundColor: KuralviColors.primary,
          foregroundColor: KuralviColors.surface,
          disabledBackgroundColor: KuralviColors.border,
          disabledForegroundColor: KuralviColors.textSecondary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KuralviSpacing.radiusButton),
          ),
          textStyle: KuralviTypography.subtitle.copyWith(
            color: KuralviColors.surface,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(
            KuralviSpacing.minTouchTarget,
            KuralviSpacing.primaryButtonHeight,
          ),
          foregroundColor: KuralviColors.primary,
          backgroundColor: KuralviColors.surface,
          side: const BorderSide(color: KuralviColors.primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KuralviSpacing.radiusButton),
          ),
          textStyle: KuralviTypography.subtitle.copyWith(
            color: KuralviColors.primary,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(
            KuralviSpacing.minTouchTarget,
            KuralviSpacing.minTouchTarget,
          ),
          foregroundColor: KuralviColors.primary,
          textStyle: KuralviTypography.subtitle.copyWith(
            color: KuralviColors.primary,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: Size(minTouch, minTouch),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: KuralviColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: KuralviSpacing.s16,
          vertical: KuralviSpacing.s12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusInput),
          borderSide: const BorderSide(color: KuralviColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusInput),
          borderSide: const BorderSide(color: KuralviColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusInput),
          borderSide: const BorderSide(
            color: KuralviColors.primary,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusInput),
          borderSide: const BorderSide(
            color: KuralviColors.danger,
            width: 1.5,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusInput),
          borderSide: const BorderSide(
            color: KuralviColors.danger,
            width: 1.5,
          ),
        ),
        labelStyle: KuralviTypography.label,
        hintStyle: KuralviTypography.body.copyWith(
          color: KuralviColors.textSecondary,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: KuralviColors.surface,
        selectedColor: KuralviColors.primaryLight,
        secondarySelectedColor: KuralviColors.primaryLight,
        disabledColor: KuralviColors.background,
        elevation: 0,
        pressElevation: 0,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(
          horizontal: KuralviSpacing.s12,
          vertical: KuralviSpacing.s8,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
        ),
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const BorderSide(color: KuralviColors.primary);
          }
          return const BorderSide(color: KuralviColors.border);
        }),
        labelStyle: KuralviTypography.label.copyWith(
          color: KuralviColors.textPrimary,
        ),
        secondaryLabelStyle: KuralviTypography.label.copyWith(
          color: KuralviColors.primary,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: const IconThemeData(
          color: KuralviColors.primary,
          size: 18,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(KuralviSpacing.minTouchTarget, KuralviSpacing.minTouchTarget),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
            ),
          ),
          side: const WidgetStatePropertyAll(
            BorderSide(color: KuralviColors.border),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return KuralviColors.primaryLight;
            }
            return KuralviColors.surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return KuralviColors.primary;
            }
            return KuralviColors.textSecondary;
          }),
          textStyle: WidgetStatePropertyAll(
            KuralviTypography.label.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: KuralviColors.primary,
        linearTrackColor: KuralviColors.border,
        linearMinHeight: KuralviSpacing.s8,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
      ),
      dividerTheme: const DividerThemeData(
        color: KuralviColors.border,
        thickness: 1,
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: KuralviColors.surface,
        elevation: 4,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: KuralviColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(KuralviSpacing.radiusSheet),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: KuralviColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return KuralviColors.surface;
          }
          return KuralviColors.textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return KuralviColors.primary;
          }
          return KuralviColors.border;
        }),
        trackOutlineColor: const WidgetStatePropertyAll(KuralviColors.border),
      ),
    );
  }
}
