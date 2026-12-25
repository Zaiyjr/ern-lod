import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_tokens.dart';

/// Builds the app's light and dark [ThemeData] for Lao Pai v3.0 (Red Theme).
///
/// Uses native system typography (SF Pro on iOS / Roboto on Android) and
/// enforces 44pt minimum touch targets with a 50pt primary CTA height.
abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light, AppColorPalette.light);

  static ThemeData get dark => _build(Brightness.dark, AppColorPalette.dark);

  static ThemeData _build(Brightness brightness, AppColorPalette palette) {
    final colorScheme = brightness == Brightness.dark
        ? ColorScheme.dark(
            primary: palette.brand,
            onPrimary: Colors.white,
            secondary: palette.accent,
            onSecondary: Colors.white,
            surface: palette.surface,
            onSurface: palette.textPrimary,
            error: palette.danger,
            onError: Colors.white,
          )
        : ColorScheme.light(
            primary: palette.brand,
            onPrimary: Colors.white,
            secondary: palette.accent,
            onSecondary: Colors.white,
            surface: palette.surface,
            onSurface: palette.textPrimary,
            error: palette.danger,
            onError: Colors.white,
          );

    final base = ThemeData(
      brightness: brightness,
      useMaterial3: true,
      scaffoldBackgroundColor: palette.base,
      colorScheme: colorScheme,
      extensions: <ThemeExtension<dynamic>>[palette],
    );

    const touchTarget = Size(AppTouchTarget.min, AppTouchTarget.min);

    return base.copyWith(
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: palette.brand,
        scaffoldBackgroundColor: palette.base,
        barBackgroundColor: palette.surface.withAlpha(230),
        textTheme: CupertinoTextThemeData(
          primaryColor: palette.brand,
          textStyle: TextStyle(
            color: palette.textPrimary,
            fontSize: 17,
            decoration: TextDecoration.none,
          ),
        ),
      ),
      textTheme: base.textTheme.apply(
        bodyColor: palette.textPrimary,
        displayColor: palette.textPrimary,
      ),
      dividerTheme: DividerThemeData(
        color: palette.line,
        thickness: 0.5,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.surface,
        foregroundColor: palette.textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.cardSubtle,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide(color: palette.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide(color: palette.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide(color: palette.accent, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.brand,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(AppTouchTarget.primaryCta),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.textPrimary,
          minimumSize: touchTarget,
          backgroundColor: palette.surface,
          side: BorderSide(color: palette.line),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.accent,
          minimumSize: touchTarget,
        ),
      ),
    );
  }
}
