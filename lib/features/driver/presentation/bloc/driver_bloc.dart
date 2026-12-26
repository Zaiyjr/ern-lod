import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../../../ride/domain/entities/ride_category.dart';
import '../../domain/entities/driver_job.dart';

abstract class DriverEvent extends Equatable {
  const DriverEvent();

  @override
  List<Object?> get props => const [];
}

class DriverGoOnlineRequested extends DriverEvent {
  const DriverGoOnlineRequested();
}

class DriverGoOfflineRequested extends DriverEvent {
  const DriverGoOfflineRequested();
}

class DriverJobInjected extends DriverEvent {
  const DriverJobInjected(this.job);

  final DriverJob job;

  @override
  List<Object?> get props => [job];
}

class DriverRequestAccepted extends DriverEvent {
  const DriverRequestAccepted();
}

class DriverRequestDeclined extends DriverEvent {
  const DriverRequestDeclined();
}

class DriverJobCancelledByDriver extends DriverEvent {
  const DriverJobCancelledByDriver({required this.reason});

  final String reason;

  @override
  List<Object?> get props => [reason];
}

class DriverArrivedAtPickup extends DriverEvent {
  const DriverArrivedAtPickup();
}

class DriverTripStarted extends DriverEvent {
  const DriverTripStarted();
}

class DriverTripCompletedRequested extends DriverEvent {
  const DriverTripCompletedRequested();
}

class DriverSummaryDismissed extends DriverEvent {
  const DriverSummaryDismissed();
}

class _DriverSimulatedJobArrived extends DriverEvent {
  const _DriverSimulatedJobArrived();
}

class _DriverCountdownTicked extends DriverEvent {
  const _DriverCountdownTicked();
}

sealed class DriverState extends Equatable {
  const DriverState({required this.earnings});

  final DriverEarningsSummary earnings;

  @override
  List<Object?> get props => [earnings];
}

class DriverOffline extends DriverState {
  const DriverOffline({required super.earnings});
}

class DriverOnlineIdle extends DriverState {
  const DriverOnlineIdle({required super.earnings});
}

class DriverIncomingRequest extends DriverState {
  const DriverIncomingRequest({
    required this.job,
    required this.secondsRemaining,
    required super.earnings,
  });

  final DriverJob job;
  final int secondsRemaining;

  @override
  List<Object?> get props => [job, secondsRemaining, earnings];
}

class DriverHeadingToPickup extends DriverState {
  const DriverHeadingToPickup({
    required this.job,
    required this.arrivedAtPickup,
    required super.earnings,
  });

  final DriverJob job;
  final bool arrivedAtPickup;

  @override
  List<Object?> get props => [job, arrivedAtPickup, earnings];
}

class DriverTripInProgress extends DriverState {
  const DriverTripInProgress({
    required this.job,
    required super.earnings,
  });

  final DriverJob job;

  @override
  List<Object?> get props => [job, earnings];
}

class DriverTripCompleted extends DriverState {
  const DriverTripCompleted({
    required this.job,
    required super.earnings,
  });

  final DriverJob job;

  @override
  List<Object?> get props => [job, earnings];
}

/// Drives the mock Driver Mode dispatch loop with optional live local
/// injection from Rider Mode (`RideMatching`).
class DriverBloc extends Bloc<DriverEvent, DriverState> {
  DriverBloc({
    this.incomingDelay = const Duration(seconds: 3),
    this.countdownSeconds = 15,
    DriverEarningsSummary initialEarnings = DriverEarningsSummary.initialSeed,
  }) : super(DriverOffline(earnings: initialEarnings)) {
    on<DriverGoOnlineRequested>(_onGoOnline);
    on<DriverGoOfflineRequested>(_onGoOffline);
    on<DriverJobInjected>(_onJobInjected);
    on<DriverRequestAccepted>(_onAccept);
    on<DriverRequestDeclined>(_onDecline);
    on<DriverJobCancelledByDriver>(_onCancelledByDriver);
    on<DriverArrivedAtPickup>(_onArrived);
    on<DriverTripStarted>(_onTripStarted);
    on<DriverTripCompletedRequested>(_onTripCompleted);
    on<DriverSummaryDismissed>(_onSummaryDismissed);
    on<_DriverSimulatedJobArrived>(_onSimulatedJobArrived);
    on<_DriverCountdownTicked>(_onCountdownTicked);
  }

  final Duration incomingDelay;
  final int countdownSeconds;

  DriverJob? _pendingRiderJob;
  Timer? _incomingTimer;
  Timer? _countdownTimer;
  bool _closed = false;
  int _mockSeq = 0;

  static DriverBloc? maybeOf(BuildContext context) {
    try {
      return BlocProvider.of<DriverBloc>(context, listen: false);
    } on Object {
      return null;
    }
  }

  static DriverJob _defaultSimulatedJob(int seq) {
    final routes = [
      const DriverJob(
        id: 'mock-job-1',
        riderName: 'Khamla V.',
        pickup: 'Patuxai Monument',
        destination: 'Wattay International Airport',
        pickupPoint: LatLng(17.9706, 102.6186),
        destinationPoint: LatLng(17.9883, 102.5633),
        category: RideCategory.standard,
        fareKip: 80000,
        distanceKm: 6.4,
        durationMinutes: 14,
      ),
      const DriverJob(
        id: 'mock-job-2',
        riderName: 'Noy P.',
        pickup: 'Vientiane Center',
        destination: 'Pha That Luang',
        pickupPoint: LatLng(17.9639, 102.6161),
        destinationPoint: LatLng(17.9765, 102.6365),
        category: RideCategory.standard,
        fareKip: 55000,
        distanceKm: 3.3,
        durationMinutes: 9,
      ),
    ];
    final template = routes[seq % routes.length];
    return DriverJob(
      id: '${template.id}-$seq',
      riderName: template.riderName,
      pickup: template.pickup,
      destination: template.destination,
      pickupPoint: template.pickupPoint,
      destinationPoint: template.destinationPoint,
      category: template.category,
      fareKip: template.fareKip,
      distanceKm: template.distanceKm,
      durationMinutes: template.durationMinutes,
    );
  }

