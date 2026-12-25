import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_glass.dart';
import '../../../../core/theme/app_tokens.dart';

class _TripRecord {
  const _TripRecord({
    required this.dateLabel,
    required this.route,
    required this.vehicle,
    required this.fare,
    required this.status,
  });

  final String dateLabel;
  final String route;
  final String vehicle;
  final String fare;
  final String status;
}

const _sampleTrips = <_TripRecord>[
  _TripRecord(
    dateLabel: 'Yesterday · 18:42',
    route: 'Patuxai → Wattay Airport',
    vehicle: 'GoGo Car',
    fare: '₭ 95,000',
    status: 'Completed',
  ),
  _TripRecord(
    dateLabel: 'Mon, 23 Dec · 09:15',
    route: 'Morning Market → That Luang',
    vehicle: 'GoGo Eco',
    fare: '₭ 45,000',
    status: 'Completed',
  ),
  _TripRecord(
    dateLabel: 'Sat, 21 Dec · 20:05',
    route: 'Riverside Park → Setthathirath Rd',
    vehicle: 'GoGo Eco',
    fare: '₭ 45,000',
    status: 'Completed',
  ),
];

/// Full-page History view (no map, no bottom sheet) following GoGoDriving
/// Design System v4.0 (iOS Liquid Glass + Red Theme).
class HistoryPage extends StatelessWidget {
  const HistoryPage({
    super.key,
    required this.onStartRide,
  });

  final VoidCallback onStartRide;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return CupertinoPageScaffold(
      backgroundColor: colors.base,
      child: GlassAmbientBackdrop(
        glowAlignment: const Alignment(0.75, -0.85),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            CupertinoSliverNavigationBar(
              largeTitle: Text(
                'History',
                style: TextStyle(color: colors.textPrimary),
              ),
              backgroundColor: colors.surface.withValues(alpha: 0.78),
              border: Border(
                bottom: BorderSide(color: colors.line, width: 0.5),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                110,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Summary capsule
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GlassSurface(
                      tier: GlassTier.thin,
                      borderRadius: BorderRadius.circular(24),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm + 2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            CupertinoIcons.calendar,
                            size: 16,
                            color: colors.brand,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'This month · 3 rides · ₭ 185,000',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Grouped trips glass card
                  GlassSurface(
                    tier: GlassTier.regular,
                    borderRadius: BorderRadius.circular(16),
                    showShadow: true,
                    child: Column(
                      children: [
                        for (var i = 0; i < _sampleTrips.length; i++) ...[
                          _TripRow(trip: _sampleTrips[i]),
                          if (i < _sampleTrips.length - 1)
                            Padding(
                              padding: const EdgeInsets.only(
                                left: AppSpacing.md,
                              ),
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
                      'Sample trips shown while ride history sync is mocked.',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Primary action back to Home
                  Container(
                    height: AppTouchTarget.primaryCta,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.button),
                      boxShadow: [
                        BoxShadow(
                          color: colors.brand.withValues(alpha: 0.28),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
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
  const _TripRow({required this.trip});

  final _TripRecord trip;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 68),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 6,
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: colors.accentTint,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                CupertinoIcons.car_detailed,
                size: 18,
                color: colors.brand,
              ),
            ),
            const SizedBox(width: AppSpacing.sm + 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trip.dateLabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    trip.route,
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
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.textMuted,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        CupertinoIcons.checkmark_circle_fill,
                        size: 13,
                        color: colors.success,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        trip.status,
                        style: TextStyle(
                          fontSize: 13,
                          color: colors.success,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              trip.fare,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(
              CupertinoIcons.chevron_forward,
              size: 16,
              color: colors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
