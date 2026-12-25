import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors, Theme;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/services/geocoding_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_glass.dart';
import '../../../../core/theme/app_tokens.dart';

enum PinTargetMode { pickup, destination }

/// Result returned when the rider confirms a point on [MapPinPickerPage].
@immutable
class PickedLocationResult {
  const PickedLocationResult({
    required this.label,
    required this.point,
  });

  final String label;
  final LatLng point;
}

/// Grab / Bolt-style fixed-center-pin map picker: the pin stays locked at the
/// center of the screen while the rider pans/zooms the map, resolving the
/// street name in real time in the bottom sheet.
class MapPinPickerPage extends StatefulWidget {
  const MapPinPickerPage({
    super.key,
    required this.mode,
    required this.initialCenter,
    this.initialAddress,
    this.geocodingService,
  });

  final PinTargetMode mode;
  final LatLng initialCenter;
  final String? initialAddress;
  final GeocodingService? geocodingService;

  @override
  State<MapPinPickerPage> createState() => _MapPinPickerPageState();
}

class _MapPinPickerPageState extends State<MapPinPickerPage> {
  final MapController _mapController = MapController();
  late final GeocodingService _geocoder;
  late final bool _ownsGeocoder;

  late LatLng _center;
  late String _resolvedAddress;
  bool _resolving = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _ownsGeocoder = widget.geocodingService == null;
    _geocoder = widget.geocodingService ?? GeocodingService();
    _center = widget.initialCenter;
    _resolvedAddress = (widget.initialAddress?.trim().isNotEmpty ?? false)
        ? widget.initialAddress!.trim()
        : _fallbackLabel(_center);

    if (widget.initialAddress == null || widget.initialAddress!.trim().isEmpty) {
      _scheduleReverseGeocode(_center);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _mapController.dispose();
    if (_ownsGeocoder) {
      _geocoder.dispose();
    }
    super.dispose();
  }

  static String _fallbackLabel(LatLng pt) =>
      '${pt.latitude.toStringAsFixed(4)}, ${pt.longitude.toStringAsFixed(4)}';

  void _onMapMoved(LatLng nextCenter, bool hasGesture) {
    _center = nextCenter;
    if (!hasGesture) return;
    _scheduleReverseGeocode(nextCenter);
  }

  void _scheduleReverseGeocode(LatLng target) {
    _debounce?.cancel();
    setState(() => _resolving = true);
    _debounce = Timer(const Duration(milliseconds: 340), () async {
      final address = await _geocoder.reverseGeocodeShort(target, zoom: 18);
      if (!mounted) return;
      setState(() {
        _resolvedAddress = (address != null && address.trim().isNotEmpty)
            ? address.trim()
            : _fallbackLabel(target);
        _resolving = false;
      });
    });
  }

  void _recenterToInitial() {
    _mapController.move(widget.initialCenter, 16.0);
    _center = widget.initialCenter;
    _scheduleReverseGeocode(widget.initialCenter);
  }

  void _confirm() {
    Navigator.of(context).pop(
      PickedLocationResult(
        label: _resolvedAddress,
        point: _center,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPickup = widget.mode == PinTargetMode.pickup;
    final pinColor = isPickup ? colors.success : colors.brand;
    final navTitle = isPickup ? 'Set pickup on map' : 'Set destination on map';
    final eyebrow = isPickup ? 'PICKUP LOCATION' : 'DESTINATION';
    final ctaLabel = isPickup ? 'Confirm pickup' : 'Confirm destination';

    final tileUrl = isDark
        ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}@2x.png'
        : 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}@2x.png';

    return CupertinoPageScaffold(
      backgroundColor: colors.base,
      navigationBar: CupertinoNavigationBar(
        previousPageTitle: 'Search',
        middle: Text(
          navTitle,
          style: TextStyle(color: colors.textPrimary),
        ),
        backgroundColor: colors.surface.withValues(alpha: 0.90),
        border: Border(bottom: BorderSide(color: colors.line, width: 0.5)),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Pan/zoom map
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.initialCenter,
              initialZoom: 16.0,
              minZoom: 4,
              maxZoom: 19,
              onPositionChanged: (camera, hasGesture) =>
                  _onMapMoved(camera.center, hasGesture),
            ),
            children: [
              TileLayer(
                urlTemplate: tileUrl,
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.gogodriving.app',
              ),
            ],
          ),

          // 2. Fixed center pin hovering above exact map center
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 38),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: pinColor,
                        border: Border.all(color: Colors.white, width: 2.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        LucideIcons.mapPin,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    Container(
                      width: 2.5,
                      height: 10,
                      color: pinColor,
                    ),
                    Container(
                      width: 7,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 3. Recenter control
          Positioned(
            right: 16,
            bottom: 204,
            child: GlassSurface(
              tier: GlassTier.thin,
              borderRadius: BorderRadius.circular(16),
              showShadow: true,
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: const Size(44, 44),
                onPressed: _recenterToInitial,
                child: Icon(
                  LucideIcons.locateFixed,
                  size: 19,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ),

          // 4. Bottom street readout + Confirm CTA
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                border: Border.all(color: colors.line, width: 0.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: isDark ? 0.36 : 0.08,
                    ),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        eyebrow,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: pinColor,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _resolving
                                  ? 'Locating street…'
                                  : _resolvedAddress,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          if (_resolving)
                            const Padding(
                              padding: EdgeInsets.only(left: 8),
                              child: CupertinoActivityIndicator(radius: 9),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        height: AppTouchTarget.primaryCta,
                        child: CupertinoButton(
                          key: const Key('confirm_map_pin_button'),
                          padding: EdgeInsets.zero,
                          color: colors.brand,
                          disabledColor: colors.brand.withAlpha(90),
                          borderRadius:
                              BorderRadius.circular(AppRadius.button),
                          onPressed: _resolving ? null : _confirm,
                          child: Text(
                            ctaLabel,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
