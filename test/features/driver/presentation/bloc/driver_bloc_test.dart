import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import 'package:ride_booking/features/driver/domain/entities/driver_job.dart';
import 'package:ride_booking/features/driver/presentation/bloc/driver_bloc.dart';
import 'package:ride_booking/features/ride/domain/entities/ride_category.dart';

void main() {
  const sampleJob = DriverJob(
    id: 'rider-job-1',
    riderName: 'Alex Rider',
    pickup: 'Patuxai Monument',
    destination: 'Wattay Airport',
    pickupPoint: LatLng(17.9706, 102.6186),
    destinationPoint: LatLng(17.9883, 102.5633),
    category: RideCategory.standard,
    fareKip: 80000,
    distanceKm: 6.4,
    durationMinutes: 14,
  );

  test('full Driver loop updates earnings on completion', () async {
    final bloc = DriverBloc(
      incomingDelay: const Duration(milliseconds: 20),
      countdownSeconds: 15,
      initialEarnings: const DriverEarningsSummary(
        todayTrips: 1,
        todayFareKip: 45000,
        weekTrips: 5,
        weekFareKip: 250000,
      ),
    );
    addTearDown(bloc.close);

    expect(bloc.state, isA<DriverOffline>());

    bloc.add(const DriverJobInjected(sampleJob));
    bloc.add(const DriverGoOnlineRequested());
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state, isA<DriverIncomingRequest>());
    expect((bloc.state as DriverIncomingRequest).job.id, 'rider-job-1');

    bloc.add(const DriverRequestAccepted());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state, isA<DriverHeadingToPickup>());
    expect((bloc.state as DriverHeadingToPickup).arrivedAtPickup, isFalse);

    bloc.add(const DriverArrivedAtPickup());
    await Future<void>.delayed(Duration.zero);
    expect((bloc.state as DriverHeadingToPickup).arrivedAtPickup, isTrue);

    bloc.add(const DriverTripStarted());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state, isA<DriverTripInProgress>());

    bloc.add(const DriverTripCompletedRequested());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state, isA<DriverTripCompleted>());
    expect(bloc.state.earnings.todayTrips, 2);
    expect(bloc.state.earnings.todayFareKip, 125000);
    expect(bloc.state.earnings.weekTrips, 6);
    expect(bloc.state.earnings.weekFareKip, 330000);
  });

  test('declining incoming request returns to online idle and fires simulated job',
      () async {
    final bloc = DriverBloc(incomingDelay: const Duration(milliseconds: 25));
    addTearDown(bloc.close);

    bloc.add(const DriverGoOnlineRequested());
    await Future<void>.delayed(const Duration(milliseconds: 45));
    expect(bloc.state, isA<DriverIncomingRequest>());

    bloc.add(const DriverRequestDeclined());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state, isA<DriverOnlineIdle>());
  });

  test('cancelling pickup with reason returns driver to online idle', () async {
    final bloc = DriverBloc(incomingDelay: const Duration(milliseconds: 20));
    addTearDown(bloc.close);

    bloc.add(const DriverJobInjected(sampleJob));
    bloc.add(const DriverGoOnlineRequested());
    await Future<void>.delayed(Duration.zero);
    bloc.add(const DriverRequestAccepted());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state, isA<DriverHeadingToPickup>());

    bloc.add(const DriverJobCancelledByDriver(reason: 'Rider no-show'));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state, isA<DriverOnlineIdle>());
  });
}
