import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../history/presentation/bloc/history_bloc.dart';
import '../bloc/ride_bloc.dart';
import '../bloc/ride_event.dart';
import '../bloc/ride_state.dart';
import '../pages/driver_chat_page.dart';
import '../../domain/entities/ride.dart';
import 'safety_shield_sheet.dart';

/// Sheet body for every post-request ride phase: matching, assigned,
/// in progress, plus completed/cancelled summary panels.
class RideTrackingPanel extends StatelessWidget {
  const RideTrackingPanel({super.key, required this.state});

  final RideState state;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      RideMatching() => const _MatchingBody(),
      RideAssigned(:final ride) => _DriverBody(ride: ride, tracking: true),
      RideInProgress(:final ride) => _DriverBody(ride: ride, tracking: false),
      RideCompleted(:final ride) => _SummaryBody(ride: ride),
      RideCancelled(:final ride) => _SummaryBody(ride: ride),
      RideNoDriverFound(:final ride) => _RecoveryBody(
          ride: ride,
          isDriverCancelled: false,
        ),
      RideDriverCancelled(:final ride, :final reason) => _RecoveryBody(
          ride: ride,
          isDriverCancelled: true,
          reason: reason,
        ),
      _ => const SizedBox.shrink(),
    };
  }
}

/// Shared route recap: pickup → destination with a status dot.
class _RouteRow extends StatelessWidget {
  const _RouteRow({required this.pickup, required this.destination});

