import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

/// Calculated driving route between pickup and destination.
@immutable
class RouteEstimate {
  const RouteEstimate({
    required this.points,
    required this.distanceKm,
    required this.durationMinutes,
    this.isFallback = false,
  });

  final List<LatLng> points;
  final double distanceKm;
  final int durationMinutes;

  /// True when OSRM was unreachable and a haversine straight-line estimate
  /// was used instead.
  final bool isFallback;

  String get formattedDistance => '${distanceKm.toStringAsFixed(1)} km';
  String get formattedDuration => '$durationMinutes min';
  String get summaryLabel => '$formattedDistance · $formattedDuration';
}

/// Fetches real road-following polylines, distances, and driving durations
/// from the public OSRM API, with an offline-safe haversine fallback and
/// local session cache.
class RoutingService {
  RoutingService({http.Client? client})
      : _ownsClient = client == null,
        _client = client ?? http.Client();

  final http.Client _client;
  final bool _ownsClient;
  final Map<String, RouteEstimate> _cache = {};

  static const Distance _haversine = Distance();
  static const _host = 'router.project-osrm.org';
  static const _timeout = Duration(seconds: 6);

  String _cacheKey(LatLng from, LatLng to) =>
      '${from.latitude.toStringAsFixed(4)},${from.longitude.toStringAsFixed(4)}'
      '->'
      '${to.latitude.toStringAsFixed(4)},${to.longitude.toStringAsFixed(4)}';

  /// Returns a road-following [RouteEstimate] from OSRM, or a haversine
  /// fallback estimate if the network is unavailable.
  Future<RouteEstimate> calculateRoute(LatLng from, LatLng to) async {
    final key = _cacheKey(from, to);
    final cached = _cache[key];
    if (cached != null) return cached;

    try {
      final path =
          '/route/v1/driving/${from.longitude},${from.latitude};${to.longitude},${to.latitude}';
      final uri = Uri.https(_host, path, const {
        'overview': 'full',
        'geometries': 'geojson',
      });

      final response = await _client.get(uri).timeout(_timeout);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final routes = decoded['routes'];
          if (routes is List && routes.isNotEmpty) {
            final first = routes.first as Map<String, dynamic>;
            final distanceMeters = (first['distance'] as num?)?.toDouble();
            final durationSeconds = (first['duration'] as num?)?.toDouble();
            final geometry = first['geometry'] as Map<String, dynamic>?;
            final rawCoords = geometry?['coordinates'];

            if (distanceMeters != null &&
                durationSeconds != null &&
                rawCoords is List &&
                rawCoords.length >= 2) {
              final points = <LatLng>[];
              for (final coord in rawCoords) {
                if (coord is List && coord.length >= 2) {
                  final lon = (coord[0] as num).toDouble();
                  final lat = (coord[1] as num).toDouble();
                  points.add(LatLng(lat, lon));
                }
              }
              if (points.length >= 2) {
                final km = (distanceMeters / 1000.0).clamp(0.2, 500.0);
                final mins = (durationSeconds / 60.0).round().clamp(1, 300);
                final estimate = RouteEstimate(
                  points: List<LatLng>.unmodifiable(points),
                  distanceKm: km,
                  durationMinutes: mins,
                );
                _cache[key] = estimate;
                return estimate;
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint('[RoutingService] OSRM route failed, using fallback: $e');
    }

    final fallback = _buildFallback(from, to);
    _cache[key] = fallback;
    return fallback;
  }

  RouteEstimate _buildFallback(LatLng from, LatLng to) {
    final meters = _haversine.as(LengthUnit.Meter, from, to);
    // Multiply straight-line distance by 1.25 to approximate Vientiane road distance.
    final km = ((meters / 1000.0) * 1.25).clamp(0.5, 500.0);
    // Assume ~28 km/h average city speed.
    final mins = ((km / 28.0) * 60.0).round().clamp(2, 300);
    return RouteEstimate(
      points: List<LatLng>.unmodifiable([from, to]),
      distanceKm: km,
      durationMinutes: mins,
      isFallback: true,
    );
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
