import 'package:flutter/material.dart';

/// Lao Pai Design System v3.0 — Vibrant iOS Red + Pure iOS Neutral palette.
///
/// Static constants expose the light palette for backward compatibility with
/// existing widgets. New and theme-aware widgets should prefer
/// `AppColors.of(context)` so they adapt automatically to light and dark mode.
abstract final class AppColors {
  // Pure iOS Neutral surfaces (light)
  static const base = Color(0xFFF2F2F7);
  static const surface = Color(0xFFFFFFFF);
  static const sheet = Color(0xFFFFFFFF);
  static const cardSubtle = Color(0xFFE5E5EA);

  // Text hierarchy (light)
  static const textPrimary = Color(0xFF000000);
  static const textSecondary = Color(0xFF6C6C70);
  static const textMuted = Color(0xFFAEAEB2);

  // Brand Red accent (light)
  static const brand = Color(0xFFFF3B30);
  static const accent = Color(0xFFFF3B30);
  static const accentSoft = Color(0xFFFF5247);
  static const accentTint = Color(0xFFFFF1F0);

  // Semantic status (light) — danger is darker to distinguish from brand red
  static const success = Color(0xFF34C759);
  static const successTint = Color(0xFFECFDF5);
  static const warning = Color(0xFFFF9500);
  static const danger = Color(0xFFC81E1E);
  static const dangerTint = Color(0xFFFEF2F2);

  // Overlays & hairlines (light)
  static const tint = Color(0x1AFF3B30); // brand red @ 10%
  static const line = Color(0x14000000); // black @ 8%
  static const lineStrong = Color(0x26000000); // black @ 15%

  /// Resolves the active [AppColorPalette] from [context]'s [Theme].
  static AppColorPalette of(BuildContext context) {
    return Theme.of(context).extension<AppColorPalette>() ??
        (Theme.of(context).brightness == Brightness.dark
            ? AppColorPalette.dark
            : AppColorPalette.light);
  }
}

/// Theme-aware color tokens supporting both light and dark modes.
@immutable
class AppColorPalette extends ThemeExtension<AppColorPalette> {
  const AppColorPalette({
    required this.base,
    required this.surface,
    required this.sheet,
    required this.cardSubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.brand,
    required this.accent,
    required this.accentSoft,
    required this.accentTint,
    required this.success,
    required this.successTint,
    required this.warning,
    required this.danger,
    required this.dangerTint,
    required this.tint,
    required this.line,
    required this.lineStrong,
  });

  final Color base;
  final Color surface;
  final Color sheet;
  final Color cardSubtle;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color brand;
  final Color accent;
  final Color accentSoft;
  final Color accentTint;
  final Color success;
  final Color successTint;
  final Color warning;
  final Color danger;
  final Color dangerTint;
  final Color tint;
  final Color line;
  final Color lineStrong;

  static const light = AppColorPalette(
    base: AppColors.base,
    surface: AppColors.surface,
    sheet: AppColors.sheet,
    cardSubtle: AppColors.cardSubtle,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textMuted: AppColors.textMuted,
    brand: AppColors.brand,
    accent: AppColors.accent,
    accentSoft: AppColors.accentSoft,
    accentTint: AppColors.accentTint,
    success: AppColors.success,
    successTint: AppColors.successTint,
    warning: AppColors.warning,
    danger: AppColors.danger,
    dangerTint: AppColors.dangerTint,
    tint: AppColors.tint,
    line: AppColors.line,
    lineStrong: AppColors.lineStrong,
  );

  static const dark = AppColorPalette(
    base: Color(0xFF000000),
    surface: Color(0xFF1C1C1E),
    sheet: Color(0xFF1C1C1E),
    cardSubtle: Color(0xFF2C2C2E),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFAEAEB2),
    textMuted: Color(0xFF636366),
    brand: Color(0xFFFF453A),
    accent: Color(0xFFFF453A),
    accentSoft: Color(0xFFFF6961),
    accentTint: Color(0x29FF453A), // #FF453A @ 16%
    success: Color(0xFF30D158),
    successTint: Color(0x2930D158),
    warning: Color(0xFFFF9F0A),
    danger: Color(0xFFFF6961),
    dangerTint: Color(0x29FF6961),
    tint: Color(0x29FF453A), // #FF453A @ 16%
    line: Color(0x1FFFFFFF), // white @ 12%
    lineStrong: Color(0x38FFFFFF), // white @ 22%
  );

  @override
  AppColorPalette copyWith({
    Color? base,
    Color? surface,
    Color? sheet,
    Color? cardSubtle,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? brand,
    Color? accent,
    Color? accentSoft,
    Color? accentTint,
    Color? success,
    Color? successTint,
    Color? warning,
    Color? danger,
    Color? dangerTint,
    Color? tint,
    Color? line,
    Color? lineStrong,
  }) {
    return AppColorPalette(
      base: base ?? this.base,
      surface: surface ?? this.surface,
      sheet: sheet ?? this.sheet,
      cardSubtle: cardSubtle ?? this.cardSubtle,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      brand: brand ?? this.brand,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      accentTint: accentTint ?? this.accentTint,
      success: success ?? this.success,
      successTint: successTint ?? this.successTint,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      dangerTint: dangerTint ?? this.dangerTint,
      tint: tint ?? this.tint,
      line: line ?? this.line,
      lineStrong: lineStrong ?? this.lineStrong,
    );
  }

  @override
  AppColorPalette lerp(ThemeExtension<AppColorPalette>? other, double t) {
    if (other is! AppColorPalette) return this;
    return AppColorPalette(
      base: Color.lerp(base, other.base, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      sheet: Color.lerp(sheet, other.sheet, t)!,
      cardSubtle: Color.lerp(cardSubtle, other.cardSubtle, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      accentTint: Color.lerp(accentTint, other.accentTint, t)!,
      success: Color.lerp(success, other.success, t)!,
      successTint: Color.lerp(successTint, other.successTint, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerTint: Color.lerp(dangerTint, other.dangerTint, t)!,
      tint: Color.lerp(tint, other.tint, t)!,
      line: Color.lerp(line, other.line, t)!,
      lineStrong: Color.lerp(lineStrong, other.lineStrong, t)!,
    );
  }
}
