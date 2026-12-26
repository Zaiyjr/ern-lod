import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

import '../../../ride/domain/entities/ride_category.dart';

/// Immutable ride request dispatched to Driver Mode.
class DriverJob extends Equatable {
  const DriverJob({
    required this.id,
    required this.riderName,
    required this.pickup,
    required this.destination,
    required this.pickupPoint,
    required this.destinationPoint,
    required this.category,
    required this.fareKip,
    required this.distanceKm,
    required this.durationMinutes,
    this.completedAt,
  });

  final String id;
  final String riderName;
  final String pickup;
  final String destination;
  final LatLng pickupPoint;
  final LatLng destinationPoint;
  final RideCategory category;
  final int fareKip;
  final double distanceKm;
  final int durationMinutes;
  final DateTime? completedAt;

  DriverJob copyWith({DateTime? completedAt}) {
    return DriverJob(
      id: id,
      riderName: riderName,
      pickup: pickup,
      destination: destination,
      pickupPoint: pickupPoint,
      destinationPoint: destinationPoint,
      category: category,
      fareKip: fareKip,
      distanceKm: distanceKm,
      durationMinutes: durationMinutes,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        riderName,
        pickup,
        destination,
        pickupPoint,
        destinationPoint,
        category,
        fareKip,
        distanceKm,
        durationMinutes,
        completedAt,
      ];
}

/// Aggregated Driver earnings shown in Drive status pill & Driver Account tab.
class DriverEarningsSummary extends Equatable {
  const DriverEarningsSummary({
    required this.todayTrips,
    required this.todayFareKip,
    required this.weekTrips,
    required this.weekFareKip,
    this.completedJobs = const [],
  });

  final int todayTrips;
  final int todayFareKip;
  final int weekTrips;
  final int weekFareKip;
  final List<DriverJob> completedJobs;

  static const DriverEarningsSummary initialSeed = DriverEarningsSummary(
    todayTrips: 2,
    todayFareKip: 115000,
    weekTrips: 14,
    weekFareKip: 840000,
  );

  DriverEarningsSummary recordCompleted(DriverJob job) {
    final stamped = job.copyWith(completedAt: DateTime.now());
    return DriverEarningsSummary(
      todayTrips: todayTrips + 1,
      todayFareKip: todayFareKip + job.fareKip,
      weekTrips: weekTrips + 1,
      weekFareKip: weekFareKip + job.fareKip,
      completedJobs: List<DriverJob>.unmodifiable([stamped, ...completedJobs]),
    );
  }

  @override
  List<Object?> get props => [
        todayTrips,
        todayFareKip,
        weekTrips,
        weekFareKip,
        completedJobs,
      ];
}