  void _cancelTimers() {
    _incomingTimer?.cancel();
    _countdownTimer?.cancel();
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_closed) return;
      add(const _DriverCountdownTicked());
    });
  }

  void _scheduleSimulatedJob() {
    _incomingTimer?.cancel();
    _incomingTimer = Timer(incomingDelay, () {
      if (_closed) return;
      add(const _DriverSimulatedJobArrived());
    });
  }

  void _onGoOnline(DriverGoOnlineRequested event, Emitter<DriverState> emit) {
    _cancelTimers();
    if (_pendingRiderJob != null) {
      final job = _pendingRiderJob!;
      _pendingRiderJob = null;
      emit(
        DriverIncomingRequest(
          job: job,
          secondsRemaining: countdownSeconds,
          earnings: state.earnings,
        ),
      );
      _startCountdown();
      return;
    }

    emit(DriverOnlineIdle(earnings: state.earnings));
    _scheduleSimulatedJob();
  }

  void _onGoOffline(DriverGoOfflineRequested event, Emitter<DriverState> emit) {
    _cancelTimers();
    emit(DriverOffline(earnings: state.earnings));
  }

  void _onJobInjected(DriverJobInjected event, Emitter<DriverState> emit) {
    if (state is DriverOnlineIdle) {
      _cancelTimers();
      emit(
        DriverIncomingRequest(
          job: event.job,
          secondsRemaining: countdownSeconds,
          earnings: state.earnings,
        ),
      );
      _startCountdown();
      return;
    }
    _pendingRiderJob = event.job;
  }

  void _onSimulatedJobArrived(
    _DriverSimulatedJobArrived event,
    Emitter<DriverState> emit,
  ) {
    if (state is! DriverOnlineIdle) return;
    final job = _pendingRiderJob ?? _defaultSimulatedJob(_mockSeq++);
    _pendingRiderJob = null;
    emit(
      DriverIncomingRequest(
        job: job,
        secondsRemaining: countdownSeconds,
        earnings: state.earnings,
      ),
    );
    _startCountdown();
  }

  void _onCountdownTicked(
    _DriverCountdownTicked event,
    Emitter<DriverState> emit,
  ) {
    final current = state;
    if (current is! DriverIncomingRequest) {
      _countdownTimer?.cancel();
      return;
    }
    final next = current.secondsRemaining - 1;
    if (next <= 0) {
      _countdownTimer?.cancel();
      emit(DriverOnlineIdle(earnings: current.earnings));
      _scheduleSimulatedJob();
      return;
    }
    emit(
      DriverIncomingRequest(
        job: current.job,
        secondsRemaining: next,
        earnings: current.earnings,
      ),
    );
  }

  void _onAccept(DriverRequestAccepted event, Emitter<DriverState> emit) {
    final current = state;
    if (current is! DriverIncomingRequest) return;
    _cancelTimers();
    emit(
      DriverHeadingToPickup(
        job: current.job,
        arrivedAtPickup: false,
        earnings: current.earnings,
      ),
    );
  }

  void _onDecline(DriverRequestDeclined event, Emitter<DriverState> emit) {
    final current = state;
    if (current is! DriverIncomingRequest) return;
    _cancelTimers();
    emit(DriverOnlineIdle(earnings: current.earnings));
    _scheduleSimulatedJob();
  }

  void _onCancelledByDriver(
    DriverJobCancelledByDriver event,
    Emitter<DriverState> emit,
  ) {
    final current = state;
    if (current is! DriverHeadingToPickup) return;
    _cancelTimers();
    emit(DriverOnlineIdle(earnings: current.earnings));
    _scheduleSimulatedJob();
  }

  void _onArrived(DriverArrivedAtPickup event, Emitter<DriverState> emit) {
    final current = state;
    if (current is! DriverHeadingToPickup) return;
    emit(
      DriverHeadingToPickup(
        job: current.job,
        arrivedAtPickup: true,
        earnings: current.earnings,
      ),
    );
  }

  void _onTripStarted(DriverTripStarted event, Emitter<DriverState> emit) {
    final current = state;
    if (current is! DriverHeadingToPickup) return;
    emit(
      DriverTripInProgress(
        job: current.job,
        earnings: current.earnings,
      ),
    );
  }

  void _onTripCompleted(
    DriverTripCompletedRequested event,
    Emitter<DriverState> emit,
  ) {
    final current = state;
    if (current is! DriverTripInProgress) return;
    final nextEarnings = current.earnings.recordCompleted(current.job);
    emit(
      DriverTripCompleted(
        job: current.job,
        earnings: nextEarnings,
      ),
    );
  }

  void _onSummaryDismissed(
    DriverSummaryDismissed event,
    Emitter<DriverState> emit,
  ) {
    final current = state;
    if (current is! DriverTripCompleted) return;
    emit(DriverOnlineIdle(earnings: current.earnings));
    _scheduleSimulatedJob();
  }

  @override
  Future<void> close() {
    _closed = true;
    _cancelTimers();
    return super.close();
  }
}
