import '../../domain/entities/trip_history_entry.dart';
import '../../domain/repositories/history_repository.dart';

/// Session-backed repository pre-seeded with realistic Vientiane trips and
/// accepting newly completed or cancelled rides during the app session.
class InMemoryHistoryRepository implements HistoryRepository {
  InMemoryHistoryRepository({List<TripHistoryEntry>? initialTrips})
      : _trips = List<TripHistoryEntry>.from(initialTrips ?? defaultSeedTrips);

  final List<TripHistoryEntry> _trips;

  static const List<TripHistoryEntry> defaultSeedTrips = [
    TripHistoryEntry(
      id: 'seed-1',
      dateLabel: 'Yesterday · 18:42',
      pickup: 'Patuxai',
      destination: 'Wattay Airport',
      vehicle: 'GoGo Car',
      driverName: 'Somchai K.',
      plate: 'ກຂ 4821',
      paymentMethod: 'Cash / QR (Direct to driver)',
      fareKip: 95000,
      completed: true,
      driverRating: 5,
      feedbackTags: ['Clean car', 'Smooth driving'],
    ),
    TripHistoryEntry(
      id: 'seed-2',
      dateLabel: 'Mon, 23 Dec · 09:15',
      pickup: 'Morning Market',
      destination: 'That Luang',
      vehicle: 'GoGo Motorbike',
      driverName: 'Bounmy P.',
      plate: 'ນຄ 1904',
      paymentMethod: 'Cash / QR (Direct to driver)',
      fareKip: 24000,
      completed: true,
      driverRating: 5,
    ),
    TripHistoryEntry(
      id: 'seed-3',
      dateLabel: 'Sat, 21 Dec · 20:05',
      pickup: 'Riverside Park',
      destination: 'Setthathirath Rd',
      vehicle: 'GoGo Car',
      driverName: 'Vilasack S.',
      plate: 'ກລ 7312',
      paymentMethod: 'Cash / QR (Direct to driver)',
      fareKip: 45000,
      completed: true,
    ),
  ];

  @override
  List<TripHistoryEntry> loadTrips() => List<TripHistoryEntry>.unmodifiable(_trips);

  @override
  List<TripHistoryEntry> addTrip(TripHistoryEntry entry) {
    final existingIdx = _trips.indexWhere((t) => t.id == entry.id);
    if (existingIdx >= 0) {
      _trips[existingIdx] = entry;
    } else {
      _trips.insert(0, entry);
    }
    return List<TripHistoryEntry>.unmodifiable(_trips);
  }

  @override
  List<TripHistoryEntry> rateTrip({
    required String tripId,
    required int rating,
    List<String> feedbackTags = const [],
  }) {
    final clamped = rating.clamp(1, 5);
    final idx = _trips.indexWhere((t) => t.id == tripId);
    if (idx >= 0) {
      _trips[idx] = _trips[idx].copyWith(
        driverRating: clamped,
        feedbackTags: List<String>.unmodifiable(feedbackTags),
      );
    }
    return List<TripHistoryEntry>.unmodifiable(_trips);
  }
}
