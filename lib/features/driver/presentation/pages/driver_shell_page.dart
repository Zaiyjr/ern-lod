import 'package:flutter/cupertino.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_glass.dart';
import '../../../../core/theme/app_tokens.dart';
import '../bloc/driver_bloc.dart';
import 'driver_account_page.dart';
import 'driver_drive_page.dart';

/// Driver Mode 2-tab app shell (`Drive` + `Account`) with an anchored native
/// iOS frosted bottom tab bar (`design.md` v4.0).
class DriverShellPage extends StatefulWidget {
  const DriverShellPage({super.key, this.driverBloc});

  final DriverBloc? driverBloc;

  @override
  State<DriverShellPage> createState() => _DriverShellPageState();
}

class _DriverShellPageState extends State<DriverShellPage> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);

    return Stack(
      children: [
        IndexedStack(
          index: _selectedIndex,
          children: [
            DriverDrivePage(driverBloc: widget.driverBloc),
            DriverAccountPage(driverBloc: widget.driverBloc),
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: GlassSurface(
            tier: GlassTier.thick,
            borderRadius: BorderRadius.zero,
            border: Border(
              top: BorderSide(color: colors.line, width: 0.5),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 52,
                child: Row(
                  children: [
                    _DriverTabItem(
                      label: strings.navDrive,
                      icon: LucideIcons.navigation,
                      selected: _selectedIndex == 0,
                      onTap: () => _selectTab(0),
                    ),
                    _DriverTabItem(
                      label: strings.navAccount,
                      icon: LucideIcons.userRound,
                      selected: _selectedIndex == 1,
                      onTap: () => _selectTab(1),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DriverTabItem extends StatelessWidget {
  const _DriverTabItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final fg = selected ? colors.brand : colors.textSecondary;

    return Expanded(
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: const Size(AppTouchTarget.min, 52),
        onPressed: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: selected ? 18 : 0,
              height: 2.5,
              margin: const EdgeInsets.only(bottom: 3),
              decoration: BoxDecoration(
                color: selected ? colors.brand : null,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Icon(icon, size: 21, color: fg),
            const SizedBox(height: 2),
            Text(
              label,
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
