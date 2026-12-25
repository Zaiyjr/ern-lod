import 'package:equatable/equatable.dart';

/// Immutable historical trip record displayed in `HistoryPage` and its
/// receipt modal sheet.
class TripHistoryEntry extends Equatable {
  const TripHistoryEntry({
    required this.id,
    required this.dateLabel,
    required this.pickup,
    required this.destination,
    required this.vehicle,
    required this.driverName,
    required this.plate,
    required this.paymentMethod,
    required this.fareKip,
    required this.completed,
    this.driverRating,
    this.feedbackTags = const [],
  });

  final String id;
  final String dateLabel;
  final String pickup;
  final String destination;
  final String vehicle;
  final String driverName;
  final String plate;
  final String paymentMethod;

  /// Fare amount in Lao Kip (`₭`), formatted with tabular figures in UI.
  final int fareKip;
  final bool completed;

  /// Optional 1–5 star rating submitted by the passenger after trip completion.
  final int? driverRating;

  /// Optional quick compliment/feedback tags chosen with the rating.
  final List<String> feedbackTags;

  String get route => '$pickup → $destination';
  String get statusLabel => completed ? 'Completed' : 'Cancelled';
  String get formattedFare => '₭ ${formatKip(fareKip)}';

  TripHistoryEntry copyWith({
    int? driverRating,
    List<String>? feedbackTags,
  }) {
    return TripHistoryEntry(
      id: id,
      dateLabel: dateLabel,
      pickup: pickup,
      destination: destination,
      vehicle: vehicle,
      driverName: driverName,
      plate: plate,
      paymentMethod: paymentMethod,
      fareKip: fareKip,
      completed: completed,
      driverRating: driverRating ?? this.driverRating,
      feedbackTags: feedbackTags ?? this.feedbackTags,
    );
  }

  /// Formats integer Kip values with comma thousands separators (`95000` → `95,000`).
  static String formatKip(int amount) {
    final digits = amount.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return amount < 0 ? '-${buffer.toString()}' : buffer.toString();
  }

  @override
  List<Object?> get props => [
        id,
        dateLabel,
        pickup,
        destination,
        vehicle,
        driverName,
        plate,
        paymentMethod,
        fareKip,
        completed,
        driverRating,
        feedbackTags,
      ];
}
