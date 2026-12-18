import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_expandable_fab/flutter_expandable_fab.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:latlong2/latlong.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/providers.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/core/weather/time_index_helper.dart';
import 'package:rain/core/widgets/city_search_field.dart';
import 'package:rain/core/widgets/map_tiles.dart';
import 'package:rain/features/cities/presentation/view/place_info.dart';
import 'package:rain/features/cities/presentation/widgets/place_action.dart';
import 'package:rain/features/cities/presentation/widgets/weather_card_tile.dart';
import 'package:rain/data/models/librewxr_weather_maps.dart';
import 'package:rain/features/map/application/radar_overlay_notifier.dart';
import 'package:rain/features/map/presentation/widgets/radar_alert_sheet.dart';
import 'package:rain/features/map/presentation/widgets/radar_frame_scrubber.dart';
import 'package:rain/features/map/presentation/widgets/radar_layers_sheet.dart';
import 'package:rain/core/weather/status_data.dart';
import 'package:rain/core/utils/navigation_helper.dart';
import 'package:rain/core/utils/show_snack_bar.dart';
import 'package:rain/domain/entities/entities.dart';
import 'package:rain/i18n/tr.dart';

/// Interactive map showing the main location and saved city markers.
class MapPage extends ConsumerStatefulWidget {
  const MapPage({super.key});

  @override
  ConsumerState<MapPage> createState() => _MapPageState();
}

