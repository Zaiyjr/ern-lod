import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_glass.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../ride/domain/entities/ride_category.dart';
import '../../data/repositories/in_memory_history_repository.dart';
import '../../domain/entities/trip_history_entry.dart';
import '../bloc/history_bloc.dart';

enum _HistoryFilter { all, completed, cancelled }

/// Full-page History view (no map, no bottom sheet) using native iOS
/// inset-grouped sections, segmented filter, live `HistoryBloc` sync (with
/// post-ride star ratings & compliment tags), receipt detail sheet, and
/// deliberate empty state (`design.md` v4.0).
class HistoryPage extends StatefulWidget {
  const HistoryPage({
    super.key,
    required this.onStartRide,
    this.onRepeatTrip,
  });

  final VoidCallback onStartRide;
  final void Function(String destination)? onRepeatTrip;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  _HistoryFilter _filter = _HistoryFilter.all;

  List<TripHistoryEntry> _filterTrips(List<TripHistoryEntry> allTrips) =>
      switch (_filter) {
        _HistoryFilter.all => allTrips,
        _HistoryFilter.completed =>
          allTrips.where((t) => t.completed).toList(),
        _HistoryFilter.cancelled =>
          allTrips.where((t) => !t.completed).toList(),
      };

  static String _buildSummaryLabel(List<TripHistoryEntry> allTrips) {
    final completedTrips = allTrips.where((t) => t.completed).toList();
    final count = completedTrips.length;
    final ridesWord = count == 1 ? 'ride' : 'rides';
    final total = completedTrips.fold<int>(0, (sum, item) => sum + item.fareKip);
    return 'This month · $count $ridesWord · ₭ ${TripHistoryEntry.formatKip(total)}';
  }