  final String pickup;
  final String destination;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'From ',
            style: TextStyle(
              fontSize: 13,
              color: colors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          TextSpan(
            text: '$pickup ',
            style: TextStyle(
              fontSize: 13,
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(
            text: 'to ',
            style: TextStyle(
              fontSize: 13,
              color: colors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          TextSpan(
            text: destination,
            style: TextStyle(
              fontSize: 13,
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// Matching: explain the wait, keep a way out.
class _MatchingBody extends StatelessWidget {
  const _MatchingBody();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final ride = rideOf(context.watch<RideBloc>().state);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _PulseHeader(),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              LucideIcons.search,
              size: 17,
              color: colors.textSecondary,
            ),
            const SizedBox(width: 8),
            Text(
              '4 drivers near your pickup',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (ride != null)
          _RouteRow(pickup: ride.pickup, destination: ride.destination),
        const SizedBox(height: 16),
        SizedBox(
          height: 52,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.danger,
              side: BorderSide(color: colors.dangerTint),
              backgroundColor: colors.dangerTint,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () =>
                context.read<RideBloc>().add(const RideCancelRequested()),
            child: const Text(
              'Cancel ride',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

/// Animated pulse header used while matching.
class _PulseHeader extends StatefulWidget {
  const _PulseHeader();

  @override
  State<_PulseHeader> createState() => _PulseHeaderState();
}

class _PulseHeaderState extends State<_PulseHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      lowerBound: 0.6,
      upperBound: 1.0,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return FadeTransition(
      opacity: _controller,
      child: Text(
        'Finding your driver',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
          color: colors.textPrimary,
        ),
      ),
    );
  }
}

/// Assigned & in progress: ETA is the peak moment, driver identity and
/// contact actions stay close underneath (design.md screen hierarchy).
class _DriverBody extends StatelessWidget {
  const _DriverBody({required this.ride, required this.tracking});

  final Ride ride;
  final bool tracking;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final driver = ride.driver!;
    final headline = tracking
        ? 'Pickup in ${ride.etaMinutes ?? 3} min'
        : 'On the way to ${ride.destination}';
    final subline = tracking
        ? '${driver.name} is heading to your pickup point'
        : 'En route to your destination';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                headline,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: colors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              key: const Key('ride_safety_shield_button'),
              borderRadius: BorderRadius.circular(14),
              onTap: () => SafetyShieldSheet.show(context, ride: ride),
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: colors.cardSubtle,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.line, width: 0.5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.shield,
                      size: 15,
                      color: colors.textPrimary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Safety',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          subline,
          style: TextStyle(fontSize: 13, color: colors.textSecondary),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.line),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: colors.accentTint,
                child: Text(
                  driver.name.substring(0, 1),
                  style: TextStyle(
                    color: colors.accent,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${driver.name} · ★ ${driver.rating}',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${driver.vehicle} · ${driver.plate}',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.textPrimary,
                  side: BorderSide(color: colors.lineStrong),
                  backgroundColor: colors.surface.withValues(alpha: 0.65),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Calling ${driver.name}…'),
                    duration: const Duration(seconds: 2),
                  ),
                ),
                icon: const Icon(LucideIcons.phone, size: 18),
                label: const Text('Call'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('ride_message_driver_button'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.textPrimary,
                  side: BorderSide(color: colors.lineStrong),
                  backgroundColor: colors.surface.withValues(alpha: 0.65),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => Navigator.of(context).push(
                  CupertinoPageRoute<void>(
                    builder: (_) => DriverChatPage(
                      driver: driver,
                      pickup: ride.pickup,
                    ),
                  ),
                ),
                icon: const Icon(LucideIcons.messageCircle, size: 18),
                label: const Text('Message'),
              ),
            ),
          ],
        ),
        if (tracking) ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 52,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.danger,
                backgroundColor: colors.dangerTint,
                side: BorderSide(color: colors.dangerTint),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () => _confirmCancel(context),
              child: const Text(
                'Cancel ride',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// Destructive confirmation per design.md: action sheet with a red
  /// destructive option plus a cancel action.
  ///
  /// The Bloc is captured before the modal opens: a modal bottom sheet
  /// builds on the root navigator, outside this BlocProvider.
  Future<void> _confirmCancel(BuildContext context) async {
    final rideBloc = context.read<RideBloc>();
    final colors = AppColors.of(context);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Cancel this ride?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 50,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.danger,
                    backgroundColor: colors.dangerTint,
                    side: BorderSide(color: colors.dangerTint),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    rideBloc.add(const RideCancelRequested());
                  },
                  child: Text(
                    'Cancel ride',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: colors.danger,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 50,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.brand,
                    backgroundColor: colors.surface,
                    side: BorderSide(color: colors.lineStrong),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: const Text(
                    'Keep ride',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Completed & cancelled summary with post-ride driver rating (1–5 stars +
/// compliment tags) and a single primary CTA back to Home.
class _SummaryBody extends StatefulWidget {
  const _SummaryBody({required this.ride});

  final Ride ride;

  @override
  State<_SummaryBody> createState() => _SummaryBodyState();
}

class _SummaryBodyState extends State<_SummaryBody> {
  static const List<String> _complimentTags = [
    'Clean car',
    'Smooth driving',
    'Polite driver',
    'Great route',
  ];

  static const List<String> _improvementTags = [
    'Pickup issue',
    'Route choice',
    'Driving style',
    'Vehicle cleanliness',
  ];

  int _selectedStars = 0;
  final Set<String> _selectedTags = <String>{};

  void _selectStars(int stars) {
    setState(() {
      final wasLow = _selectedStars > 0 && _selectedStars <= 3;
      final isLow = stars <= 3;
      _selectedStars = stars;
      if (wasLow != isLow) {
        _selectedTags.clear();
      }
    });
  }

  void _toggleTag(String tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
    });
  }

  void _finishAndReturnHome() {
    final completed = widget.ride.status == RideStatus.completed;
    final rating = completed && _selectedStars > 0 ? _selectedStars : null;
    final tags = rating != null
        ? List<String>.unmodifiable(_selectedTags)
        : const <String>[];

    if (rating != null && widget.ride.id.isNotEmpty) {
      HistoryBloc.maybeOf(context)?.add(
        HistoryTripRated(
          tripId: widget.ride.id,
          rating: rating,
          feedbackTags: tags,
        ),
      );
    }

    context.read<RideBloc>().add(
          RideCompletionAcknowledged(
            rating: rating,
            feedbackTags: tags,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final ride = widget.ride;
    final completed = ride.status == RideStatus.completed;
    final headline = completed ? 'Ride completed' : 'Ride cancelled';
    final driverName = ride.driver?.name ?? 'your driver';
    final activeTags =
        _selectedStars >= 4 ? _complimentTags : _improvementTags;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              completed ? LucideIcons.circleCheck : LucideIcons.info,
              color: completed ? colors.success : colors.warning,
              size: 22,
            ),
            const SizedBox(width: 10),
            Text(
              headline,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.cardSubtle.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.line, width: 0.5),
          ),
          child: Column(
            children: [
              _SummaryRow(
                label: 'Route',
                value: '${ride.pickup} → ${ride.destination}',
              ),
              _SummaryRow(label: 'Service', value: ride.category.label),
              _SummaryRow(
                label: 'Fare',
                value: '₭ ${ride.fareKip}',
                tabular: true,
              ),
            ],
          ),
        ),
        if (completed) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: colors.base,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.line, width: 0.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'How was your ride with $driverName?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var star = 1; star <= 5; star++)
                      Semantics(
                        button: true,
                        selected: star <= _selectedStars,
                        label: 'Rate $star star${star == 1 ? '' : 's'}',
                        child: InkWell(
                          key: Key('rate_star_$star'),
                          borderRadius: BorderRadius.circular(22),
                          onTap: () => _selectStars(star),
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Center(
                              child: Icon(
                                LucideIcons.star,
                                size: 26,
                                color: star <= _selectedStars
                                    ? colors.warning
                                    : colors.lineStrong,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                if (_selectedStars > 0) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final tag in activeTags)
                        _FeedbackTagChip(
                          label: tag,
                          selected: _selectedTags.contains(tag),
                          onTap: () => _toggleTag(tag),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            key: const Key('finish_ride_summary_cta'),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.brand,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: _finishAndReturnHome,
            child: Text(
              completed && _selectedStars > 0
                  ? 'Submit & start a new ride'
                  : 'Start a new ride',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

class _FeedbackTagChip extends StatelessWidget {
  const _FeedbackTagChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 34),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? colors.accentTint : colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? colors.brand : colors.lineStrong,
            width: selected ? 1.2 : 0.7,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? colors.brand : colors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _RecoveryBody extends StatelessWidget {
  const _RecoveryBody({
    required this.ride,
    required this.isDriverCancelled,
    this.reason,
  });

  final Ride ride;
  final bool isDriverCancelled;
  final String? reason;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);
    final title = isDriverCancelled
        ? strings.driverCancelledTitle
        : strings.noDriverTitle;
    final subtitle = (reason != null && reason!.trim().isNotEmpty)
        ? reason!.trim()
        : isDriverCancelled
            ? strings.driverCancelledSubtitle
            : strings.noDriverSubtitle;
    final icon =
        isDriverCancelled ? LucideIcons.circleAlert : LucideIcons.searchX;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              icon,
              color: isDriverCancelled ? colors.danger : colors.warning,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 13.5,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.cardSubtle.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.line, width: 0.5),
          ),
          child: Column(
            children: [
              _SummaryRow(
                label: strings.fromLabel,
                value: ride.pickup,
              ),
              _SummaryRow(
                label: strings.toLabel,
                value: ride.destination,
              ),
              _SummaryRow(
                label: 'Fare',
                value: '₭ ${ride.fareKip}',
                tabular: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: AppTouchTarget.primaryCta,
          child: ElevatedButton(
            key: const Key('ride_recovery_retry_cta'),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.brand,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
            ),
            onPressed: () =>
                context.read<RideBloc>().add(const RideRetryRequested()),
            child: Text(
              strings.tryAgain,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: AppTouchTarget.min,
          child: OutlinedButton(
            key: const Key('ride_recovery_home_cta'),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.textPrimary,
              side: BorderSide(color: colors.lineStrong),
              backgroundColor: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
            ),
            onPressed: () => context
                .read<RideBloc>()
                .add(const RideCompletionAcknowledged()),
            child: Text(
              strings.backToHome,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.tabular = false,
  });

  final String label;
  final String value;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 13, color: colors.textSecondary),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
              fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
            ),
          ),
        ],
      ),
    );
  }
}
