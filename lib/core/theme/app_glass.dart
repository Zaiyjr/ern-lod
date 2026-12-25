import 'dart:ui';

import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Shared iOS Liquid Glass tiers for **GoGoDriving** (Design System v4.0).
///
/// Use [GlassSurface] everywhere instead of ad-hoc `BackdropFilter` widgets so
/// blur strength, translucency, and specular glass borders stay consistent
/// across light and dark mode.
enum GlassTier {
  /// Floating map pills, status chips, and map icon buttons.
  thin(
    sigma: 14,
    lightAlpha: 0.55,
    darkAlpha: 0.45,
    lightBorderAlpha: 0.45,
    darkBorderAlpha: 0.14,
  ),

  /// Cards, grouped inputs, list sections, and secondary glass buttons.
  regular(
    sigma: 22,
    lightAlpha: 0.72,
    darkAlpha: 0.62,
    lightBorderAlpha: 0.55,
    darkBorderAlpha: 0.16,
  ),

  /// Bottom sheets, frosted tab bar, navigation bar, and modals.
  thick(
    sigma: 28,
    lightAlpha: 0.86,
    darkAlpha: 0.78,
    lightBorderAlpha: 0.60,
    darkBorderAlpha: 0.18,
  );

  const GlassTier({
    required this.sigma,
    required this.lightAlpha,
    required this.darkAlpha,
    required this.lightBorderAlpha,
    required this.darkBorderAlpha,
  });

  final double sigma;
  final double lightAlpha;
  final double darkAlpha;
  final double lightBorderAlpha;
  final double darkBorderAlpha;
}

/// Reusable frosted glass container matching GoGoDriving's iOS Glassmorphism
/// specification in `design.md` (v4.0).
///
/// Avoid nesting one [GlassSurface] directly inside another; use plain tinted
/// fills for inner rows/chips inside an outer glass panel.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.tier = GlassTier.regular,
    this.borderRadius,
    this.padding,
    this.margin,
    this.border,
    this.showShadow = false,
  });

  final Widget child;
  final GlassTier tier;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BoxBorder? border;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = borderRadius ?? BorderRadius.circular(16);

    final surfaceAlpha = isDark ? tier.darkAlpha : tier.lightAlpha;
    final borderAlpha = isDark ? tier.darkBorderAlpha : tier.lightBorderAlpha;

    final isZeroRadius = radius == BorderRadius.zero;
    final effectiveDecorationRadius =
        (isZeroRadius || (border != null && !border!.isUniform))
            ? null
            : radius;

    final inner = BackdropFilter(
      filter: ImageFilter.blur(sigmaX: tier.sigma, sigmaY: tier.sigma),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: colors.surface.withValues(alpha: surfaceAlpha),
          borderRadius: effectiveDecorationRadius,
          border: border ??
              Border.all(
                color: Colors.white.withValues(alpha: borderAlpha),
                width: 0.8,
              ),
        ),
        child: child,
      ),
    );

    final content = isZeroRadius
        ? ClipRect(child: inner)
        : ClipRRect(borderRadius: radius, child: inner);

    if (!showShadow && margin == null) return content;

    return Container(
      margin: margin,
      decoration: showShadow
          ? BoxDecoration(
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            )
          : null,
      child: content,
    );
  }
}

/// Subtle ambient red-glow canvas for non-map screens (Auth, History, Account)
/// so [GlassSurface] panels show soft depth in both light and dark modes.
class GlassAmbientBackdrop extends StatelessWidget {
  const GlassAmbientBackdrop({
    super.key,
    required this.child,
    this.glowAlignment = const Alignment(-0.7, -0.85),
  });

  final Widget child;
  final Alignment glowAlignment;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ColoredBox(
      color: colors.base,
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: glowAlignment,
                  radius: 1.05,
                  colors: [
                    colors.brand.withValues(alpha: isDark ? 0.16 : 0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
