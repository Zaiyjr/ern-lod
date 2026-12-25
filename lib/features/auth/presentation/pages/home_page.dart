import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_glass.dart';
import '../../../account/data/repositories/in_memory_account_repository.dart';
import '../../../account/presentation/bloc/account_bloc.dart';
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

            // 2. Top floating bar + anchored bottom sheet (Grab / Bolt layout)
            SafeArea(
              bottom: false,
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

                              // Live Pickup Pill (clean single cue)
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
                                            _pickupAddress ?? 'Patuxai Blvd',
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
                              const SizedBox(width: 44),
                            ],
                          ),
                        );
                      }

                      // Tracking/matching/summary states: minimal top spacer
                      return const SizedBox(height: 8);
                    },
                  ),

                  const Spacer(),

                  // 3. Anchored crisp bottom sheet flush above native tab bar
                  Builder(
                    builder: (context) {
                      final colors = AppColors.of(context);
                      final isDark =
                          Theme.of(context).brightness == Brightness.dark;
                      final bottomInset = MediaQuery.paddingOf(context).bottom;
                      return Container(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          10,
                          20,
                          64 + bottomInset,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(24),
                          ),
                          border: Border.all(color: colors.line, width: 0.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isDark ? 0.36 : 0.08,
                              ),
                              blurRadius: 20,
                              offset: const Offset(0, -4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // iOS HIG grabber handle
                            Center(
                              child: Container(
                                width: 36,
                                height: 4,
                                margin: const EdgeInsets.only(bottom: 14),
                                decoration: BoxDecoration(
                                  color: colors.lineStrong,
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
                      );
                    },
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

/// Grab / Bolt idle sheet body: one prominent "Where to?" pill with a "Now"
/// chip and exactly two clean saved-place rows. No redundant CTA on idle.
class _IdleSheetBody extends StatelessWidget {
  const _IdleSheetBody({
    required this.onSelectDestination,
  });

  final void Function(String destination) onSelectDestination;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final places = AccountBloc.watchData(context)?.savedPlaces ??
        InMemoryAccountRepository.defaultData.savedPlaces;
    final visiblePlaces = places.take(2).toList();
    final primaryAddress =
        visiblePlaces.isNotEmpty ? visiblePlaces.first.address : 'Maple St 24';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Prominent "Where to?" search pill + "Now ▾" chip
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => onSelectDestination(primaryAddress),
          child: Container(
            height: 52,
            padding: const EdgeInsets.only(left: 14, right: 8),
            decoration: BoxDecoration(
              color: colors.cardSubtle,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  CupertinoIcons.search,
                  color: colors.brand,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Where to?',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        CupertinoIcons.clock_fill,
                        size: 14,
                        color: colors.textPrimary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Now',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Icon(
                        CupertinoIcons.chevron_down,
                        size: 12,
                        color: colors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Clean hairline-separated saved places rows (synced with Account)
        for (var i = 0; i < visiblePlaces.length; i++) ...[
          _SavedPlaceRow(
            icon: visiblePlaces[i].id == 'work'
                ? CupertinoIcons.briefcase_fill
                : visiblePlaces[i].id == 'home'
                    ? CupertinoIcons.house_fill
                    : CupertinoIcons.placemark_fill,
            title: visiblePlaces[i].label,
            subtitle:
                '${visiblePlaces[i].address} · ${visiblePlaces[i].etaMinutes} min',
            onTap: () => onSelectDestination(visiblePlaces[i].address),
          ),
          if (i < visiblePlaces.length - 1)
            Padding(
              padding: const EdgeInsets.only(left: 52),
              child: Container(height: 0.5, color: colors.line),
            ),
        ],
      ],
    );
  }
}

class _SavedPlaceRow extends StatelessWidget {
  const _SavedPlaceRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.cardSubtle,
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                CupertinoIcons.chevron_forward,
                size: 16,
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
