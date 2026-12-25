import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ride_booking/features/auth/presentation/pages/welcome_page.dart';

void main() {
  testWidgets('steps through 3 onboarding slides and calls onFinished',
      (tester) async {
    var finished = false;

    await tester.pumpWidget(
      MaterialApp(
        home: WelcomePage(
          onFinished: () => finished = true,
        ),
      ),
    );

    // Slide 1
    expect(find.text('GoGoDriving'), findsOneWidget);
    expect(find.text('Fast rides across Laos'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding_primary_button')));
    await tester.pumpAndSettle();

    // Slide 2
    expect(find.text('Upfront fares in Kip (₭)'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding_primary_button')));
    await tester.pumpAndSettle();

    // Slide 3
    expect(find.text('Live driver tracking'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding_primary_button')));
    expect(finished, isTrue);
  });

  testWidgets('Skip button calls onFinished immediately', (tester) async {
    var finished = false;

    await tester.pumpWidget(
      MaterialApp(
        home: WelcomePage(
          onFinished: () => finished = true,
        ),
      ),
    );

    await tester.tap(find.text('Skip'));
    expect(finished, isTrue);
  });
}
