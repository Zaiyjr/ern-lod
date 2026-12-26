import 'package:flutter/cupertino.dart'
    show
        CupertinoActionSheet,
        CupertinoActionSheetAction,
        CupertinoPageRoute,
        showCupertinoModalPopup;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_glass.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../history/domain/entities/trip_history_entry.dart';
import '../../../ride/domain/entities/driver.dart';
import '../../../ride/presentation/pages/driver_chat_page.dart';
import '../../../ride/presentation/widgets/osm_map_background.dart';
import '../../domain/entities/driver_job.dart';
import '../bloc/driver_bloc.dart';

/// Map-first Driver Mode primary screen (`Drive` tab): Online/Offline toggle,
/// incoming request countdown, en-route pickup controls, and trip completion.
class DriverDrivePage extends StatelessWidget {
  const DriverDrivePage({
    super.key,
    this.driverBloc,
    this.onNavigate,
  });

  final DriverBloc? driverBloc;

  /// Optional external turn-by-turn navigation callback for tests; defaults to
  /// launching Google Maps / Apple Maps via `url_launcher`.
  final Future<void> Function(LatLng target, String label)? onNavigate;

  @override
  Widget build(BuildContext context) {
    final view = _DriverDriveView(onNavigate: onNavigate);
    if (driverBloc != null) {
      return BlocProvider<DriverBloc>.value(
        value: driverBloc!,
        child: view,
      );
    }
    return view;
  }
}

class _DriverDriveView extends StatelessWidget {
  const _DriverDriveView({this.onNavigate});

  final Future<void> Function(LatLng target, String label)? onNavigate;

