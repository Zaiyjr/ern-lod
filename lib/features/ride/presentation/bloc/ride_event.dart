import 'package:equatable/equatable.dart';

import '../../domain/entities/ride_category.dart';

/// Events driving the ride request lifecycle (UI-only slice).
///
/// Not `sealed`: the ride Bloc library defines internal timer events
/// that extend this type.
abstract class RideEvent extends Equatable {
  const RideEvent();

  @override
  List<Object?> get props => const [];
}

/// A pickup/destination pair was picked (saved place, recents, or search).
class RideDestinationSelected extends RideEvent {
  const RideDestinationSelected({
    required this.pickup,
    required this.destination,
    this.initialCategory,
  });

  final String pickup;
  final String destination;
  final RideCategory? initialCategory;

  @override
  List<Object?> get props => [pickup, destination, initialCategory];
}

/// Returns the Home sheet from ride selection back to the idle state.
class RideDestinationCleared extends RideEvent {
  const RideDestinationCleared();
}

/// Real road distance and driving duration resolved from OSRM routing.
class RideRouteUpdated extends RideEvent {
  const RideRouteUpdated({
    required this.distanceKm,
    required this.durationMinutes,
  });

  final double distanceKm;
  final int durationMinutes;

  @override
  List<Object?> get props => [distanceKm, durationMinutes];
}

class RideCategorySelected extends RideEvent {
  const RideCategorySelected(this.category);

  final RideCategory category;

  @override
  List<Object?> get props => [category];
}

/// The rider confirmed the selected category; ride enters matching.
class RideConfirmRequested extends RideEvent {
  const RideConfirmRequested();
}

/// The rider cancelled the ride while it is being matched or assigned.
class RideCancelRequested extends RideEvent {
  const RideCancelRequested();
}

/// The rider dismissed a finished (completed or cancelled) ride summary,
/// optionally attaching a 1–5 star driver rating and compliment tags.
class RideCompletionAcknowledged extends RideEvent {
  const RideCompletionAcknowledged({
    this.rating,
    this.feedbackTags = const [],
  });

  final int? rating;
  final List<String> feedbackTags;

  @override
  List<Object?> get props => [rating, feedbackTags];
}

/// Matching timed out before any driver accepted the request.
class RideMatchTimedOut extends RideEvent {
  const RideMatchTimedOut();
}

/// An assigned driver cancelled before reaching pickup.
class RideDriverCancelledRequested extends RideEvent {
  const RideDriverCancelledRequested({this.reason});

  final String? reason;

  @override
  List<Object?> get props => [reason];
}

/// Re-enters matching with the same route, category, and upfront fare after
/// a no-driver or driver-cancelled recovery state.
class RideRetryRequested extends RideEvent {
  const RideRetryRequested();
}

