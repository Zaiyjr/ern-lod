import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';

import 'package:ride_booking/core/services/routing_service.dart';
import 'package:ride_booking/features/ride/domain/entities/ride_category.dart';

void main() {
  const patuxai = LatLng(17.9706, 102.6186);
  const wattay = LatLng(17.9883, 102.5633);

  test('parses OSRM GeoJSON route geometry, distance, and duration', () async {
    var calls = 0;
    final client = MockClient((request) async {
      calls++;
      expect(request.url.host, 'router.project-osrm.org');
      expect(request.url.queryParameters['geometries'], 'geojson');
      return http.Response(
        jsonEncode({
          'code': 'Ok',
          'routes': [
            {
              'distance': 6420.0,
              'duration': 840.0,
              'geometry': {
                'type': 'LineString',
                'coordinates': [
                  [102.6186, 17.9706],
                  [102.5900, 17.9800],
                  [102.5633, 17.9883],
                ],
              },
            },
          ],
        }),
        200,
      );
    });

    final service = RoutingService(client: client);
    final result = await service.calculateRoute(patuxai, wattay);

    expect(result.isFallback, isFalse);
    expect(result.points, hasLength(3));
    expect(result.distanceKm, closeTo(6.42, 0.01));
    expect(result.durationMinutes, 14);
    expect(result.summaryLabel, '6.4 km · 14 min');

    // Second call hits cache
    final cached = await service.calculateRoute(patuxai, wattay);
    expect(cached, equals(result));
    expect(calls, 1);
  });

  test('falls back to haversine distance when OSRM fails', () async {
    final client = MockClient((_) async => http.Response('error', 503));
    final service = RoutingService(client: client);

    final result = await service.calculateRoute(patuxai, wattay);
    expect(result.isFallback, isTrue);
    expect(result.points, [patuxai, wattay]);
    expect(result.distanceKm, greaterThan(5.0));
    expect(result.durationMinutes, greaterThan(5));
  });

  test('RideCategory.fareForDistance scales beyond 2 km and rounds to 1,000 kip',
      () {
    expect(RideCategory.standard.fareForDistance(null), 45000);
    expect(RideCategory.standard.fareForDistance(1.5), 45000);
    expect(RideCategory.standard.fareForDistance(6.0), 77000);
    expect(RideCategory.xl.fareForDistance(5.0), 114000);
    expect(RideCategory.share.fareForDistance(4.0), 38000);
  });
}
