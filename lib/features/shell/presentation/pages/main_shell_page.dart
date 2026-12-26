import 'package:flutter/cupertino.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_glass.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../account/presentation/pages/account_page.dart';
import '../../../auth/presentation/pages/home_page.dart';
import '../../../history/presentation/pages/history_page.dart';
import '../../../ride/presentation/bloc/ride_bloc.dart';
import '../../../ride/presentation/bloc/ride_event.dart';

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
  late final RideBloc _shellRideBloc;
  late final bool _ownsRideBloc;

  @override
  void initState() {
    super.initState();
    _ownsRideBloc = widget.rideBloc == null;
    _shellRideBloc = widget.rideBloc ?? RideBloc();
  }

  @override
  void dispose() {
    if (_ownsRideBloc) {
      _shellRideBloc.close();
    }
    super.dispose();
  }

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  void _repeatTripFromHistory(String destination) {
    setState(() => _selectedIndex = 0);
    _shellRideBloc.add(
      RideDestinationSelected(
        pickup: 'Patuxai Blvd',
        destination: destination,
      ),
    );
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
            HomePage(rideBloc: _shellRideBloc),
            HistoryPage(
              onStartRide: () => _selectTab(0),
              onRepeatTrip: _repeatTripFromHistory,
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
                      label: strings.navHome,
                      icon: LucideIcons.map,
                      selected: _selectedIndex == 0,
                      onTap: () => _selectTab(0),
                    ),
                    _TabBarItem(
                      label: strings.navHistory,
                      icon: LucideIcons.clock,
                      selected: _selectedIndex == 1,
                      onTap: () => _selectTab(1),
                    ),
                    _TabBarItem(
                      label: strings.navAccount,
                      icon: LucideIcons.userRound,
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
            Icon(
              icon,
              size: 21,
              color: fg,
            ),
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
