import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_glass.dart';
import '../../../account/data/repositories/in_memory_account_repository.dart';
import '../../../account/presentation/bloc/account_bloc.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../driver/domain/entities/driver_job.dart';
import '../../../driver/presentation/bloc/driver_bloc.dart';
import '../../../history/domain/entities/trip_history_entry.dart';
import '../../../history/presentation/bloc/history_bloc.dart';
import '../../../ride/domain/entities/ride.dart';
import '../../../ride/domain/entities/ride_category.dart';
import '../../../ride/presentation/bloc/ride_bloc.dart';
import '../../../ride/presentation/bloc/ride_event.dart';
import '../../../ride/presentation/bloc/ride_state.dart';
import '../../../ride/presentation/pages/destination_search_page.dart';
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

  /// Optional custom pickup point & label chosen from Search / Map Pin Picker.
  LatLng? _customPickupPoint;
  String? _customPickupLabel;

  static String _nowDateLabel() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return 'Today · $hh:$mm';
  }

  static String _vehicleNameFor(RideCategory category) => switch (category) {
        RideCategory.car => 'GoGo Car',
        RideCategory.motorbike => 'GoGo Motorbike',
      };

  void _recordFinishedRideToHistory(BuildContext context, Ride ride) {
    final historyBloc = HistoryBloc.maybeOf(context);
    if (historyBloc == null) return;
    final completed = ride.status == RideStatus.completed;
    final tripId = ride.id.isNotEmpty
        ? ride.id
        : 'trip-${DateTime.now().microsecondsSinceEpoch}';

    historyBloc.add(
      HistoryTripRecorded(
        TripHistoryEntry(
          id: tripId,
          dateLabel: _nowDateLabel(),
          pickup: ride.pickup,
          destination: ride.destination,
          vehicle: _vehicleNameFor(ride.category),
          driverName: ride.driver?.name ?? 'Unassigned',
          plate: ride.driver?.plate ?? '',
          paymentMethod: 'Cash / QR (Direct to driver)',
          fareKip: completed ? ride.fareKip : 0,
          completed: completed,
        ),
      ),
    );
  }

  Future<void> _openDestinationSearch(
    BuildContext context, {
    String? initialDestination,
    RideCategory? initialCategory,
  }) async {
    final bloc = context.read<RideBloc>();
    final gpsPoint = _currentGpsPosition ?? LocationService.defaultFallback;
    final currentPickupLabel =
        _customPickupLabel ?? _pickupAddress ?? 'Patuxai Blvd';
    final currentPickupPoint = _customPickupPoint ?? gpsPoint;

    final result = await Navigator.of(context).push<RouteSelectionResult>(
      CupertinoPageRoute<RouteSelectionResult>(
        builder: (_) => DestinationSearchPage(
          initialPickup: currentPickupLabel,
          initialPickupPoint: currentPickupPoint,
          initialDestination: initialDestination,
          initialDestinationPoint: _destinationPoint,
          currentGpsAddress: _pickupAddress,
          currentGpsPoint: gpsPoint,
        ),
      ),
    );
    if (result == null || !mounted) return;

    setState(() {
      _customPickupLabel = result.pickup;
      _customPickupPoint = result.pickupPoint;
      _destinationPoint = result.destinationPoint;
    });
    bloc.add(
      RideDestinationSelected(
        pickup: result.pickup,
        destination: result.destination,
        initialCategory: initialCategory,
      ),
    );
  }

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
        if (state is RideMatching) {
          final pickupPt =
              _customPickupPoint ?? _currentGpsPosition ?? LocationService.defaultFallback;
          final destPt = _destinationPoint ??
              LatLng(pickupPt.latitude + 0.008, pickupPt.longitude - 0.008);
          DriverBloc.maybeOf(context)?.add(
            DriverJobInjected(
              DriverJob(
                id: state.ride.id.isNotEmpty
                    ? state.ride.id
                    : 'rider-${DateTime.now().microsecondsSinceEpoch}',
                riderName: rawName,
                pickup: state.ride.pickup,
                destination: state.ride.destination,
                pickupPoint: pickupPt,
                destinationPoint: destPt,
                category: state.ride.category,
                fareKip: state.ride.fareKip,
                distanceKm: 4.5,
                durationMinutes: 12,
              ),
            ),
          );
        } else if (state is RideCompleted) {
          _recordFinishedRideToHistory(context, state.ride);
        } else if (state is RideCancelled) {
          _recordFinishedRideToHistory(context, state.ride);
        } else if (state is RideIdle &&
            (_destinationPoint != null ||
                _customPickupPoint != null ||
                _customPickupLabel != null)) {
          setState(() {
            _destinationPoint = null;
            _customPickupPoint = null;
            _customPickupLabel = null;
          });
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.of(context).base,
        body: Stack(
          children: [
            // 1. Interactive OpenStreetMap background
            Positioned.fill(
              child: OsmMapBackground(
                pickupPoint: _customPickupPoint,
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
                          pickup: _customPickupLabel ??
                              _pickupAddress ??
                              'Current location',
                          destination: picked.address,
                        ),
                      );
                },
                // Real road distance & ETA from OSRM (with haversine fallback)
                onRouteCalculated: (estimate) {
                  context.read<RideBloc>().add(
                        RideRouteUpdated(
                          distanceKm: estimate.distanceKm,
                          durationMinutes: estimate.durationMinutes,
                        ),
                      );
                },
              ),
            ),

            // 2. Top floating bar (Grab / Bolt layout)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: BlocBuilder<RideBloc, RideState>(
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
                                    LucideIcons.chevronLeft,
                                    size: 20,
                                    color: AppColors.of(context).textPrimary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Floating destination pill (tap to edit route)
                            Expanded(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () => _openDestinationSearch(
                                  context,
                                  initialDestination: rideState.destination,
                                ),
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
                                          LucideIcons.mapPin,
                                          color: AppColors.of(context).accent,
                                          size: 17,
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
                                      Icon(LucideIcons.logOut,
                                          size: 17, color: AppColors.danger),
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

                            // Live Pickup Pill (tap to search / edit pickup)
                            Expanded(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(22),
                                onTap: () => _openDestinationSearch(context),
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
                                            color: AppColors.of(context)
                                                .success,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _customPickupLabel ??
                                                _pickupAddress ??
                                                'Patuxai Blvd',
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
              ),
            ),

            // 3. Anchored Liquid Glass bottom sheet above floating pill tab bar
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: BlocBuilder<RideBloc, RideState>(
                builder: (context, state) {
                  final colors = AppColors.of(context);
                  final bottomInset = MediaQuery.paddingOf(context).bottom;
                  final maxSheetHeight =
                      MediaQuery.sizeOf(context).height * 0.85;
                  final bottomPad =
                      (state is RideIdle ? 96.0 : 20.0) + bottomInset;
                  return ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: maxSheetHeight),
                    child: GlassSurface(
                      tier: GlassTier.thick,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                      showShadow: true,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          10,
                          20,
                          bottomPad,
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
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: KeyedSubtree(
                                key: ValueKey(state.runtimeType),
                                child: switch (state) {
                                  RideSelecting() => RideSelectionPanel(
                                      state: state,
                                      onChangeRoute: () =>
                                          _openDestinationSearch(
                                        context,
                                        initialDestination: state.destination,
                                      ),
                                    ),
                                  RideIdle() => _IdleSheetBody(
                                      onOpenSearch: ({
                                        RideCategory? initialCategory,
                                      }) =>
                                          _openDestinationSearch(
                                        context,
                                        initialCategory: initialCategory,
                                      ),
                                      onSelectDestination: (dest) =>
                                          _selectDestination(context, dest),
                                    ),
                                  _ => RideTrackingPanel(state: state),
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hybrid Home idle sheet: prominent "Where to?" pill, 2-card Bento row
/// (`Car` | `Motorbike`) with Brand-Red Soft 3D icons, and 2 saved places.
class _IdleSheetBody extends StatelessWidget {
  const _IdleSheetBody({
    required this.onOpenSearch,
    required this.onSelectDestination,
  });

  final void Function({RideCategory? initialCategory}) onOpenSearch;
  final void Function(String destination) onSelectDestination;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);
    final places = AccountBloc.watchData(context)?.savedPlaces ??
        InMemoryAccountRepository.defaultData.savedPlaces;
    final visiblePlaces = places.take(2).toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Prominent "Where to?" search pill + "Now ▾" chip
        InkWell(
          key: const Key('home_where_to_pill'),
          borderRadius: BorderRadius.circular(18),
          onTap: () => onOpenSearch(),
          child: Container(
            height: 52,
            padding: const EdgeInsets.only(left: 16, right: 8),
            decoration: BoxDecoration(
              color: colors.cardSubtle.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.line, width: 0.5),
            ),
            child: Row(
              children: [
                Icon(
                  LucideIcons.search,
                  color: colors.brand,
                  size: 19,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    strings.whereTo,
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
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.clock,
                        size: 14,
                        color: colors.textPrimary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        strings.now,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Icon(
                        LucideIcons.chevronDown,
                        size: 13,
                        color: colors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 2-card Bento row: Car | Motorbike with Soft 3D Brand-Red icons
        Row(
          children: [
            Expanded(
              child: _VehicleBentoCard(
                key: const Key('home_bento_car'),
                title: strings.vehicleCar,
                subtitle: strings.vehicleCarSubtitle,
                assetPath: RideCategory.car.assetPath,
                onTap: () => onOpenSearch(initialCategory: RideCategory.car),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _VehicleBentoCard(
                key: const Key('home_bento_motorbike'),
                title: strings.vehicleMotorbike,
                subtitle: strings.vehicleMotorbikeSubtitle,
                assetPath: RideCategory.motorbike.assetPath,
                onTap: () =>
                    onOpenSearch(initialCategory: RideCategory.motorbike),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Clean hairline-separated saved places rows (synced with Account)
        for (var i = 0; i < visiblePlaces.length; i++) ...[
          _SavedPlaceRow(
            icon: visiblePlaces[i].id == 'work'
                ? LucideIcons.briefcase
                : visiblePlaces[i].id == 'home'
                    ? LucideIcons.house
                    : LucideIcons.mapPin,
            title: visiblePlaces[i].label,
            subtitle:
                '${visiblePlaces[i].address} · ${visiblePlaces[i].etaMinutes} min',
            onTap: () => onSelectDestination(visiblePlaces[i].address),
          ),
          if (i < visiblePlaces.length - 1)
            Padding(
              padding: const EdgeInsets.only(left: 48),
              child: Container(height: 0.5, color: colors.line),
            ),
        ],
      ],
    );
  }
}

class _VehicleBentoCard extends StatelessWidget {
  const _VehicleBentoCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.assetPath,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String assetPath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        height: 92,
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colors.surface.withValues(alpha: 0.92),
              colors.accentTint.withValues(alpha: 0.65),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.line, width: 0.6),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
            Positioned(
              right: 0,
              bottom: -4,
              child: Image.asset(
                assetPath,
                width: 58,
                height: 58,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Icon(
                  LucideIcons.carFront,
                  size: 32,
                  color: colors.brand,
                ),
              ),
            ),
          ],
        ),
      ),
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
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.cardSubtle.withValues(alpha: 0.72),
                ),
                alignment: Alignment.center,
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
                LucideIcons.chevronRight,
                size: 17,
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
