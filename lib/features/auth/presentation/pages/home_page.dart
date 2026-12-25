import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_glass.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../ride/presentation/bloc/ride_bloc.dart';
import '../../../ride/presentation/bloc/ride_event.dart';
import '../../../ride/presentation/bloc/ride_state.dart';
import '../../../ride/presentation/widgets/ride_selection_panel.dart';
import '../../../ride/presentation/widgets/ride_tracking_panel.dart';
import '../../../ride/presentation/widgets/osm_map_background.dart';

/// Screen 01 · Request a ride / Home Page
///
/// Map-first; the bottom sheet is driven by the ride lifecycle Bloc, so
/// the active state—not widget-local booleans—decides which panel and CTA
/// render (ARCHITECTURE.md state model).
///
/// [rideBloc] is injectable for widget tests; production leaves it null
/// and a fresh Bloc is created per Home visit.
class HomePage extends StatelessWidget {
  const HomePage({super.key, this.rideBloc});

  final RideBloc? rideBloc;

  @override
  Widget build(BuildContext context) {
    if (rideBloc != null) {
      return BlocProvider<RideBloc>.value(
        value: rideBloc!,
        child: const _HomePageView(),
      );
    }
    return BlocProvider<RideBloc>(
      create: (_) => RideBloc(),
      child: const _HomePageView(),
    );
  }
}

class _HomePageView extends StatefulWidget {
  const _HomePageView();

  @override
  State<_HomePageView> createState() => _HomePageViewState();
}

class _HomePageViewState extends State<_HomePageView> {
  /// Real-time pickup label resolved from the rider's GPS position via
  /// reverse geocoding; null until the first lookup settles.
  String? _pickupAddress;

  /// Latest user GPS coordinate received from the map widget.
  LatLng? _currentGpsPosition;

  /// Active destination point for route line and camera framing.
  LatLng? _destinationPoint;

  void _selectDestination(
    BuildContext context,
    String destination, {
    LatLng? point,
  }) {
    final center = _currentGpsPosition ?? LocationService.defaultFallback;
    final effectivePoint = point ??
        (destination == 'Maple St 24'
            ? LatLng(center.latitude + 0.0035, center.longitude + 0.0030)
            : destination == '3rd Ave 88'
                ? LatLng(center.latitude - 0.0032, center.longitude - 0.0028)
                : LatLng(center.latitude + 0.0042, center.longitude - 0.0032));
    setState(() => _destinationPoint = effectivePoint);
    context.read<RideBloc>().add(
          RideDestinationSelected(
            pickup: _pickupAddress ?? 'Current location',
            destination: destination,
          ),
        );
  }

