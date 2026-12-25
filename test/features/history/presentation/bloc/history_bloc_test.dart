import 'package:flutter_test/flutter_test.dart';
import 'package:ride_booking/features/history/data/repositories/in_memory_history_repository.dart';
import 'package:ride_booking/features/history/domain/entities/trip_history_entry.dart';
import 'package:ride_booking/features/history/presentation/bloc/history_bloc.dart';

void main() {
  test('records finished trips and updates post-ride driver rating + tags', () async {
    final bloc = HistoryBloc(
      repository: InMemoryHistoryRepository(initialTrips: const []),
    );

    expect(bloc.state.trips, isEmpty);
    expect(bloc.state.monthlySummaryLabel, 'This month · 0 rides · ₭ 0');

    bloc.add(
      const HistoryTripRecorded(
        TripHistoryEntry(
          id: 'trip-101',
          dateLabel: 'Today · 21:15',
          pickup: 'Patuxai Blvd',
          destination: 'Wattay International Airport',
          vehicle: 'GoGo Car',
          driverName: 'Somchai',
          plate: 'LP 1234',
          paymentMethod: 'Cash',
          fareKip: 45000,
          completed: true,
        ),
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.trips, hasLength(1));
    expect(bloc.state.monthlySummaryLabel, 'This month · 1 ride · ₭ 45,000');

    bloc.add(
      const HistoryTripRated(
        tripId: 'trip-101',
        rating: 5,
        feedbackTags: ['Clean car', 'Polite driver'],
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.trips.first.driverRating, 5);
    expect(
      bloc.state.trips.first.feedbackTags,
      ['Clean car', 'Polite driver'],
    );

    await bloc.close();
  });
}
