import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/in_memory_history_repository.dart';
import '../../domain/entities/trip_history_entry.dart';
import '../../domain/repositories/history_repository.dart';
import '../../domain/usecases/history_usecases.dart';

sealed class HistoryEvent extends Equatable {
  const HistoryEvent();

  @override
  List<Object?> get props => const [];
}

class HistoryStarted extends HistoryEvent {
  const HistoryStarted();
}

class HistoryTripRecorded extends HistoryEvent {
  const HistoryTripRecorded(this.entry);

  final TripHistoryEntry entry;

  @override
  List<Object?> get props => [entry];
}

class HistoryTripRated extends HistoryEvent {
  const HistoryTripRated({
    required this.tripId,
    required this.rating,
    this.feedbackTags = const [],
  });

  final String tripId;
  final int rating;
  final List<String> feedbackTags;

  @override
  List<Object?> get props => [tripId, rating, feedbackTags];
}

class HistoryState extends Equatable {
  const HistoryState({required this.trips});

  final List<TripHistoryEntry> trips;

  int get completedCount => trips.where((t) => t.completed).length;

  int get totalCompletedFareKip => trips
      .where((t) => t.completed)
      .fold<int>(0, (sum, item) => sum + item.fareKip);

  String get monthlySummaryLabel {
    final count = completedCount;
    final ridesWord = count == 1 ? 'ride' : 'rides';
    final total = TripHistoryEntry.formatKip(totalCompletedFareKip);
    return 'This month · $count $ridesWord · ₭ $total';
  }

  @override
  List<Object?> get props => [trips];
}

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  factory HistoryBloc({HistoryRepository? repository}) {
    final repo = repository ?? InMemoryHistoryRepository();
    return HistoryBloc._internal(
      loadTripHistory: LoadTripHistory(repo),
      recordFinishedTrip: RecordFinishedTrip(repo),
      submitTripRating: SubmitTripRating(repo),
    );
  }

  /// Convenience constructor sharing a single repository instance across all use cases.
  factory HistoryBloc.fromRepository(HistoryRepository repository) =>
      HistoryBloc(repository: repository);

  HistoryBloc._internal({
    required LoadTripHistory loadTripHistory,
    required this._recordFinishedTrip,
    required this._submitTripRating,
  })  : _loadTripHistory = loadTripHistory,
        super(HistoryState(trips: loadTripHistory())) {
    on<HistoryStarted>(_onStarted);
    on<HistoryTripRecorded>(_onTripRecorded);
    on<HistoryTripRated>(_onTripRated);
  }

  final LoadTripHistory _loadTripHistory;
  final RecordFinishedTrip _recordFinishedTrip;
  final SubmitTripRating _submitTripRating;

  /// Safe lookup when `HistoryPage` or `HomePage` is mounted in isolated widget tests.
  static HistoryBloc? maybeOf(BuildContext context) {
    try {
      return BlocProvider.of<HistoryBloc>(context, listen: false);
    } on Object {
      return null;
    }
  }

  static List<TripHistoryEntry>? watchTrips(BuildContext context) {
    try {
      return BlocProvider.of<HistoryBloc>(context, listen: true).state.trips;
    } on Object {
      return null;
    }
  }

  void _onStarted(HistoryStarted event, Emitter<HistoryState> emit) {
    emit(HistoryState(trips: _loadTripHistory()));
  }

  void _onTripRecorded(HistoryTripRecorded event, Emitter<HistoryState> emit) {
    emit(HistoryState(trips: _recordFinishedTrip(event.entry)));
  }

  void _onTripRated(HistoryTripRated event, Emitter<HistoryState> emit) {
    emit(
      HistoryState(
        trips: _submitTripRating(
          tripId: event.tripId,
          rating: event.rating,
          feedbackTags: event.feedbackTags,
        ),
      ),
    );
  }
}