  void _showNotificationNotice() {
    // Keep prior behavior: notices are not wired in this slice.
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = switch (authState) {
      AuthAuthenticated(:final user) => user,
      _ => null,
    };

    final rawName = user?.displayName ?? user?.email ?? 'Alex';
    final initial =
        rawName.isNotEmpty ? rawName.substring(0, 1).toUpperCase() : 'A';

    return BlocListener<RideBloc, RideState>(
      listener: (context, state) {
        if (state is RideIdle && _destinationPoint != null) {
          setState(() => _destinationPoint = null);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.of(context).base,
        body: Stack(
          children: [
            // 1. Interactive OpenStreetMap background
            Positioned.fill(
              child: OsmMapBackground(
                destinationPoint: _destinationPoint,
                onLocationChanged: (pos) => _currentGpsPosition = pos,
                // Real-time address: reverse-geocode GPS movement (throttled)
                onPickupAddressResolved: (address) =>
                    setState(() => _pickupAddress = address),
                // Tap-to-pick destination with its resolved address
                onPointSelected: (picked) {
                  setState(() => _destinationPoint = picked.point);
                  context.read<RideBloc>().add(
                        RideDestinationSelected(
                          pickup: _pickupAddress ?? 'Current location',
                          destination: picked.address,
                        ),
                      );
                },
              ),
            ),

            // 2. Safe Area floating UI elements
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top action bar: adapts depending on whether ride selection is active
                  BlocBuilder<RideBloc, RideState>(
                    builder: (context, rideState) {
                      if (rideState is RideSelecting) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          child: Row(
                            children: [
                              // Circular floating back button
                              InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () => context
                                    .read<RideBloc>()
                                    .add(const RideDestinationCleared()),
                                child: GlassSurface(
                                  tier: GlassTier.thin,
                                  borderRadius: BorderRadius.circular(16),
                                  showShadow: true,
                                  child: SizedBox(
                                    width: 44,
                                    height: 44,
                                    child: Icon(
                                      Icons.arrow_back_ios_new_rounded,
                                      size: 18,
                                      color: AppColors.of(context).textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Floating destination pill
                              Expanded(
                                child: GlassSurface(
                                  tier: GlassTier.thin,
                                  borderRadius: BorderRadius.circular(16),
                                  showShadow: true,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  child: SizedBox(
                                    height: 44,
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.place_rounded,
                                          color: AppColors.of(context).accent,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            rideState.destination,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: AppColors.of(context)
                                                  .textPrimary,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      if (rideState is RideIdle) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          child: Row(
                            children: [
                              // Avatar / Profile button with menu for Sign Out
                              PopupMenuButton<String>(
                                tooltip: 'Profile options',
                                offset: const Offset(0, 52),
                                color: AppColors.surface,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: const BorderSide(color: AppColors.line),
                                ),
                                onSelected: (val) {
                                  if (val == 'signout') {
                                    context
                                        .read<AuthBloc>()
                                        .add(const AuthSignOutRequested());
                                  }
                                },
                                itemBuilder: (context) => [
                                  PopupMenuItem(
                                    enabled: false,
                                    child: Text(
                                      user?.email ?? 'Signed in',
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  const PopupMenuDivider(),
                                  const PopupMenuItem(
                                    value: 'signout',
                                    child: Row(
                                      children: [
                                        Icon(Icons.logout,
                                            size: 18, color: AppColors.danger),
                                        SizedBox(width: 10),
                                        Text(
                                          'Sign out',
                                          style: TextStyle(
                                              color: AppColors.danger),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    color: AppColors.brand,
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x1F0F172A),
                                        blurRadius: 10,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    initial,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),

                              // Live Pickup Pill (Apple Maps / iOS 26 style)
                              Expanded(
                                child: GlassSurface(
                                  tier: GlassTier.thin,
                                  borderRadius: BorderRadius.circular(22),
                                  showShadow: true,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14),
                                  child: SizedBox(
                                    height: 44,
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color:
                                                AppColors.of(context).success,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _pickupAddress ??
                                                'Locating your pickup address…',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: AppColors.of(context)
                                                  .textPrimary,
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),

                              // Notification bell with badge dot
                              InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: _showNotificationNotice,
                                child: GlassSurface(
                                  tier: GlassTier.thin,
                                  borderRadius: BorderRadius.circular(16),
                                  showShadow: true,
                                  child: SizedBox(
                                    width: 44,
                                    height: 44,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Icon(
                                          Icons.notifications_none,
                                          color:
                                              AppColors.of(context).textPrimary,
                                          size: 22,
                                        ),
                                        Positioned(
                                          top: 10,
                                          right: 10,
                                          child: CircleAvatar(
                                            radius: 4,
                                            backgroundColor:
                                                AppColors.of(context).warning,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      // Tracking/matching/summary states: minimal top spacer
                      return const SizedBox(height: 8);
                    },
                  ),

                  const Spacer(),

                  // 3. Floating Liquid Glass Sheet Card (10pt above Tab Bar)
                  GlassSurface(
                    tier: GlassTier.thick,
                    borderRadius: BorderRadius.circular(26),
                    showShadow: true,
                    margin: const EdgeInsets.fromLTRB(12, 0, 12, 74),
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // iOS HIG grabber handle pill
                        Center(
                          child: Container(
                            width: 36,
                            height: 4,
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: AppColors.of(context).lineStrong,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        BlocBuilder<RideBloc, RideState>(
                          builder: (context, state) => AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: KeyedSubtree(
                              key: ValueKey(state.runtimeType),
                              child: switch (state) {
                                RideSelecting() =>
                                  RideSelectionPanel(state: state),
                                RideIdle() => _IdleSheetBody(
                                    pickupAddress: _pickupAddress,
                                    onSelectDestination: (dest) =>
                                        _selectDestination(context, dest),
                                  ),
                                _ => RideTrackingPanel(state: state),
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Idle sheet body: greeting, saved places, and the drivers note.
class _IdleSheetBody extends StatelessWidget {
  const _IdleSheetBody({
    this.pickupAddress,
    required this.onSelectDestination,
  });

  /// Reverse-geocoded address of the rider's GPS position, or null while
  /// the lookup has not resolved yet.
  final String? pickupAddress;

  final void Function(String destination) onSelectDestination;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Search pill inside the floating glass sheet
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => onSelectDestination('Maple St 24'),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: colors.cardSubtle.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.line),
            ),
            child: Row(
              children: [
                Icon(
                  CupertinoIcons.search,
                  color: colors.brand,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  'Where to?',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Horizontal quick-destination chips (Home · Work · Airport)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _QuickPlaceChip(
                icon: CupertinoIcons.house_fill,
                title: 'Home',
                eta: '12 min',
                onTap: () => onSelectDestination('Maple St 24'),
              ),
              const SizedBox(width: 8),
              _QuickPlaceChip(
                icon: CupertinoIcons.briefcase_fill,
                title: 'Work',
                eta: '24 min',
                onTap: () => onSelectDestination('3rd Ave 88'),
              ),
              const SizedBox(width: 8),
              _QuickPlaceChip(
                icon: CupertinoIcons.airplane,
                title: 'Airport',
                eta: '18 min',
                onTap: () => onSelectDestination('Wattay Airport'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Primary CTA button (50pt, Solid Brand Red)
        SizedBox(
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.brand,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => onSelectDestination('Riverside Park'),
            child: const Text(
              'Set pickup location',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Compact drivers status note
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                CupertinoIcons.checkmark_circle_fill,
                color: colors.success,
                size: 14,
              ),
              const SizedBox(width: 6),
              Text(
                '4 drivers near Riverside Park',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickPlaceChip extends StatelessWidget {
  const _QuickPlaceChip({
    required this.icon,
    required this.title,
    required this.eta,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String eta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: colors.surface.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: colors.brand,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              '· $eta',
              style: TextStyle(
                fontSize: 12.5,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
