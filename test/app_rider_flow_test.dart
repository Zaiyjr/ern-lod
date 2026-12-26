import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ride_booking/app.dart';
import 'package:ride_booking/core/config/app_flavor.dart';
import 'package:ride_booking/injection_container.dart';

void main() {
  testWidgets(
      'full RideBookingApp Rider flow: sign in, tap Home/History/Account, open Where to?',
      (tester) async {
    AppConfig.current = AppConfig.dev;
    await sl.reset();
    await initInjection();

    await tester.pumpWidget(const RideBookingApp());
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));

    // Step through Welcome if shown
    if (find.text('Skip').evaluate().isNotEmpty) {
      await tester.tap(find.text('Skip'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
    }

    // Sign in via Demo Account if on LoginPage
    if (find.text('Use demo account').evaluate().isNotEmpty) {
      await tester.ensureVisible(find.text('Use demo account'));
      await tester.tap(find.text('Use demo account'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
    }

    // Confirm we landed on Rider Home
    expect(find.byKey(const Key('home_where_to_pill')), findsOneWidget);

    // Tap History tab
    await tester.tap(find.text('History'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Recent trips'), findsOneWidget);

    // Tap Account tab
    await tester.tap(find.text('Account'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Become a driver'), findsOneWidget);

    // Return to Home tab
    await tester.tap(find.text('Home'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byKey(const Key('home_where_to_pill')), findsOneWidget);

    // Tap "Where to?" and pick a Vientiane landmark
    await tester.tap(find.byKey(const Key('home_where_to_pill')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Plan your ride'), findsOneWidget);

    await tester.tap(find.text('Wattay International Airport'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Choose a ride'), findsOneWidget);
  });
}