class _MapPageState extends ConsumerState<MapPage>
    with TickerProviderStateMixin {
  late final AnimatedMapController _animatedMapController =
      AnimatedMapController(vsync: this);

  late final Future<({CacheStore map, CacheStore radar})> _cacheStoresFuture =
      _openMapCaches();

  final GlobalKey<ExpandableFabState> _fabKey = GlobalKey<ExpandableFabState>();
  final LayerHitNotifier<LibreWxrAlertFeature> _alertHitNotifier =
      ValueNotifier(null);

  SavedPlace? _selectedSavedPlace;
  bool _isCardVisible = false;
  late final AnimationController _animationController;
  late final CurvedAnimation _cardCurve;
  late final Animation<Offset> _offsetAnimation;
  late final Animation<double> _fabClearanceAnimation;
  static const _useTransformerId = 'useTransformerId';
  static const _cardFabClearance = 128.0;
  static const _scrubberFabClearance = 100.0;

  final _focusNode = FocusNode();
  late final TextEditingController _controllerSearch = TextEditingController();

  WeatherForecast? _cachedMainWeather;
  GeoPlace? _cachedMainLocation;
  SavedPlace? _cachedMainMarkerCard;

  SavedPlace _mainMarkerCard(
    WeatherForecast mainWeather,
    GeoPlace mainLocation,
  ) {
    if (identical(_cachedMainWeather, mainWeather) &&
        identical(_cachedMainLocation, mainLocation) &&
        _cachedMainMarkerCard != null) {
      return _cachedMainMarkerCard!;
    }
    _cachedMainWeather = mainWeather;
    _cachedMainLocation = mainLocation;
    return _cachedMainMarkerCard = SavedPlace.fromForecastAndPlace(
      mainWeather,
      mainLocation,
    );
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppConstants.animationDuration,
      vsync: this,
    );
    _cardCurve = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(_cardCurve);
    _fabClearanceAnimation = Tween<double>(
      begin: 0,
      end: _cardFabClearance,
    ).animate(_cardCurve);
  }

  @override
  void dispose() {
    _alertHitNotifier.dispose();
    _animatedMapController.dispose();
    _controllerSearch.dispose();
    _focusNode.dispose();
    _cardCurve.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _resetMapOrientation({LatLng? center, double? zoom}) =>
      _animatedMapController.animateTo(
        customId: _useTransformerId,
        dest: center,
        zoom: zoom,
        rotation: 0,
        duration: AppConstants.longAnimation,
        curve: Curves.easeInOut,
      );

  void _onMarkerTap(SavedPlace weatherCard) {
    setState(() {
      _selectedSavedPlace = weatherCard;
      _isCardVisible = true;
    });
    _animationController.forward();
    if (_fabKey.currentState?.isOpen == true) {
      _fabKey.currentState?.toggle();
    }
  }

  Future<void> _openSelectedPlace() async {
    final place = _selectedSavedPlace;
    if (place == null) return;
    final id = place.id;
    await NavigationHelper.toDownToUp(
      context,
      () => id != null ? PlaceInfo(cardId: id) : PlaceInfo(card: place),
    );
    if (!mounted) return;
    if (id != null && ref.read(citiesNotifierProvider).cardById(id) == null) {
      _hideCard();
    }
  }

  void _hideCard() {
    _animationController.reverse().then((_) {
      if (!mounted) return;
      setState(() {
        _isCardVisible = false;
        _selectedSavedPlace = null;
      });
    });
    _focusNode.unfocus();
  }

  Widget _buildStyleMarkers(
    int weathercode,
    String time,
    String sunrise,
    String sunset,
    double temperature2M, {
    required StatusData statusData,
  }) {
    final statusWeather = ref.watch(statusWeatherProvider);
    return SizedBox(
      width: 100,
      height: 50,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                statusWeather.getImageNow(weathercode, time, sunrise, sunset),
                scale: 18,
              ),
              const SizedBox(width: 5),
              Text(
                statusData.getDegree(temperature2M),
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Marker _buildCardMarker(
    SavedPlace weatherCardList, {
    required StatusData statusData,
  }) {
    final clock = LocationClock.fromSavedPlace(
      weatherCardList,
      settingsClockSkewSeconds: statusData.settings.clockSkewSeconds,
    );
    final hourOfDay = TimeIndexHelper.getTime(weatherCardList.time!, clock);
    final dayOfNow = TimeIndexHelper.getDay(weatherCardList.timeDaily!, clock);

    return Marker(
      height: 50,
      width: 100,
      point: LatLng(weatherCardList.lat!, weatherCardList.lon!),
      child: GestureDetector(
        onTap: () => _onMarkerTap(weatherCardList),
        child: _buildStyleMarkers(
          weatherCardList.weathercode![hourOfDay],
          TimeIndexHelper.wallClockTimeString(clock),
          weatherCardList.sunrise![dayOfNow],
          weatherCardList.sunset![dayOfNow],
          weatherCardList.temperature2M![hourOfDay],
          statusData: statusData,
        ),
      ),
    );
  }

  static Future<({CacheStore map, CacheStore radar})> _openMapCaches() async {
    final map = await openMapTilesCacheStore();
    final radar = await openRadarTilesCacheStore();
    return (map: map, radar: radar);
  }

  Widget _buildMapTileLayer(CacheStore? cacheStore) =>
      buildRainMapTileLayer(cacheStore: cacheStore);

  int get _radarTileSize => AppConstants.libreWxrTileSizeForDpr(
    MediaQuery.devicePixelRatioOf(context),
  );

  Widget? _buildRadarTileLayer(CacheStore? cacheStore) {
    final radar = ref.watch(radarOverlayProvider);
    final frame = radar.selectedFrame;
    if (!radar.enabled || radar.host.isEmpty || frame == null) return null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final style = isDark ? 'light' : 'dark';
    return buildLibreWxrRadarTileLayer(
      host: radar.host,
      frame: frame,
      cacheStore: cacheStore,
      colorSchemeId: radar.colorSchemeId,
      tileSize: _radarTileSize,
      smooth: radar.smooth,
      snow: radar.snow,
      arrows: radar.showArrows ? style : null,
      cells: radar.showCells ? style : null,
      lightning: radar.showLightning
          ? AppConstants.libreWxrLightningTileStyle
          : null,
    );
  }

  Widget? _buildSatelliteTileLayer(CacheStore? cacheStore) {
    final radar = ref.watch(radarOverlayProvider);
    final frame = radar.selectedSatelliteFrame;
    if (!radar.showSatellite || radar.host.isEmpty || frame == null) {
      return null;
    }
    return buildLibreWxrSatelliteTileLayer(
      host: radar.host,
      frame: frame,
      cacheStore: cacheStore,
      tileSize: _radarTileSize,
    );
  }

  Widget? _buildCoverageTileLayer(CacheStore? cacheStore) {
    final radar = ref.watch(radarOverlayProvider);
    if (!radar.showCoverage) return null;
    final host = radar.host.isEmpty
        ? AppConstants.libreWxrDefaultTileHost
        : radar.host;
    return buildLibreWxrCoverageTileLayer(
      host: host,
      cacheStore: cacheStore,
      tileSize: _radarTileSize,
    );
  }

  Widget? _buildAlertsLayer() {
    final radar = ref.watch(radarOverlayProvider);
    if (!radar.showAlerts || radar.alerts.isEmpty) return null;
    final scheme = Theme.of(context).colorScheme;
    return PolygonLayer<LibreWxrAlertFeature>(
      hitNotifier: _alertHitNotifier,
      polygons: buildLibreWxrAlertPolygons(
        alerts: radar.alerts,
        fill: scheme.error.withValues(alpha: 0.22),
        border: scheme.error.withValues(alpha: 0.85),
      ),
    );
  }

  Widget? _buildPointMarkersLayer({
    required bool visible,
    required List<({double lat, double lon, VoidCallback onTap})> points,
    required Color fill,
    required Color border,
    double size = 18,
  }) {
    if (!visible || points.isEmpty) return null;
    return MarkerLayer(
      markers: [
        for (final point in points)
          Marker(
            point: LatLng(point.lat, point.lon),
            width: size,
            height: size,
            child: GestureDetector(
              onTap: point.onTap,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: fill,
                  shape: BoxShape.circle,
                  border: Border.all(color: border, width: size > 20 ? 1.5 : 1),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget? _buildLightningMarkersLayer() {
    final radar = ref.watch(radarOverlayProvider);
    final scheme = Theme.of(context).colorScheme;
    return _buildPointMarkersLayer(
      visible: radar.showLightning,
      points: [
        for (final strike in radar.lightning)
          (
            lat: strike.lat,
            lon: strike.lon,
            onTap: () => _showLightningTip(strike),
          ),
      ],
      fill: scheme.tertiary,
      border: scheme.onTertiary,
    );
  }

  Widget? _buildStormCellsMarkersLayer() {
    final radar = ref.watch(radarOverlayProvider);
    final scheme = Theme.of(context).colorScheme;
    return _buildPointMarkersLayer(
      visible: radar.showCells,
      points: [
        for (final cell in radar.stormCells)
          (lat: cell.lat, lon: cell.lon, onTap: () => _showStormCellTip(cell)),
      ],
      fill: scheme.secondary.withValues(alpha: 0.85),
      border: scheme.onSecondary,
      size: 22,
    );
  }

  void _showLightningTip(LibreWxrLightningStrike strike) {
    final parts = <String>[
      if (strike.energy != null)
        '${'radarLightningEnergy'.tr}: ${strike.energy!.toStringAsFixed(0)}',
      if (strike.satellite != null && strike.satellite!.isNotEmpty)
        strike.satellite!,
    ];
    showSnackBar(parts.isEmpty ? 'radarLightning'.tr : parts.join(' · '));
  }

  void _showStormCellTip(LibreWxrStormCell cell) {
    final parts = <String>[
      if (cell.maxDbz != null)
        '${'radarCellDbz'.tr}: ${cell.maxDbz!.toStringAsFixed(0)}',
      if (cell.motionSpeedKmh != null)
        '${'radarCellSpeed'.tr}: ${cell.motionSpeedKmh!.toStringAsFixed(0)} km/h',
      if (cell.region != null && cell.region!.isNotEmpty) cell.region!,
    ];
    showSnackBar(parts.isEmpty ? 'radarCells'.tr : parts.join(' · '));
  }

  void _onMapEvent(MapEvent event) {
    if (event is! MapEventMove &&
        event is! MapEventMoveEnd &&
        event is! MapEventFlingAnimationEnd &&
        event is! MapEventDoubleTapZoomEnd &&
        event is! MapEventScrollWheelZoom &&
        event is! MapEventRotateEnd) {
      return;
    }
    final radar = ref.read(radarOverlayProvider);
    if (!radar.showAlerts && !radar.showLightning && !radar.showCells) {
      return;
    }
    final bounds = _animatedMapController.mapController.camera.visibleBounds;
    ref
        .read(radarOverlayProvider.notifier)
        .scheduleViewportRefresh(
          west: bounds.west,
          south: bounds.south,
          east: bounds.east,
          north: bounds.north,
        );
  }

  void _onMapTap(TapPosition tapPosition, LatLng point) {
    final hit = _alertHitNotifier.value;
    final alert = hit?.hitValues.firstOrNull;
    if (alert != null) {
      RadarAlertSheet.show(context, alert);
      return;
    }
    _hideCard();
  }

  Widget _buildSavedPlace() {
    final place = _selectedSavedPlace;
    if (!_isCardVisible || place == null) return const SizedBox.shrink();
    return SlideTransition(
      position: _offsetAnimation,
      child: GestureDetector(
        onTap: _openSelectedPlace,
        child: WeatherCardTile(card: place),
      ),
    );
  }

  Widget _buildMapFab({required double lat, required double lon}) {
    final (:stackActive, :showScrubber) = ref.watch(
      radarOverlayProvider.select(
        (s) => (stackActive: !s.stackIdle, showScrubber: s.showScrubber),
      ),
    );
    return AnimatedBuilder(
      animation: _fabClearanceAnimation,
      builder: (context, _) {
        final clearance = ResponsiveUtils.isMobile(context)
            ? _fabClearanceAnimation.value
            : 0.0;
        final scrubberLift = showScrubber ? _scrubberFabClearance : 0.0;
        return ExpandableFab(
          key: _fabKey,
          pos: ExpandableFabPos.right,
          type: ExpandableFabType.up,
          distance: 70,
          margin: EdgeInsets.only(bottom: clearance + scrubberLift),
          openButtonBuilder: RotateFloatingActionButtonBuilder(
            child: const Icon(IconsaxPlusLinear.menu),
            fabSize: ExpandableFabSize.regular,
          ),
          closeButtonBuilder: DefaultFloatingActionButtonBuilder(
            child: const Icon(Icons.close),
            fabSize: ExpandableFabSize.regular,
          ),
          children: [
            FloatingActionButton(
              heroTag: null,
              tooltip: 'radar'.tr,
              backgroundColor: stackActive
                  ? Theme.of(context).colorScheme.primaryContainer
                  : null,
              child: Icon(
                IconsaxPlusLinear.radar_2,
                color: stackActive
                    ? Theme.of(context).colorScheme.onPrimaryContainer
                    : null,
              ),
              onPressed: () {
                _fabKey.currentState?.toggle();
                ref.read(radarOverlayProvider.notifier).toggle();
              },
            ),
            FloatingActionButton(
              heroTag: null,
              child: const Icon(IconsaxPlusLinear.home_2),
              onPressed: () => _resetMapOrientation(
                center: LatLng(lat, lon),
                zoom: AppConstants.mapDefaultZoom,
              ),
            ),
            FloatingActionButton(
              heroTag: null,
              child: const Icon(IconsaxPlusLinear.search_zoom_out_1),
              onPressed: () => _animatedMapController.animatedZoomOut(
                customId: _useTransformerId,
              ),
            ),
            FloatingActionButton(
              heroTag: null,
              child: const Icon(IconsaxPlusLinear.search_zoom_in),
              onPressed: () => _animatedMapController.animatedZoomIn(
                customId: _useTransformerId,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRadarScrubber({required double bottomInset}) {
    final radar = ref.watch(radarOverlayProvider);
    if (!radar.showScrubber) return const SizedBox.shrink();
    final satelliteMode = radar.usesSatelliteTimeline;
    final frames = satelliteMode ? radar.satelliteFrames : radar.frames;
    final selectedIndex = satelliteMode
        ? radar.selectedSatelliteIndex
        : radar.selectedIndex;
    final inset = ResponsiveUtils.getResponsivePadding(context);
    return AnimatedBuilder(
      animation: _fabClearanceAnimation,
      builder: (context, _) => Positioned(
        left: inset,
        right: inset,
        bottom: bottomInset + _fabClearanceAnimation.value + inset,
        child: _constrainMapChrome(
          RadarFrameScrubber(
            frames: frames,
            selectedIndex: selectedIndex,
            loading: radar.loading || radar.alertsLoading,
            autoplay: radar.autoplay,
            satelliteMode: satelliteMode,
            onSelected: (index) =>
                ref.read(radarOverlayProvider.notifier).selectFrame(index),
            onToggleAutoplay: () =>
                ref.read(radarOverlayProvider.notifier).toggleAutoplay(),
            onOpenLayers: () => RadarLayersSheet.show(context),
          ),
          alignment: Alignment.bottomCenter,
        ),
      ),
    );
  }

  /// Caps overlay chrome width on tablet+.
  Widget _constrainMapChrome(Widget child, {required Alignment alignment}) {
    final maxWidth = ResponsiveUtils.getFormMaxWidth(context);
    if (maxWidth == double.infinity) return child;
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }

  Widget _buildSearchField({required double lat, required double lon}) {
    final inset = ResponsiveUtils.getResponsivePadding(context);

    return Positioned(
      top: inset,
      left: inset,
      right: inset,
      child: _constrainMapChrome(
        Material(
          elevation: AppConstants.elevationMedium,
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusXLarge),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: 52,
            child: CitySearchField(
              controller: _controllerSearch,
              focusNode: _focusNode,
              elevation: 0,
              icon: const Icon(IconsaxPlusLinear.global_search),
              margin: EdgeInsets.zero,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
              optionsStyle: CitySearchOptionsStyle.paddedCard,
              optionsPadding: const EdgeInsets.symmetric(
                horizontal: AppConstants.cardPaddingHorizontal,
                vertical: AppConstants.cardPaddingVertical,
              ),
              onChanged: (_) => setState(() {}),
              iconButton: _controllerSearch.text.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _controllerSearch.clear();
                        setState(() {});
                      },
                      icon: Icon(
                        IconsaxPlusLinear.close_circle,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        size: 20,
                      ),
                    )
                  : IconButton(
                      tooltip: 'location'.tr,
                      onPressed: () => _resetMapOrientation(
                        center: LatLng(lat, lon),
                        zoom: AppConstants.mapDefaultZoom,
                      ),
                      icon: const Icon(IconsaxPlusLinear.location),
                    ),
              onSelected: (selection) {
                if (!selection.hasCoordinates) return;
                _animatedMapController.mapController.move(
                  LatLng(selection.latitude!, selection.longitude!),
                  AppConstants.mapSearchZoom,
                );
                _controllerSearch.clear();
                _focusNode.unfocus();
              },
            ),
          ),
        ),
        alignment: Alignment.topCenter,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final (:isLoading, :lat, :lon) = ref.watch(
      mainWeatherNotifierProvider.select(
        (s) =>
            (isLoading: s.isLoading, lat: s.location.lat, lon: s.location.lon),
      ),
    );

    ref.listen(radarOverlayProvider.select((s) => s.errorKey), (_, errorKey) {
      if (errorKey == null) return;
      showSnackBar(errorKey.tr, isError: true);
    });

    ref.listen(
      radarOverlayProvider.select(
        (s) => (s.showAlerts, s.showLightning, s.showCells),
      ),
      (prev, next) {
        final becameActive =
            (next.$1 && prev?.$1 != true) ||
            (next.$2 && prev?.$2 != true) ||
            (next.$3 && prev?.$3 != true);
        if (!becameActive) return;
        final bounds =
            _animatedMapController.mapController.camera.visibleBounds;
        ref
            .read(radarOverlayProvider.notifier)
            .scheduleViewportRefresh(
              west: bounds.west,
              south: bounds.south,
              east: bounds.east,
              north: bounds.north,
            );
      },
    );

    if (isLoading || lat == null || lon == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final wideChrome = !ResponsiveUtils.isMobile(context);
    final cardInset = wideChrome
        ? ResponsiveUtils.getResponsivePadding(context)
        : 0.0;
    final radarChrome = ref.watch(
      radarOverlayProvider.select(
        (s) => (
          enabled: s.enabled,
          showSatellite: s.showSatellite,
          showLightning: s.showLightning,
          showAlerts: s.showAlerts,
          showCells: s.showCells,
          showCoverage: s.showCoverage,
        ),
      ),
    );
    final includeLibreWxr =
        radarChrome.enabled ||
        radarChrome.showSatellite ||
        radarChrome.showAlerts ||
        radarChrome.showLightning ||
        radarChrome.showCells ||
        radarChrome.showCoverage;

    return Scaffold(
      body: FutureBuilder<({CacheStore map, CacheStore radar})>(
        future: _cacheStoresFuture,
        builder: (context, snapshot) {
          final mapCache = snapshot.data?.map;
          final radarCache = snapshot.data?.radar;
          final coverageLayer = _buildCoverageTileLayer(radarCache);
          final satelliteLayer = _buildSatelliteTileLayer(radarCache);
          final radarLayer = _buildRadarTileLayer(radarCache);
          final alertsLayer = _buildAlertsLayer();
          final lightningLayer = _buildLightningMarkersLayer();
          final stormCellsLayer = _buildStormCellsMarkersLayer();

          return Stack(
            children: [
              FlutterMap(
                mapController: _animatedMapController.mapController,
                options: MapOptions(
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  initialCenter: LatLng(lat, lon),
                  initialZoom: AppConstants.mapDefaultZoom,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                  ),
                  cameraConstraint: CameraConstraint.contain(
                    bounds: LatLngBounds(
                      const LatLng(-90, -180),
                      const LatLng(90, 180),
                    ),
                  ),
                  onMapEvent: _onMapEvent,
                  onTap: _onMapTap,
                  onLongPress: (tapPosition, point) => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    enableDrag: false,
                    builder: (BuildContext context) => PlaceAction(
                      latitude: '${point.latitude}',
                      longitude: '${point.longitude}',
                      edit: false,
                    ),
                  ),
                ),
                children: [
                  buildRainMapDarkModeFilter(
                    isDark: Theme.of(context).brightness == Brightness.dark,
                    child: _buildMapTileLayer(mapCache),
                  ),
                  ?coverageLayer,
                  ?satelliteLayer,
                  ?radarLayer,
                  ?alertsLayer,
                  ?stormCellsLayer,
                  ?lightningLayer,
                  buildRainMapAttribution(
                    includeLibreWxr: includeLibreWxr,
                    includeLightning: radarChrome.showLightning,
                  ),
                  Consumer(
                    builder: (context, ref, _) {
                      ref.watch(
                        settingsProvider.select(
                          (s) => (s.degrees, s.roundDegree),
                        ),
                      );
                      final markerSettings = StatusData(
                        settings: ref.read(settingsProvider),
                      );
                      final (:mainWeather, :location) = ref.watch(
                        mainWeatherNotifierProvider.select(
                          (s) => (
                            mainWeather: s.mainWeather,
                            location: s.location,
                          ),
                        ),
                      );
                      final markers = <Marker>[];
                      if (location.lat != null &&
                          location.lon != null &&
                          mainWeather.hasDisplayableForecast) {
                        markers.add(
                          _buildCardMarker(
                            _mainMarkerCard(mainWeather, location),
                            statusData: markerSettings,
                          ),
                        );
                      }
                      markers.addAll(
                        ref
                            .watch(
                              citiesNotifierProvider.select((s) => s.cards),
                            )
                            .map(
                              (card) => _buildCardMarker(
                                card,
                                statusData: markerSettings,
                              ),
                            ),
                      );
                      return MarkerLayer(markers: markers);
                    },
                  ),
                ],
              ),
              Positioned(
                left: cardInset,
                right: cardInset,
                bottom: cardInset,
                child: _constrainMapChrome(
                  _buildSavedPlace(),
                  alignment: Alignment.bottomCenter,
                ),
              ),
              _buildRadarScrubber(bottomInset: cardInset),
              _buildSearchField(lat: lat, lon: lon),
            ],
          );
        },
      ),
      floatingActionButtonLocation: ExpandableFab.location,
      floatingActionButton: _buildMapFab(lat: lat, lon: lon),
    );
  }
}