  void _showTripDetails(BuildContext context, TripHistoryEntry trip) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);
    final driverValue = trip.plate.trim().isNotEmpty
        ? '${trip.driverName} · ${trip.plate}'
        : trip.driverName;

    showCupertinoModalPopup<void>(
      context: context,
      builder: (sheetContext) => Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: colors.line, width: 0.5),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm + 2,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.lineStrong,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        strings.tripReceipt,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    _StatusBadge(completed: trip.completed),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  trip.dateLabel,
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.base,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.line, width: 0.5),
                  ),
                  child: Column(
                    children: [
                      _ReceiptRow(label: 'From', value: trip.pickup),
                      _ReceiptRow(label: 'To', value: trip.destination),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Container(height: 0.5, color: colors.line),
                      ),
                      _ReceiptRow(label: 'Vehicle', value: trip.vehicle),
                      _ReceiptRow(
                        label: 'Driver',
                        value: driverValue,
                      ),
                      _ReceiptRow(
                        label: 'Payment',
                        value: trip.paymentMethod,
                      ),
                      if (trip.driverRating != null)
                        _ReceiptRow(
                          label: 'Your rating',
                          value: '${trip.driverRating} / 5',
                        ),
                      if (trip.feedbackTags.isNotEmpty)
                        _ReceiptRow(
                          label: 'Feedback',
                          value: trip.feedbackTags.join(' · '),
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Container(height: 0.5, color: colors.line),
                      ),
                      _ReceiptRow(
                        label: 'Total fare',
                        value: trip.formattedFare,
                        emphasize: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  height: AppTouchTarget.primaryCta,
                  child: CupertinoButton(
                    padding: EdgeInsets.zero,
                    color: colors.brand,
                    borderRadius: BorderRadius.circular(AppRadius.button),
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      final callback = widget.onRepeatTrip;
                      if (callback != null) {
                        callback(trip.destination);
                      } else {
                        widget.onStartRide();
                      }
                    },
                    child: Text(
                      strings.repeatTrip,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: AppTouchTarget.min,
                  child: CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: Text(
                      strings.close,
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);
    final allTrips = HistoryBloc.watchTrips(context) ??
        InMemoryHistoryRepository.defaultSeedTrips;
    final trips = _filterTrips(allTrips);

    return CupertinoPageScaffold(
      backgroundColor: colors.base,
      child: GlassAmbientBackdrop(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            CupertinoSliverNavigationBar(
              transitionBetweenRoutes: false,
              largeTitle: Text(
                strings.historyTitle,
                style: TextStyle(color: colors.textPrimary),
              ),
              backgroundColor: colors.surface.withValues(alpha: 0.72),
              border: Border(
                bottom: BorderSide(color: colors.line, width: 0.5),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm + 4,
                AppSpacing.md,
                116,
              ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Compact monthly summary
                Text(
                  _buildSummaryLabel(allTrips),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Native iOS segmented filter
                SizedBox(
                  width: double.infinity,
                  child: CupertinoSlidingSegmentedControl<_HistoryFilter>(
                    groupValue: _filter,
                    backgroundColor: colors.cardSubtle,
                    thumbColor: colors.surface,
                    onValueChanged: (value) {
                      if (value == null) return;
                      setState(() => _filter = value);
                    },
                    children: {
                      _HistoryFilter.all: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          strings.filterAll,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      _HistoryFilter.completed: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          strings.filterCompleted,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      _HistoryFilter.cancelled: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          strings.filterCancelled,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                if (trips.isEmpty)
                  _EmptyHistoryState(
                    filter: _filter,
                    onStartRide: widget.onStartRide,
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.only(
                      left: AppSpacing.xs,
                      bottom: AppSpacing.sm,
                    ),
                    child: Text(
                      strings.recentTrips,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  GlassSurface(
                    tier: GlassTier.regular,
                    borderRadius: BorderRadius.circular(22),
                    showShadow: true,
                    child: Column(
                      children: [
                        for (var i = 0; i < trips.length; i++) ...[
                          _TripRow(
                            trip: trips[i],
                            onTap: () => _showTripDetails(context, trips[i]),
                          ),
                          if (i < trips.length - 1)
                            Padding(
                              padding: const EdgeInsets.only(left: 68),
                              child: Container(
                                height: 0.5,
                                color: colors.line,
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm + 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    child: Text(
                      'Tap any trip to view receipt or repeat it.',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textMuted,
                      ),
                    ),
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _TripRow extends StatelessWidget {
  const _TripRow({
    required this.trip,
    required this.onTap,
  });

  final TripHistoryEntry trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final statusColor = trip.completed ? colors.success : colors.danger;

    return CupertinoButton(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 4,
      ),
      minimumSize: const Size(AppTouchTarget.min, 68),
      onPressed: onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.cardSubtle.withValues(alpha: 0.65),
            ),
            alignment: Alignment.center,
            child: Image.asset(
              trip.vehicle.toLowerCase().contains('bike') ||
                      trip.vehicle.toLowerCase().contains('moto')
                  ? RideCategory.motorbike.assetPath
                  : RideCategory.car.assetPath,
              width: 30,
              height: 30,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Icon(
                LucideIcons.carFront,
                size: 20,
                color: colors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trip.dateLabel,
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  trip.route,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(
                      trip.vehicle,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 3.5,
                      height: 3.5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.textMuted,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      trip.completed
                          ? LucideIcons.circleCheck
                          : LucideIcons.circleX,
                      size: 13,
                      color: statusColor,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      trip.statusLabel,
                      style: TextStyle(
                        fontSize: 13,
                        color: statusColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (trip.driverRating != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        width: 3.5,
                        height: 3.5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.textMuted,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Icon(
                        LucideIcons.star,
                        size: 12.5,
                        color: colors.warning,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${trip.driverRating}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: colors.textSecondary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            trip.formattedFare,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Icon(
            LucideIcons.chevronRight,
            size: 16,
            color: colors.textMuted,
          ),
        ],
      ),
    );
  }
}

class _EmptyHistoryState extends StatelessWidget {
  const _EmptyHistoryState({
    required this.filter,
    required this.onStartRide,
  });

  final _HistoryFilter filter;
  final VoidCallback onStartRide;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final title = switch (filter) {
      _HistoryFilter.cancelled => 'No cancelled rides',
      _HistoryFilter.completed => 'No completed rides',
      _HistoryFilter.all => 'No rides yet',
    };
    final subtitle = switch (filter) {
      _HistoryFilter.cancelled => 'Your cancelled trips will appear here.',
      _HistoryFilter.completed => 'Completed trips will show up here.',
      _HistoryFilter.all =>
        'Your ride history will appear once you book a ride.',
    };

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.cardSubtle,
            ),
            child: Icon(
              LucideIcons.clock,
              size: 24,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs + 2),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            height: AppTouchTarget.primaryCta,
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              color: colors.brand,
              borderRadius: BorderRadius.circular(AppRadius.button),
              onPressed: onStartRide,
              child: const Text(
                'Start a ride',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.completed});

  final bool completed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final fg = completed ? colors.success : colors.danger;
    final bg = completed ? colors.successTint : colors.dangerTint;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            completed ? LucideIcons.circleCheck : LucideIcons.circleX,
            size: 13,
            color: fg,
          ),
          const SizedBox(width: 4),
          Text(
            completed ? 'Completed' : 'Cancelled',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: emphasize ? 15 : 14,
              fontWeight: emphasize ? FontWeight.w600 : FontWeight.w400,
              color: emphasize ? colors.textPrimary : colors.textSecondary,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: emphasize ? 17 : 14,
                fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
                color: colors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
