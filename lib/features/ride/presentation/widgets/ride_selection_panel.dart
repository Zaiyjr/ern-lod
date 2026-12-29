import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/ride_category.dart';
import '../bloc/ride_bloc.dart';
import '../bloc/ride_event.dart';
import '../bloc/ride_state.dart';

/// Ride-selection sheet: pickup/destination recap, category rows with
/// quotes, and the confirm CTA in the thumb zone. Per design.md the
/// category rows are the decision surface; one primary button per state.
class RideSelectionPanel extends StatelessWidget {
  const RideSelectionPanel({
    super.key,
    required this.state,
    this.onChangeRoute,
  });

  final RideSelecting state;
  final VoidCallback? onChangeRoute;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);
    final routeSummary =
        (state.distanceKm != null && state.durationMinutes != null)
            ? '${state.distanceKm!.toStringAsFixed(1)} km · '
                '${state.durationMinutes} min · ${strings.upfrontFareSubtitle}'
            : strings.faresEstimateSubtitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RouteRecapRow(
          pickup: state.pickup,
          destination: state.destination,
          onChange: onChangeRoute ??
              () => context.read<RideBloc>().add(const RideDestinationCleared()),
        ),
        const SizedBox(height: 16),
        Text(
          strings.chooseARide,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          routeSummary,
          style: TextStyle(
            fontSize: 12.5,
            color: colors.textSecondary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: colors.cardSubtle.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.line),
          ),
          child: Column(
            children: [
              for (final category in RideCategory.values)
                _CategoryRow(
                  key: ValueKey(category),
                  category: category,
                  fareKip: category.fareForDistance(state.distanceKm),
                  selected: state.category == category,
                  onTap: () => context
                      .read<RideBloc>()
                      .add(RideCategorySelected(category)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const _ConfirmButton(),
      ],
    );
  }
}

class _RouteRecapRow extends StatelessWidget {
  const _RouteRecapRow({
    required this.pickup,
    required this.destination,
    required this.onChange,
  });

  final String pickup;
  final String destination;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.fromLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  pickup,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  strings.toLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  destination,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          TextButton(
            onPressed: onChange,
            child: Text(
              strings.change,
              style: TextStyle(
                color: colors.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    super.key,
    required this.category,
    required this.fareKip,
    required this.selected,
    required this.onTap,
  });

  final RideCategory category;
  final int fareKip;
  final bool selected;
  final VoidCallback onTap;

  IconData get _fallbackIcon => switch (category) {
        RideCategory.car => LucideIcons.carFront,
        RideCategory.motorbike => LucideIcons.bike,
      };

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);
    final displayLabel = switch (category) {
      RideCategory.car => strings.vehicleCar,
      RideCategory.motorbike => strings.vehicleMotorbike,
    };
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: selected ? colors.accentTint : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Image.asset(
                category.assetPath,
                width: 44,
                height: 44,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Icon(
                  _fallbackIcon,
                  color: selected ? colors.brand : colors.textPrimary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$displayLabel · ${strings.seatsLabel(category.seatCapacity)}',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      strings.arrivalIn(category.etaWindow),
                      style: TextStyle(
                        fontSize: 12.5,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '₭ $fareKip',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: selected ? colors.accent : colors.textPrimary,
                  fontFeatures: const [
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);
    final state = context.watch<RideBloc>().state;
    final category =
        state is RideSelecting ? state.category : RideCategory.car;
    final fareKip = state is RideSelecting
        ? category.fareForDistance(state.distanceKm)
        : category.baseFareKip;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Icon(
                LucideIcons.banknote,
                size: 16,
                color: colors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                strings.payDriverDirectly,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 52,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.brand,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () =>
                context.read<RideBloc>().add(const RideConfirmRequested()),
            child: Text(
              '${strings.confirmRide} · ₭ $fareKip',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
