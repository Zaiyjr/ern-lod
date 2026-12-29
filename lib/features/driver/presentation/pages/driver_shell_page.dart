import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/floating_glass_tab_bar.dart';
import '../bloc/driver_bloc.dart';
import 'driver_account_page.dart';
import 'driver_drive_page.dart';

/// Driver Mode 2-tab app shell (`Drive` + `Account`) with an iOS 26 floating
/// Liquid Glass pill tab bar that auto-hides during active driver jobs.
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

  bool _isIdleDriverState(DriverState? state) =>
      state == null || state is DriverOffline || state is DriverOnlineIdle;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final resolvedBloc = widget.driverBloc ?? DriverBloc.maybeOf(context);

    Widget buildTabBar(bool visible) {
      return FloatingGlassTabBar(
        visible: visible,
        selectedIndex: _selectedIndex,
        onSelected: _selectTab,
        items: [
          FloatingTabItem(
            label: strings.navDrive,
            icon: LucideIcons.navigation,
          ),
          FloatingTabItem(
            label: strings.navAccount,
            icon: LucideIcons.userRound,
          ),
        ],
      );
    }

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
          child: resolvedBloc != null
              ? BlocBuilder<DriverBloc, DriverState>(
                  bloc: resolvedBloc,
                  builder: (context, driverState) {
                    final showTabBar =
                        _selectedIndex != 0 || _isIdleDriverState(driverState);
                    return buildTabBar(showTabBar);
                  },
                )
              : buildTabBar(true),
        ),
      ],
    );
  }
}
