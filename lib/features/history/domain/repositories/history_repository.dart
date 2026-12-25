import '../entities/trip_history_entry.dart';

/// Domain contract for reading, appending, and rating passenger trip history.
abstract class HistoryRepository {
  List<TripHistoryEntry> loadTrips();

  List<TripHistoryEntry> addTrip(TripHistoryEntry entry);

  List<TripHistoryEntry> rateTrip({
    required String tripId,
    required int rating,
    List<String> feedbackTags = const [],
  });
}