  Future<void> _launchNavigation(
    BuildContext context,
    LatLng target,
    String label,
  ) async {
    if (onNavigate != null) {
      await onNavigate!(target, label);
      return;
    }
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${target.latitude},${target.longitude}&travelmode=driving',
    );
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text('Could not open maps for $label')),
      );
    }
  }

  DriverJob? _activeJob(DriverState state) => switch (state) {
        DriverIncomingRequest(:final job) ||
        DriverHeadingToPickup(:final job) ||
        DriverTripInProgress(:final job) ||
        DriverTripCompleted(:final job) =>
          job,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.78;

    return BlocBuilder<DriverBloc, DriverState>(
      builder: (context, state) {
        final activeJob = _activeJob(state);
        final isOnline = state is! DriverOffline;

        return Scaffold(
          backgroundColor: colors.base,
          body: Stack(
            children: [
              // 1. Full-screen OSM map with OSRM road route when job is active
              Positioned.fill(
                child: OsmMapBackground(
                  pickupPoint: activeJob?.pickupPoint,
                  destinationPoint: activeJob?.destinationPoint,
                ),
              ),

              // 2. Top floating status pill + today's earnings chip
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        GlassSurface(
                          tier: GlassTier.thin,
                          borderRadius: BorderRadius.circular(22),
                          showShadow: true,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: SizedBox(
                            height: 44,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isOnline
                                        ? colors.success
                                        : colors.textMuted,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isOnline ? 'Online' : 'Offline',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        GlassSurface(
                          tier: GlassTier.thin,
                          borderRadius: BorderRadius.circular(22),
                          showShadow: true,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: SizedBox(
                            height: 44,
                            child: Center(
                              child: Text(
                                '₭ ${TripHistoryEntry.formatKip(state.earnings.todayFareKip)}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: colors.textPrimary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 3. Anchored bottom sheet flush above 2-tab bar
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxSheetHeight),
                  child: Container(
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
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        10,
                        20,
                        64 + bottomInset,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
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
                          switch (state) {
                            DriverOffline() => const _OfflineBody(),
                            DriverOnlineIdle() => const _OnlineIdleBody(),
                            DriverIncomingRequest(
                              :final job,
                              :final secondsRemaining,
                            ) =>
                              _IncomingRequestBody(
                                job: job,
                                secondsRemaining: secondsRemaining,
                              ),
                            DriverHeadingToPickup(
                              :final job,
                              :final arrivedAtPickup,
                            ) =>
                              _PickupBody(
                                job: job,
                                arrivedAtPickup: arrivedAtPickup,
                                onNavigate: () => _launchNavigation(
                                  context,
                                  job.pickupPoint,
                                  job.pickup,
                                ),
                              ),
                            DriverTripInProgress(:final job) =>
                              _InProgressBody(
                                job: job,
                                onNavigate: () => _launchNavigation(
                                  context,
                                  job.destinationPoint,
                                  job.destination,
                                ),
                              ),
                            DriverTripCompleted(:final job) =>
                              _CompletedBody(job: job),
                          },
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OfflineBody extends StatelessWidget {
  const _OfflineBody();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.driverOfflineTitle,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          strings.driverOfflineSubtitle,
          style: TextStyle(fontSize: 13.5, color: colors.textSecondary),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: AppTouchTarget.primaryCta,
          child: ElevatedButton(
            key: const Key('driver_go_online_cta'),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.brand,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
            ),
            onPressed: () =>
                context.read<DriverBloc>().add(const DriverGoOnlineRequested()),
            child: Text(
              strings.goOnline,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

class _OnlineIdleBody extends StatelessWidget {
  const _OnlineIdleBody();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(LucideIcons.radar, size: 22, color: colors.success),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                strings.driverOnlineWaiting,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: AppTouchTarget.min,
          child: OutlinedButton(
            key: const Key('driver_go_offline_cta'),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.textPrimary,
              side: BorderSide(color: colors.lineStrong),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
            ),
            onPressed: () => context
                .read<DriverBloc>()
                .add(const DriverGoOfflineRequested()),
            child: Text(
              strings.goOffline,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}

class _IncomingRequestBody extends StatelessWidget {
  const _IncomingRequestBody({
    required this.job,
    required this.secondsRemaining,
  });

  final DriverJob job;
  final int secondsRemaining;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                strings.incomingRequestTitle,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: colors.textPrimary,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: colors.accentTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${secondsRemaining}s',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: colors.brand,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _JobSummaryCard(job: job),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: AppTouchTarget.primaryCta,
                child: OutlinedButton(
                  key: const Key('driver_decline_cta'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.danger,
                    backgroundColor: colors.dangerTint,
                    side: BorderSide(color: colors.dangerTint),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.button),
                    ),
                  ),
                  onPressed: () => context
                      .read<DriverBloc>()
                      .add(const DriverRequestDeclined()),
                  child: Text(
                    strings.declineRide,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: SizedBox(
                height: AppTouchTarget.primaryCta,
                child: ElevatedButton(
                  key: const Key('driver_accept_cta'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.brand,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.button),
                    ),
                  ),
                  onPressed: () => context
                      .read<DriverBloc>()
                      .add(const DriverRequestAccepted()),
                  child: Text(
                    '${strings.acceptRide} · ₭ ${TripHistoryEntry.formatKip(job.fareKip)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PickupBody extends StatelessWidget {
  const _PickupBody({
    required this.job,
    required this.arrivedAtPickup,
    required this.onNavigate,
  });

  final DriverJob job;
  final bool arrivedAtPickup;
  final VoidCallback onNavigate;

  Future<void> _confirmCancelWithReason(BuildContext context) async {
    final bloc = context.read<DriverBloc>();
    final strings = AppStrings.of(context);
    final reasons = strings.driverCancelReasons;

    final chosen = await showCupertinoModalPopup<String>(
      context: context,
      builder: (sheetContext) => CupertinoActionSheet(
        title: Text(strings.cancelReasonTitle),
        actions: [
          for (final reason in reasons)
            CupertinoActionSheetAction(
              isDestructiveAction: reason == reasons.first,
              onPressed: () => Navigator.of(sheetContext).pop(reason),
              child: Text(reason),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(sheetContext).pop(),
          child: Text(strings.close),
        ),
      ),
    );

    if (chosen == null) return;
    bloc.add(DriverJobCancelledByDriver(reason: chosen));
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                arrivedAtPickup
                    ? strings.arrivedAtPickup
                    : strings.headingToPickup,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: colors.textPrimary,
                ),
              ),
            ),
            TextButton(
              key: const Key('driver_cancel_pickup_cta'),
              onPressed: () => _confirmCancelWithReason(context),
              child: Text(
                strings.cancelTrip,
                style: TextStyle(
                  color: colors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        _JobSummaryCard(job: job),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('driver_navigate_pickup_cta'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.textPrimary,
                  side: BorderSide(color: colors.lineStrong),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: onNavigate,
                icon: const Icon(LucideIcons.navigation, size: 16),
                label: Text(strings.navigate),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.textPrimary,
                  side: BorderSide(color: colors.lineStrong),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Calling ${job.riderName}…')),
                ),
                icon: const Icon(LucideIcons.phone, size: 16),
                label: const Text('Call'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.textPrimary,
                  side: BorderSide(color: colors.lineStrong),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => Navigator.of(context).push(
                  CupertinoPageRoute<void>(
                    builder: (_) => DriverChatPage(
                      driver: Driver(
                        name: job.riderName,
                        vehicle: 'Passenger',
                        plate: job.category.label,
                        rating: 5.0,
                      ),
                      pickup: job.pickup,
                    ),
                  ),
                ),
                icon: const Icon(LucideIcons.messageCircle, size: 16),
                label: const Text('Chat'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: AppTouchTarget.primaryCta,
          child: ElevatedButton(
            key: Key(
              arrivedAtPickup ? 'driver_start_trip_cta' : 'driver_arrived_cta',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.brand,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
            ),
            onPressed: () => context.read<DriverBloc>().add(
                  arrivedAtPickup
                      ? const DriverTripStarted()
                      : const DriverArrivedAtPickup(),
                ),
            child: Text(
              arrivedAtPickup ? strings.startTrip : strings.arrivedAtPickup,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

class _InProgressBody extends StatelessWidget {
  const _InProgressBody({
    required this.job,
    required this.onNavigate,
  });

  final DriverJob job;
  final VoidCallback onNavigate;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'On trip · ${job.destination}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: colors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              key: const Key('driver_navigate_dest_cta'),
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.textPrimary,
                side: BorderSide(color: colors.lineStrong),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: onNavigate,
              icon: const Icon(LucideIcons.navigation, size: 15),
              label: Text(strings.navigate),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _JobSummaryCard(job: job),
        const SizedBox(height: 14),
        SizedBox(
          height: AppTouchTarget.primaryCta,
          child: ElevatedButton(
            key: const Key('driver_complete_trip_cta'),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.brand,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
            ),
            onPressed: () => context
                .read<DriverBloc>()
                .add(const DriverTripCompletedRequested()),
            child: Text(
              strings.completeTrip,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

class _CompletedBody extends StatelessWidget {
  const _CompletedBody({required this.job});

  final DriverJob job;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(LucideIcons.circleCheck, color: colors.success, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Collect ₭ ${TripHistoryEntry.formatKip(job.fareKip)}',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          strings.collectFareNote,
          style: TextStyle(fontSize: 13.5, color: colors.textSecondary),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: AppTouchTarget.primaryCta,
          child: ElevatedButton(
            key: const Key('driver_back_online_cta'),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.brand,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
            ),
            onPressed: () =>
                context.read<DriverBloc>().add(const DriverSummaryDismissed()),
            child: Text(
              strings.backOnline,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

class _JobSummaryCard extends StatelessWidget {
  const _JobSummaryCard({required this.job});

  final DriverJob job;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.base,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.line, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.userRound, size: 15, color: colors.textSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  job.riderName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              Text(
                '${job.distanceKm.toStringAsFixed(1)} km · ${job.durationMinutes} min',
                style: TextStyle(
                  fontSize: 12.5,
                  color: colors.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${strings.fromLabel}: ${job.pickup}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13.5, color: colors.textPrimary),
          ),
          const SizedBox(height: 3),
          Text(
            '${strings.toLabel}: ${job.destination}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
