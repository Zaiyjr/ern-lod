import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/services/geocoding_service.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../account/data/repositories/in_memory_account_repository.dart';
import '../../../account/domain/entities/account_settings.dart';
import '../../../account/presentation/bloc/account_bloc.dart';
import 'map_pin_picker_page.dart';

/// Complete pickup + destination selection returned to [HomePage].
@immutable
class RouteSelectionResult {
  const RouteSelectionResult({
    required this.pickup,
    required this.pickupPoint,
    required this.destination,
    required this.destinationPoint,
  });

  final String pickup;
  final LatLng pickupPoint;
  final String destination;
  final LatLng destinationPoint;
}

enum _ActiveSearchField { pickup, destination }

/// Curated Vientiane landmarks for instant zero-latency search and browsing.
const List<PlaceSearchResult> kVientianeLandmarks = [
  PlaceSearchResult(
    title: 'Wattay International Airport',
    subtitle: 'Sikhotthabong, Vientiane',
    point: LatLng(17.9883, 102.5633),
  ),
  PlaceSearchResult(
    title: 'Patuxai Monument',
    subtitle: 'Lane Xang Ave, Vientiane',
    point: LatLng(17.9706, 102.6186),
  ),
  PlaceSearchResult(
    title: 'Pha That Luang',
    subtitle: 'That Luang, Xaysettha',
    point: LatLng(17.9765, 102.6365),
  ),
  PlaceSearchResult(
    title: 'Talat Sao Morning Market',
    subtitle: 'Lane Xang Ave, Chanthabouly',
    point: LatLng(17.9654, 102.6143),
  ),
  PlaceSearchResult(
    title: 'Vientiane Center',
    subtitle: 'Khouvieng Rd, Vientiane',
    point: LatLng(17.9639, 102.6161),
  ),
  PlaceSearchResult(
    title: 'Mekong Riverside Park',
    subtitle: 'Fa Ngum Rd, Chanthabouly',
    point: LatLng(17.9602, 102.6064),
  ),
  PlaceSearchResult(
    title: 'Lao-ITECC',
    subtitle: 'Kamphengmeuang Rd, Xaysettha',
    point: LatLng(17.9577, 102.6416),
  ),
];

/// Native iOS destination & pickup search page pushed via `CupertinoPageRoute`.
///
/// Supports editing both Pickup and Destination, live OpenStreetMap Nominatim
/// search in Laos (`countrycodes=la`), curated Vientiane landmarks, synced
/// Saved Places from [AccountBloc], in-session recent places, and "Choose on
/// map" ([MapPinPickerPage]).
class DestinationSearchPage extends StatefulWidget {
  const DestinationSearchPage({
    super.key,
    required this.initialPickup,
    required this.initialPickupPoint,
    this.initialDestination,
    this.initialDestinationPoint,
    this.currentGpsAddress,
    this.currentGpsPoint,
    this.geocodingService,
  });

  final String initialPickup;
  final LatLng initialPickupPoint;
  final String? initialDestination;
  final LatLng? initialDestinationPoint;
  final String? currentGpsAddress;
  final LatLng? currentGpsPoint;
  final GeocodingService? geocodingService;

  @override
  State<DestinationSearchPage> createState() => _DestinationSearchPageState();
}

class _DestinationSearchPageState extends State<DestinationSearchPage> {
  static final List<PlaceSearchResult> _recentPlaces = [];

  late final GeocodingService _geocoder;
  late final bool _ownsGeocoder;

  late final TextEditingController _pickupController;
  late final TextEditingController _destinationController;
  final FocusNode _pickupFocus = FocusNode();
  final FocusNode _destinationFocus = FocusNode();

  late LatLng _pickupPoint;
  LatLng? _destinationPoint;
  _ActiveSearchField _activeField = _ActiveSearchField.destination;

