/// Vehicle categories offered on the Home ride-selection sheet.
///
/// Fare and ETA values are presentation-only placeholders for the UI-only
/// slice; real prices must come from the rides API once wired (PRD §8).
enum RideCategory {
  standard(
    'Ride',
    seatCapacity: 4,
    baseFareKip: 45000,
    perKmKip: 8000,
    etaWindow: '3–6 min',
  ),
  xl(
    'XL',
    seatCapacity: 6,
    baseFareKip: 78000,
    perKmKip: 12000,
    etaWindow: '6–10 min',
  ),
  share(
    'Share',
    seatCapacity: 2,
    baseFareKip: 28000,
    perKmKip: 5000,
    etaWindow: '5–8 min',
  );

  const RideCategory(
    this.label, {
    required this.seatCapacity,
    required this.baseFareKip,
    required this.perKmKip,
    required this.etaWindow,
  });

  /// English-first display label; kept short so it also fits a chip.
  final String label;

  final int seatCapacity;

  /// Base fare in Lao kip covering the first 2 km.
  final int baseFareKip;

  /// Per-kilometer rate in Lao kip beyond the initial 2 km.
  final int perKmKip;

  /// Presentation placeholder arrival window label.
  final String etaWindow;

  /// Calculates an upfront fixed fare in Lao kip rounded to the nearest
  /// 1,000 ₭. Falls back to [baseFareKip] when [distanceKm] is not yet known.
  int fareForDistance(double? distanceKm) {
    if (distanceKm == null) return baseFareKip;
    final extraKm = (distanceKm - 2.0).clamp(0.0, 500.0);
    final raw = baseFareKip + (extraKm * perKmKip);
    return (raw / 1000).round() * 1000;
  }
}
