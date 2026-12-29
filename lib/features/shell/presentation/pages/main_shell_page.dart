import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/floating_glass_tab_bar.dart';
import '../../../account/presentation/pages/account_page.dart';
import '../../../auth/presentation/pages/home_page.dart';
import '../../../history/presentation/pages/history_page.dart';
import '../../../ride/presentation/bloc/ride_bloc.dart';
import '../../../ride/presentation/bloc/ride_event.dart';
import '../../../ride/presentation/bloc/ride_state.dart';

/// Authenticated 3-tab app shell (Home, History, Account) with an iOS 26
/// floating Liquid Glass pill tab bar that auto-hides during ride selection
/// and active trips so the primary CTA owns the thumb zone.
class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key, this.rideBloc});

  final RideBloc? rideBloc;

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _selectedIndex = 0;
  RideBloc? _ownedRideBloc;

  RideBloc get _resolvedRideBloc =>
      widget.rideBloc ?? (_ownedRideBloc ??= RideBloc());

  @override
  void dispose() {
    _ownedRideBloc?.close();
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
    _resolvedRideBloc.add(
      RideDestinationSelected(
        pickup: 'Patuxai Blvd',
        destination: destination,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final rideBloc = _resolvedRideBloc;

    return Stack(
      children: [
        IndexedStack(
          index: _selectedIndex,
          children: [
            HomePage(rideBloc: rideBloc),
            HistoryPage(
              onStartRide: () => _selectTab(0),
              onRepeatTrip: _repeatTripFromHistory,
            ),
            const AccountPage(),
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: BlocBuilder<RideBloc, RideState>(
            bloc: rideBloc,
            builder: (context, rideState) {
              final showTabBar =
                  _selectedIndex != 0 || rideState is RideIdle;
              return FloatingGlassTabBar(
                visible: showTabBar,
                selectedIndex: _selectedIndex,
                onSelected: _selectTab,
                items: [
                  FloatingTabItem(
                    label: strings.navHome,
                    icon: LucideIcons.map,
                  ),
                  FloatingTabItem(
                    label: strings.navHistory,
                    icon: LucideIcons.clock,
                  ),
                  FloatingTabItem(
                    label: strings.navAccount,
                    icon: LucideIcons.userRound,
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
