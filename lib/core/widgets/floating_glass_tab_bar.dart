import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;

import '../theme/app_colors.dart';
import '../theme/app_glass.dart';
import '../theme/app_tokens.dart';

/// Descriptor for one destination inside [FloatingGlassTabBar].
class FloatingTabItem {
  const FloatingTabItem({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;
}

/// iOS 26 Liquid Glass floating pill tab bar with a Brand-Red tinted active
/// capsule indicator and smooth slide/fade visibility transitions.
class FloatingGlassTabBar extends StatelessWidget {
  const FloatingGlassTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.visible = true,
  });

  final List<FloatingTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        offset: visible ? Offset.zero : const Offset(0, 1.35),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: visible ? 1.0 : 0.0,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: GlassSurface(
                tier: GlassTier.thick,
                borderRadius: BorderRadius.circular(32),
                showShadow: true,
                padding: const EdgeInsets.all(5),
                child: SizedBox(
                  height: 54,
                  child: Row(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Expanded(
                          child: _FloatingPillItem(
                            item: items[i],
                            selected: i == selectedIndex,
                            isDark: isDark,
                            colors: colors,
                            onTap: () => onSelected(i),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingPillItem extends StatelessWidget {
  const _FloatingPillItem({
    required this.item,
    required this.selected,
    required this.isDark,
    required this.colors,
    required this.onTap,
  });

  final FloatingTabItem item;
  final bool selected;
  final bool isDark;
  final AppColorPalette colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? colors.brand : colors.textSecondary;

    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: const Size(AppTouchTarget.min, 54),
      onPressed: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        height: 54,
        decoration: BoxDecoration(
          color: selected ? colors.accentTint : null,
          borderRadius: BorderRadius.circular(27),
          border: selected
              ? Border.all(
                  color: colors.brand.withValues(alpha: isDark ? 0.28 : 0.16),
                  width: 0.8,
                )
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              item.icon,
              size: 20,
              color: fg,
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
