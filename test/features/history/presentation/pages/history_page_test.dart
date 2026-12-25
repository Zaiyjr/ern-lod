import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
