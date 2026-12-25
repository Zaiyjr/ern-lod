import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import 'package:ride_booking/core/services/geocoding_service.dart';
import 'package:ride_booking/features/ride/presentation/pages/destination_search_page.dart';

class _StubSearchClient extends http.BaseClient {
  _StubSearchClient(this.responseBody);

  final Object responseBody;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final bytes = utf8.encode(jsonEncode(responseBody));
    return http.StreamedResponse(
      Stream.value(bytes),
      200,
      contentLength: bytes.length,
      headers: const {'content-type': 'application/json'},
    );
  }
}

void main() {
  testWidgets(
      'renders dual Pickup & Destination fields, Saved Places, and Vientiane landmarks',
      (tester) async {
    final geocoder = GeocodingService(client: _StubSearchClient(const []));

    await tester.pumpWidget(
      MaterialApp(
        home: DestinationSearchPage(
          initialPickup: 'Patuxai Blvd',
          initialPickupPoint: const LatLng(17.9706, 102.6186),
          geocodingService: geocoder,
        ),
      ),
    );

    expect(find.byKey(const Key('search_pickup_field')), findsOneWidget);
    expect(find.byKey(const Key('search_destination_field')), findsOneWidget);
    expect(find.text('Choose on map'), findsOneWidget);
    expect(find.text('SAVED PLACES'), findsOneWidget);
    expect(find.text('POPULAR IN VIENTIANE'), findsOneWidget);
    expect(find.text('Wattay International Airport'), findsOneWidget);
  });

  testWidgets('merges live Nominatim search results when typing query',
      (tester) async {
    final geocoder = GeocodingService(
      client: _StubSearchClient([
        {
          'name': 'National University of Laos',
          'display_name':
              'National University of Laos, Dongdok, Xaythany, Vientiane, Laos',
          'lat': '18.0378',
          'lon': '102.6322',
          'address': {
            'road': 'Dongdok Rd',
            'suburb': 'Xaythany',
            'city': 'Vientiane',
          },
        },
      ]),
    );

    RouteSelectionResult? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              picked = await Navigator.of(context).push<RouteSelectionResult>(
                CupertinoPageRoute(
                  builder: (_) => DestinationSearchPage(
                    initialPickup: 'Patuxai Blvd',
                    initialPickupPoint: const LatLng(17.9706, 102.6186),
                    geocodingService: geocoder,
                  ),
                ),
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('search_destination_field')),
      'Dongdok',
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('National University of Laos'), findsOneWidget);
    await tester.tap(find.text('National University of Laos'));
    await tester.pumpAndSettle();

    expect(picked, isNotNull);
    expect(picked!.pickup, 'Patuxai Blvd');
    expect(picked!.destination, 'National University of Laos');
  });

  testWidgets('allows editing Pickup first and then selecting Destination',
      (tester) async {
    final geocoder = GeocodingService(client: _StubSearchClient(const []));
    RouteSelectionResult? picked;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              picked = await Navigator.of(context).push<RouteSelectionResult>(
                CupertinoPageRoute(
                  builder: (_) => DestinationSearchPage(
                    initialPickup: 'Patuxai Blvd',
                    initialPickupPoint: const LatLng(17.9706, 102.6186),
                    geocodingService: geocoder,
                  ),
                ),
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    // Tap Pickup field and pick Pha That Luang as custom pickup
    await tester.tap(find.byKey(const Key('search_pickup_field')));
    await tester.pump();
    await tester.drag(find.byType(ListView), const Offset(0, -240));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pha That Luang'));
    await tester.pump();

    // Focus automatically moves to Destination; now pick Wattay Airport
    await tester.drag(find.byType(ListView), const Offset(0, 240));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wattay International Airport'));
    await tester.pumpAndSettle();

    expect(picked, isNotNull);
    expect(picked!.pickup, 'Pha That Luang');
    expect(picked!.destination, 'Wattay International Airport');
  });

  testWidgets('Choose on map confirms pinned destination', (tester) async {
    final geocoder = GeocodingService(
      client: _StubSearchClient({
        'display_name': 'Setthathirath Rd, Chanthabouly, Vientiane',
        'address': {
          'road': 'Setthathirath Rd',
          'city': 'Vientiane',
        },
      }),
    );
    RouteSelectionResult? picked;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              picked = await Navigator.of(context).push<RouteSelectionResult>(
                CupertinoPageRoute(
                  builder: (_) => DestinationSearchPage(
                    initialPickup: 'Patuxai Blvd',
                    initialPickupPoint: const LatLng(17.9706, 102.6186),
                    geocodingService: geocoder,
                  ),
                ),
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('choose_on_map_button')));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();

    expect(find.text('Set destination on map'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm_map_pin_button')));
    await tester.pumpAndSettle();

    expect(picked, isNotNull);
    expect(picked!.destination, 'Setthathirath Rd, Vientiane');
  });
}
