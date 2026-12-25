import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ride_booking/features/ride/domain/entities/driver.dart';
import 'package:ride_booking/features/ride/domain/entities/ride.dart';
import 'package:ride_booking/features/ride/domain/entities/ride_category.dart';
import 'package:ride_booking/features/ride/presentation/pages/driver_chat_page.dart';
import 'package:ride_booking/features/ride/presentation/widgets/safety_shield_sheet.dart';

void main() {
  const driver = Driver(
    name: 'Somchai',
    vehicle: 'Toyota Vios · White',
    plate: 'LP 1234',
    rating: 4.9,
  );

  const sampleRide = Ride(
    id: 'trip-200',
    pickup: 'Patuxai Blvd',
    destination: 'Wattay International Airport',
    category: RideCategory.standard,
    fareKip: 45000,
    status: RideStatus.assigned,
    driver: driver,
    etaMinutes: 3,
  );

  testWidgets('DriverChatPage sends quick replies and custom pickup notes',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DriverChatPage(
          driver: driver,
          pickup: 'Patuxai Blvd',
        ),
      ),
    );

    expect(find.text('Somchai'), findsOneWidget);
    expect(find.text('Hi! On my way to Patuxai Blvd.'), findsOneWidget);

    // Tap quick reply pill
    await tester.tap(find.text("I'm at the pickup point"));
    await tester.pump();

    expect(find.text("I'm at the pickup point"), findsNWidgets(2));

    // Type custom pickup note and send
    await tester.enterText(
      find.byKey(const Key('driver_chat_input')),
      'Standing near the coffee stand',
    );
    await tester.tap(find.byKey(const Key('driver_chat_send_button')));
    await tester.pump();

    expect(find.text('Standing near the coffee stand'), findsOneWidget);
  });

  testWidgets('SafetyShieldSheet renders Laos hotlines and shares live trip',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => CupertinoButton(
              onPressed: () => SafetyShieldSheet.show(
                context,
                ride: sampleRide,
              ),
              child: const Text('Open safety'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open safety'));
    await tester.pumpAndSettle();

    expect(find.text('Safety toolkit'), findsOneWidget);
    expect(find.text('Share live trip status'), findsOneWidget);
    expect(find.text('Call Police · 1191'), findsOneWidget);
    expect(find.text('Call Ambulance / Rescue · 1195'), findsOneWidget);

    await tester.tap(find.byKey(const Key('safety_share_trip_action')));
    await tester.pumpAndSettle();

    expect(find.text('Safety toolkit'), findsNothing);
  });
}
