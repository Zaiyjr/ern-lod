import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ride_booking/features/ride/domain/entities/ride.dart';
import 'package:ride_booking/features/ride/domain/entities/ride_category.dart';
import 'package:ride_booking/features/ride/presentation/bloc/ride_bloc.dart';
import 'package:ride_booking/features/ride/presentation/bloc/ride_event.dart';
import 'package:ride_booking/features/ride/presentation/bloc/ride_state.dart';
import 'package:ride_booking/features/ride/presentation/widgets/ride_tracking_panel.dart';

void main() {
  RideBloc createFastBloc() => RideBloc(
        matchDelay: const Duration(milliseconds: 20),
        pickupDelay: const Duration(milliseconds: 50),
        tripDelay: const Duration(milliseconds: 50),
      );

  group('RideBloc recovery transitions', () {
    test('RideMatchTimedOut enters RideNoDriverFound and retries into RideMatching',
        () async {
      final bloc = createFastBloc();
      addTearDown(bloc.close);

      bloc.add(const RideDestinationSelected(
        pickup: 'Patuxai',
        destination: 'Wattay Airport',
      ));
      bloc.add(const RideCategorySelected(RideCategory.motorbike));
      bloc.add(const RideConfirmRequested());
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state, isA<RideMatching>());
      final originalFare = (bloc.state as RideMatching).ride.fareKip;

      bloc.add(const RideMatchTimedOut());
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state, isA<RideNoDriverFound>());
      expect(rideOf(bloc.state)?.status, RideStatus.noDriverFound);

      bloc.add(const RideRetryRequested());
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state, isA<RideMatching>());
      final retried = (bloc.state as RideMatching).ride;
      expect(retried.pickup, 'Patuxai');
      expect(retried.destination, 'Wattay Airport');
      expect(retried.category, RideCategory.motorbike);
      expect(retried.fareKip, originalFare);
      expect(retried.driver, isNull);

      // Fresh match timer succeeds into RideAssigned
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(bloc.state, isA<RideAssigned>());
    });

    test('RideDriverCancelledRequested enters RideDriverCancelled and returns home',
        () async {
      final bloc = createFastBloc();
      addTearDown(bloc.close);

      bloc.add(const RideDestinationSelected(
        pickup: 'Morning Market',
        destination: 'That Luang',
      ));
      bloc.add(const RideConfirmRequested());
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(bloc.state, isA<RideAssigned>());

      bloc.add(const RideDriverCancelledRequested(reason: 'Flat tire nearby'));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state, isA<RideDriverCancelled>());
      final cancelled = bloc.state as RideDriverCancelled;
      expect(cancelled.ride.status, RideStatus.driverCancelled);
      expect(cancelled.reason, 'Flat tire nearby');

      bloc.add(const RideCompletionAcknowledged());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state, isA<RideIdle>());
    });
  });

  group('RideTrackingPanel recovery UI', () {
    testWidgets('renders No Driver Found recovery with Try again and Back to Home',
        (tester) async {
      final bloc = createFastBloc();
      addTearDown(bloc.close);

      bloc.add(const RideDestinationSelected(
        pickup: 'Patuxai',
        destination: 'Wattay Airport',
      ));
      bloc.add(const RideConfirmRequested());
      await tester.pump();
      bloc.add(const RideMatchTimedOut());
      await tester.pump();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider.value(
              value: bloc,
              child: BlocBuilder<RideBloc, RideState>(
                builder: (context, state) => RideTrackingPanel(state: state),
              ),
            ),
          ),
        ),
      );

      expect(find.text('No driver found'), findsOneWidget);
      expect(find.byKey(const Key('ride_recovery_retry_cta')), findsOneWidget);
      expect(find.byKey(const Key('ride_recovery_home_cta')), findsOneWidget);

      await tester.tap(find.byKey(const Key('ride_recovery_retry_cta')));
      await tester.pump();
      expect(bloc.state, isA<RideMatching>());
      expect(find.text('Finding your driver'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 200));
    });

    testWidgets('renders Driver Cancelled recovery and returns home on tap',
        (tester) async {
      final bloc = createFastBloc();
      addTearDown(bloc.close);

      bloc.add(const RideDestinationSelected(
        pickup: 'Patuxai',
        destination: 'That Luang',
      ));
      bloc.add(const RideConfirmRequested());
      await tester.pump(const Duration(milliseconds: 40));
      bloc.add(const RideDriverCancelledRequested());
      await tester.pump();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider.value(
              value: bloc,
              child: BlocBuilder<RideBloc, RideState>(
                builder: (context, state) => RideTrackingPanel(state: state),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Driver cancelled'), findsOneWidget);
      await tester.tap(find.byKey(const Key('ride_recovery_home_cta')));
      await tester.pump();
      expect(bloc.state, isA<RideIdle>());
    });
  });
}
