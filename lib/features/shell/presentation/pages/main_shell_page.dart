import 'package:flutter/cupertino.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_glass.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../account/presentation/pages/account_page.dart';
import '../../../auth/presentation/pages/home_page.dart';
import '../../../history/presentation/pages/history_page.dart';
import '../../../ride/presentation/bloc/ride_bloc.dart';

/// Authenticated 3-tab app shell (Home, History, Account) with an anchored
/// native iOS frosted bottom tab bar (`design.md` v4.0, Grab/Bolt clarity).
class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key, this.rideBloc});

  final RideBloc? rideBloc;

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Stack(
      children: [
        IndexedStack(
          index: _selectedIndex,
          children: [
            HomePage(rideBloc: widget.rideBloc),
            HistoryPage(
              onStartRide: () => _selectTab(0),
              onRepeatTrip: (_) => _selectTab(0),
            ),
            const AccountPage(),
          ],
        ),
        // Anchored native iOS frosted tab bar flush to bottom edge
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
                    _TabBarItem(
                      label: 'Home',
                      icon: CupertinoIcons.map,
                      activeIcon: CupertinoIcons.map_fill,
                      selected: _selectedIndex == 0,
                      onTap: () => _selectTab(0),
                    ),
                    _TabBarItem(
                      label: 'History',
                      icon: CupertinoIcons.clock,
                      activeIcon: CupertinoIcons.clock_fill,
                      selected: _selectedIndex == 1,
                      onTap: () => _selectTab(1),
                    ),
                    _TabBarItem(
                      label: 'Account',
                      icon: CupertinoIcons.person_crop_circle,
                      activeIcon: CupertinoIcons.person_crop_circle_fill,
                      selected: _selectedIndex == 2,
                      onTap: () => _selectTab(2),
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

class _TabBarItem extends StatelessWidget {
  const _TabBarItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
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
            Icon(
              selected ? activeIcon : icon,
              size: 22,
              color: fg,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