  List<PlaceSearchResult> _remoteResults = const [];
  bool _searchingRemote = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _ownsGeocoder = widget.geocodingService == null;
    _geocoder = widget.geocodingService ?? GeocodingService();

    _pickupController = TextEditingController(text: widget.initialPickup);
    _destinationController =
        TextEditingController(text: widget.initialDestination ?? '');
    _pickupPoint = widget.initialPickupPoint;
    _destinationPoint = widget.initialDestinationPoint;

    _pickupFocus.addListener(() {
      if (_pickupFocus.hasFocus && _activeField != _ActiveSearchField.pickup) {
        setState(() {
          _activeField = _ActiveSearchField.pickup;
          _remoteResults = const [];
        });
      }
    });
    _destinationFocus.addListener(() {
      if (_destinationFocus.hasFocus &&
          _activeField != _ActiveSearchField.destination) {
        setState(() {
          _activeField = _ActiveSearchField.destination;
          _remoteResults = const [];
        });
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _destinationFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _pickupController.dispose();
    _destinationController.dispose();
    _pickupFocus.dispose();
    _destinationFocus.dispose();
    if (_ownsGeocoder) {
      _geocoder.dispose();
    }
    super.dispose();
  }

  String get _activeQuery => (_activeField == _ActiveSearchField.pickup
          ? _pickupController.text
          : _destinationController.text)
      .trim();

  void _onQueryChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      setState(() {
        _remoteResults = const [];
        _searchingRemote = false;
      });
      return;
    }

    setState(() => _searchingRemote = true);
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      final results = await _geocoder.searchPlaces(trimmed);
      if (!mounted) return;
      if (_activeQuery.toLowerCase() != trimmed.toLowerCase()) return;
      setState(() {
        _remoteResults = results;
        _searchingRemote = false;
      });
    });
  }

  LatLng _pointForSavedPlace(SavedPlace place) {
    final base = widget.currentGpsPoint ?? LocationService.defaultFallback;
    if (place.id == 'home') {
      return LatLng(base.latitude + 0.0035, base.longitude + 0.0030);
    }
    if (place.id == 'work') {
      return LatLng(base.latitude - 0.0032, base.longitude - 0.0028);
    }
    return LatLng(base.latitude + 0.0042, base.longitude - 0.0032);
  }

  void _applySelection(PlaceSearchResult selected) {
    if (_activeField == _ActiveSearchField.pickup) {
      setState(() {
        _pickupController.text = selected.title;
        _pickupPoint = selected.point;
        _remoteResults = const [];
        _activeField = _ActiveSearchField.destination;
      });
      if (_destinationPoint != null &&
          _destinationController.text.trim().isNotEmpty) {
        _finishWithDestination(
          _destinationController.text.trim(),
          _destinationPoint!,
        );
      } else {
        _destinationFocus.requestFocus();
      }
      return;
    }

    _recordRecent(selected);
    _finishWithDestination(selected.title, selected.point);
  }

  void _recordRecent(PlaceSearchResult place) {
    _recentPlaces.removeWhere(
      (p) => p.title.toLowerCase() == place.title.toLowerCase(),
    );
    _recentPlaces.insert(0, place);
    if (_recentPlaces.length > 4) {
      _recentPlaces.removeLast();
    }
  }

  void _finishWithDestination(String destinationLabel, LatLng destPoint) {
    final pickupLabel = _pickupController.text.trim().isNotEmpty
        ? _pickupController.text.trim()
        : widget.initialPickup;
    Navigator.of(context).pop(
      RouteSelectionResult(
        pickup: pickupLabel,
        pickupPoint: _pickupPoint,
        destination: destinationLabel,
        destinationPoint: destPoint,
      ),
    );
  }

  Future<void> _openMapPicker() async {
    final isPickup = _activeField == _ActiveSearchField.pickup;
    final startCenter = isPickup
        ? _pickupPoint
        : (_destinationPoint ?? _pickupPoint);
    final startAddress = isPickup
        ? _pickupController.text.trim()
        : _destinationController.text.trim();

    final picked = await Navigator.of(context).push<PickedLocationResult>(
      CupertinoPageRoute<PickedLocationResult>(
        builder: (_) => MapPinPickerPage(
          mode: isPickup ? PinTargetMode.pickup : PinTargetMode.destination,
          initialCenter: startCenter,
          initialAddress: startAddress.isEmpty ? null : startAddress,
          geocodingService: widget.geocodingService,
        ),
      ),
    );
    if (picked == null || !mounted) return;

    _applySelection(
      PlaceSearchResult(
        title: picked.label,
        subtitle: 'Pinned on map',
        point: picked.point,
      ),
    );
  }

  void _useCurrentGpsForPickup() {
    final gpsPoint = widget.currentGpsPoint ?? widget.initialPickupPoint;
    final gpsLabel = (widget.currentGpsAddress?.trim().isNotEmpty ?? false)
        ? widget.currentGpsAddress!.trim()
        : 'Current location';
    _applySelection(
      PlaceSearchResult(
        title: gpsLabel,
        subtitle: 'Live GPS position',
        point: gpsPoint,
      ),
    );
  }

  List<PlaceSearchResult> _filterLocalCandidates(
    String query,
    List<SavedPlace> savedPlaces,
  ) {
    final q = query.toLowerCase();
    final savedAsResults = savedPlaces.map(
      (s) => PlaceSearchResult(
        title: s.address,
        subtitle: '${s.label} · ${s.etaMinutes} min',
        point: _pointForSavedPlace(s),
      ),
    );

    final pool = <PlaceSearchResult>[
      ...savedAsResults,
      ...kVientianeLandmarks,
    ];
    final seen = <String>{};
    final matches = <PlaceSearchResult>[];
    for (final item in pool) {
      final key = item.title.toLowerCase();
      if (seen.contains(key)) continue;
      if (item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q)) {
        seen.add(key);
        matches.add(item);
      }
    }
    return matches;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);
    final savedPlaces = AccountBloc.watchData(context)?.savedPlaces ??
        InMemoryAccountRepository.defaultData.savedPlaces;
    final query = _activeQuery;
    final isTyping = query.isNotEmpty &&
        !(_activeField == _ActiveSearchField.pickup &&
            query == widget.initialPickup);

    final localMatches =
        isTyping ? _filterLocalCandidates(query, savedPlaces) : const <PlaceSearchResult>[];
    final combinedMatches = <PlaceSearchResult>[
      ...localMatches,
      for (final remote in _remoteResults)
        if (!localMatches.any(
          (l) => l.title.toLowerCase() == remote.title.toLowerCase(),
        ))
          remote,
    ];

    return CupertinoPageScaffold(
      backgroundColor: colors.base,
      navigationBar: CupertinoNavigationBar(
        previousPageTitle: strings.navHome,
        middle: Text(
          _activeField == _ActiveSearchField.pickup
              ? strings.setPickupTitle
              : strings.planYourRide,
          style: TextStyle(color: colors.textPrimary),
        ),
        backgroundColor: colors.surface.withValues(alpha: 0.92),
        border: Border(bottom: BorderSide(color: colors.line, width: 0.5)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // 1. Dual Pickup + Destination input card
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.line, width: 0.5),
                ),
                child: Column(
                  children: [
                    _RouteInputRow(
                      fieldKey: const Key('search_pickup_field'),
                      controller: _pickupController,
                      focusNode: _pickupFocus,
                      dotColor: colors.success,
                      placeholder: strings.pickupPlaceholder,
                      active: _activeField == _ActiveSearchField.pickup,
                      onChanged: _onQueryChanged,
                      onTap: () => setState(
                        () => _activeField = _ActiveSearchField.pickup,
                      ),
                      onClear: () {
                        _pickupController.clear();
                        _onQueryChanged('');
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 38),
                      child: Container(height: 0.5, color: colors.line),
                    ),
                    _RouteInputRow(
                      fieldKey: const Key('search_destination_field'),
                      controller: _destinationController,
                      focusNode: _destinationFocus,
                      dotColor: colors.brand,
                      placeholder: strings.whereTo,
                      active: _activeField == _ActiveSearchField.destination,
                      onChanged: _onQueryChanged,
                      onTap: () => setState(
                        () => _activeField = _ActiveSearchField.destination,
                      ),
                      onClear: () {
                        _destinationController.clear();
                        _onQueryChanged('');
                      },
                    ),
                  ],
                ),
              ),
            ),

            // 2. Results & quick-pick list
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.xl,
                ),
                children: [
                  // Quick map / GPS actions
                  Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.line, width: 0.5),
                    ),
                    child: Column(
                      children: [
                        _ActionPlaceTile(
                          tileKey: const Key('choose_on_map_button'),
                          icon: LucideIcons.mapPin,
                          iconColor: _activeField == _ActiveSearchField.pickup
                              ? colors.success
                              : colors.brand,
                          title: strings.chooseOnMap,
                          subtitle: _activeField == _ActiveSearchField.pickup
                              ? 'Drag map to pin your pickup spot'
                              : 'Drag map to pin your destination',
                          onTap: _openMapPicker,
                        ),
                        if (_activeField == _ActiveSearchField.pickup) ...[
                          Padding(
                            padding: const EdgeInsets.only(left: 48),
                            child: Container(height: 0.5, color: colors.line),
                          ),
                          _ActionPlaceTile(
                            icon: LucideIcons.locateFixed,
                            iconColor: colors.textPrimary,
                            title: strings.useCurrentLocation,
                            subtitle: widget.currentGpsAddress ??
                                'Live GPS position',
                            onTap: _useCurrentGpsForPickup,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  if (isTyping) ...[
                    Row(
                      children: [
                        _SectionCaption(label: 'SEARCH RESULTS'),
                        if (_searchingRemote) ...[
                          const SizedBox(width: 8),
                          const CupertinoActivityIndicator(radius: 7),
                        ],
                      ],
                    ),
                    if (combinedMatches.isEmpty && !_searchingRemote)
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.line, width: 0.5),
                        ),
                        child: Text(
                          'No matching places found in Laos. Try "Choose on map" above.',
                          style: TextStyle(
                            fontSize: 14,
                            color: colors.textSecondary,
                          ),
                        ),
                      )
                    else if (combinedMatches.isNotEmpty)
                      _PlacesGroupCard(
                        children: [
                          for (var i = 0; i < combinedMatches.length; i++) ...[
                            _ActionPlaceTile(
                              icon: LucideIcons.mapPin,
                              iconColor: colors.textPrimary,
                              title: combinedMatches[i].title,
                              subtitle: combinedMatches[i].subtitle,
                              onTap: () => _applySelection(combinedMatches[i]),
                            ),
                            if (i < combinedMatches.length - 1)
                              _tileDivider(colors),
                          ],
                        ],
                      ),
                  ] else ...[
                    // Saved places section
                    if (savedPlaces.isNotEmpty) ...[
                      _SectionCaption(label: strings.savedPlacesSection),
                      _PlacesGroupCard(
                        children: [
                          for (var i = 0; i < savedPlaces.length; i++) ...[
                            _ActionPlaceTile(
                              icon: savedPlaces[i].id == 'home'
                                  ? LucideIcons.house
                                  : savedPlaces[i].id == 'work'
                                      ? LucideIcons.briefcase
                                      : LucideIcons.bookmark,
                              iconColor: colors.textPrimary,
                              title: savedPlaces[i].label,
                              subtitle:
                                  '${savedPlaces[i].address} · ${savedPlaces[i].etaMinutes} min',
                              onTap: () => _applySelection(
                                PlaceSearchResult(
                                  title: savedPlaces[i].address,
                                  subtitle: savedPlaces[i].label,
                                  point: _pointForSavedPlace(savedPlaces[i]),
                                ),
                              ),
                            ),
                            if (i < savedPlaces.length - 1)
                              _tileDivider(colors),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],

                    // Recent places section
                    if (_recentPlaces.isNotEmpty) ...[
                      _SectionCaption(label: strings.recentSearches),
                      _PlacesGroupCard(
                        children: [
                          for (var i = 0; i < _recentPlaces.length; i++) ...[
                            _ActionPlaceTile(
                              icon: LucideIcons.clock,
                              iconColor: colors.textSecondary,
                              title: _recentPlaces[i].title,
                              subtitle: _recentPlaces[i].subtitle,
                              onTap: () => _applySelection(_recentPlaces[i]),
                            ),
                            if (i < _recentPlaces.length - 1)
                              _tileDivider(colors),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],

                    // Curated popular Vientiane landmarks
                    _SectionCaption(label: strings.popularInVientiane),
                    _PlacesGroupCard(
                      children: [
                        for (var i = 0;
                            i < kVientianeLandmarks.length;
                            i++) ...[
                          _ActionPlaceTile(
                            icon: LucideIcons.mapPin,
                            iconColor: colors.textPrimary,
                            title: kVientianeLandmarks[i].title,
                            subtitle: kVientianeLandmarks[i].subtitle,
                            onTap: () =>
                                _applySelection(kVientianeLandmarks[i]),
                          ),
                          if (i < kVientianeLandmarks.length - 1)
                            _tileDivider(colors),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tileDivider(AppColorPalette colors) {
    return Padding(
      padding: const EdgeInsets.only(left: 48),
      child: Container(height: 0.5, color: colors.line),
    );
  }
}

class _RouteInputRow extends StatelessWidget {
  const _RouteInputRow({
    required this.fieldKey,
    required this.controller,
    required this.focusNode,
    required this.dotColor,
    required this.placeholder,
    required this.active,
    required this.onChanged,
    required this.onTap,
    required this.onClear,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final FocusNode focusNode;
  final Color dotColor;
  final String placeholder;
  final bool active;
  final ValueChanged<String> onChanged;
  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dotColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: CupertinoTextField(
              key: fieldKey,
              controller: controller,
              focusNode: focusNode,
              onTap: onTap,
              onChanged: onChanged,
              placeholder: placeholder,
              placeholderStyle: TextStyle(
                color: colors.textMuted,
                fontSize: 16,
              ),
              style: TextStyle(
                color: colors.textPrimary,
                fontSize: 16,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              ),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: null,
            ),
          ),
          if (controller.text.isNotEmpty && active)
            CupertinoButton(
              padding: const EdgeInsets.all(4),
              minimumSize: const Size(32, 32),
              onPressed: onClear,
              child: Icon(
                LucideIcons.circleX,
                size: 16,
                color: colors.textMuted,
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionCaption extends StatelessWidget {
  const _SectionCaption({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.xs,
        bottom: AppSpacing.sm - 2,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
          color: colors.textSecondary,
        ),
      ),
    );
  }
}

class _PlacesGroupCard extends StatelessWidget {
  const _PlacesGroupCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.line, width: 0.5),
      ),
      child: Column(children: children),
    );
  }
}

class _ActionPlaceTile extends StatelessWidget {
  const _ActionPlaceTile({
    this.tileKey,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Key? tileKey;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return CupertinoButton(
      key: tileKey,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      minimumSize: const Size(AppTouchTarget.min, 56),
      onPressed: onTap,
      child: Row(
        children: [
          Icon(icon, size: 19, color: iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            LucideIcons.chevronRight,
            size: 16,
            color: colors.textMuted,
          ),
        ],
      ),
    );
  }
}
