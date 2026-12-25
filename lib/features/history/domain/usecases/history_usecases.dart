import '../entities/trip_history_entry.dart';
import '../repositories/history_repository.dart';

/// Use cases for passenger trip history operations (`AGENTS.md` Clean Architecture).
class LoadTripHistory {
  const LoadTripHistory(this._repository);

  final HistoryRepository _repository;

  List<TripHistoryEntry> call() => _repository.loadTrips();
}

class RecordFinishedTrip {
  const RecordFinishedTrip(this._repository);

  final HistoryRepository _repository;

  List<TripHistoryEntry> call(TripHistoryEntry entry) =>
      _repository.addTrip(entry);
}

class SubmitTripRating {
  const SubmitTripRating(this._repository);

  final HistoryRepository _repository;

  List<TripHistoryEntry> call({
    required String tripId,
    required int rating,
    List<String> feedbackTags = const [],
  }) =>
      _repository.rateTrip(
        tripId: tripId,
        rating: rating,
        feedbackTags: feedbackTags,
      );
}
