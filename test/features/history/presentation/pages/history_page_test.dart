import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ride_booking/features/history/data/repositories/in_memory_history_repository.dart';
import 'package:ride_booking/features/history/domain/entities/trip_history_entry.dart';
import 'package:ride_booking/features/history/presentation/bloc/history_bloc.dart';
import 'package:ride_booking/features/history/presentation/pages/history_page.dart';

void main() {
  testWidgets('renders summary, segmented filter, and sample trips',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HistoryPage(onStartRide: () {}),
      ),
    );

    expect(find.text('History'), findsWidgets);
    expect(find.text('This month · 3 rides · ₭ 185,000'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Completed'), findsWidgets);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Patuxai → Wattay Airport'), findsOneWidget);
    expect(find.text('Morning Market → That Luang'), findsOneWidget);
  });

  testWidgets('shows empty state for Cancelled filter and calls onStartRide',
      (tester) async {
    var startedRide = false;

    await tester.pumpWidget(
      MaterialApp(
        home: HistoryPage(onStartRide: () => startedRide = true),
      ),
    );

    await tester.tap(find.text('Cancelled'));
    await tester.pumpAndSettle();

    expect(find.text('No cancelled rides'), findsOneWidget);
    expect(find.text('Start a ride'), findsOneWidget);

    await tester.tap(find.text('Start a ride'));
    expect(startedRide, isTrue);
  });

  testWidgets('tapping a trip opens receipt sheet and triggers onRepeatTrip',
      (tester) async {
    String? repeatedDestination;

    await tester.pumpWidget(
      MaterialApp(
        home: HistoryPage(
          onStartRide: () {},
          onRepeatTrip: (dest) => repeatedDestination = dest,
        ),
      ),
    );

    await tester.tap(find.text('Patuxai → Wattay Airport'));
    await tester.pumpAndSettle();

    expect(find.text('Trip receipt'), findsOneWidget);
    expect(find.text('Repeat trip'), findsOneWidget);

    await tester.tap(find.text('Repeat trip'));
    await tester.pumpAndSettle();

    expect(repeatedDestination, 'Wattay Airport');
  });

  testWidgets('reflects live recorded trips and submitted ratings from HistoryBloc',
      (tester) async {
    final historyBloc = HistoryBloc(
      repository: InMemoryHistoryRepository(initialTrips: const []),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: historyBloc,
          child: HistoryPage(onStartRide: () {}),
        ),
      ),
    );

    expect(find.text('No rides yet'), findsOneWidget);

    historyBloc.add(
      const HistoryTripRecorded(
        TripHistoryEntry(
          id: 'trip-live-1',
          dateLabel: 'Today · 21:20',
          pickup: 'Pha That Luang',
          destination: 'Wattay International Airport',
          vehicle: 'GoGo XL',
          driverName: 'Kevin Phet',
          plate: 'LP 8899',
          paymentMethod: 'BCEL OnePay',
          fareKip: 78000,
          completed: true,
          driverRating: 5,
          feedbackTags: ['Clean car'],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Pha That Luang → Wattay International Airport'),
      findsOneWidget,
    );
    expect(find.text('This month · 1 ride · ₭ 78,000'), findsOneWidget);

    await tester.tap(
      find.text('Pha That Luang → Wattay International Airport'),
    );
    await tester.pumpAndSettle();

    expect(find.text('5 / 5'), findsOneWidget);
    expect(find.text('Clean car'), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
  });
}
