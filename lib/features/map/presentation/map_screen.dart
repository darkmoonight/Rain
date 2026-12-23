import 'package:material_ui/material_ui.dart';
import 'package:flutter_expandable_fab/flutter_expandable_fab.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:latlong2/latlong.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/providers.dart';
import 'package:rain/features/weather/application/main_weather_notifier.dart';
import 'package:rain/features/cities/application/cities_notifier.dart';
import 'package:rain/core/utils/fire_and_forget.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/core/widgets/map_tiles.dart';
import 'package:rain/features/cities/presentation/view/place_info.dart';
import 'package:rain/features/cities/presentation/widgets/place_action.dart';
import 'package:rain/features/cities/presentation/widgets/weather_card_tile.dart';
import 'package:rain/domain/entities/radar.dart';
import 'package:rain/features/map/application/radar_overlay_notifier.dart';
import 'package:rain/features/map/presentation/widgets/map_markers.dart';
import 'package:rain/features/map/presentation/widgets/map_radar_layers.dart';
import 'package:rain/features/map/presentation/widgets/map_search_bar.dart';
import 'package:rain/features/map/presentation/widgets/radar_alert_sheet.dart';
import 'package:rain/core/utils/navigation_helper.dart';
import 'package:rain/core/utils/show_snack_bar.dart';
import 'package:rain/domain/entities/entities.dart';
import 'package:rain/i18n/tr.dart';

class MapPage extends ConsumerStatefulWidget {
  const MapPage({super.key});

  @override
  ConsumerState<MapPage> createState() => _MapPageState();
}

class _MapPageState extends ConsumerState<MapPage>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimatedMapController _animatedMapController =
      AnimatedMapController(vsync: this);

  final GlobalKey<ExpandableFabState> _fabKey = GlobalKey<ExpandableFabState>();
  late final RadarOverlayNotifier _radarNotifier;
  MapOptions? _mapOptions;
  double? _optionsLat;
  double? _optionsLon;
  Brightness? _optionsBrightness;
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
  static const _fabSize = 56.0;
  static const _scrubberFabGap = 12.0;
  static const _scrubberRowHeight = 48.0;
  static const _scrubberSliderHeight = 28.0;
  static const _mapChromeMaxWidth = 520.0;

  final _focusNode = FocusNode();
  late final TextEditingController _controllerSearch = TextEditingController();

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
    _radarNotifier = ref.read(radarOverlayProvider.notifier);
    WidgetsBinding.instance.addObserver(this);
    _radarNotifier.resume();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _radarNotifier.resume();
      return;
    }
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _radarNotifier.pause();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _radarNotifier.pause();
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
      fireAndForget(_hideCard(), 'MapPage.hideCard');
    }
  }

  Future<void> _hideCard() async {
    try {
      await _animationController.reverse().orCancel;
    } on TickerCanceled {
      return;
    }
    if (!mounted) return;
    setState(() {
      _isCardVisible = false;
      _selectedSavedPlace = null;
    });
    _focusNode.unfocus();
  }

  MapOptions _optionsFor(double lat, double lon) {
    final brightness = Theme.of(context).brightness;
    final cached = _mapOptions;
    if (cached != null &&
        _optionsLat == lat &&
        _optionsLon == lon &&
        _optionsBrightness == brightness) {
      return cached;
    }
    _optionsLat = lat;
    _optionsLon = lon;
    _optionsBrightness = brightness;
    return _mapOptions = MapOptions(
      backgroundColor: Theme.of(context).colorScheme.surface,
      initialCenter: LatLng(lat, lon),
      initialZoom: AppConstants.mapDefaultZoom,
      interactionOptions: const InteractionOptions(
        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
      ),
      cameraConstraint: CameraConstraint.contain(
        bounds: LatLngBounds(const LatLng(-90, -180), const LatLng(90, 180)),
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
    );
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
    fireAndForget(_hideCard(), 'MapPage.hideCard');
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

  double _mapFabBottom(
    BuildContext context, {
    required bool showScrubber,
    required bool hasFrames,
    required double mapWidth,
  }) {
    final clearance = ResponsiveUtils.isMobile(context)
        ? _fabClearanceAnimation.value
        : 0.0;
    if (!showScrubber) return clearance;

    final inset = ResponsiveUtils.getResponsivePadding(context);
    final available = mapWidth - inset * 2;
    final maxWidth = _narrowChromeMaxWidth(context);
    final scrubberWidth = maxWidth < available ? maxWidth : available;
    final scrubberRight = inset + (available + scrubberWidth) / 2;
    final padding = MediaQuery.paddingOf(context);
    final fabLeft =
        mapWidth - kFloatingActionButtonMargin - padding.right - _fabSize;
    if (scrubberRight + _scrubberFabGap <= fabLeft) return clearance;

    final cardInset = ResponsiveUtils.isMobile(context) ? 0.0 : inset;
    final scrubberHeight =
        AppConstants.spacingS * 2 +
        _scrubberRowHeight +
        (hasFrames ? _scrubberSliderHeight : 0);
    final lift =
        cardInset +
        _fabClearanceAnimation.value +
        inset +
        scrubberHeight +
        _scrubberFabGap -
        kFloatingActionButtonMargin -
        padding.bottom;
    return lift < 0 ? 0 : lift;
  }

  Widget _buildMapFab({
    required double lat,
    required double lon,
    required double mapWidth,
  }) {
    final (:stackActive, :showScrubber, :hasFrames) = ref.watch(
      radarOverlayProvider.select(
        (s) => (
          stackActive: !s.stackIdle,
          showScrubber: s.showScrubber,
          hasFrames: (s.usesSatelliteTimeline ? s.satelliteFrames : s.frames)
              .isNotEmpty,
        ),
      ),
    );
    return AnimatedBuilder(
      animation: _fabClearanceAnimation,
      builder: (context, _) {
        final bottom = _mapFabBottom(
          context,
          showScrubber: showScrubber,
          hasFrames: hasFrames,
          mapWidth: mapWidth,
        );
        return ExpandableFab(
          key: _fabKey,
          pos: ExpandableFabPos.right,
          type: ExpandableFabType.up,
          distance: 70,
          margin: EdgeInsets.only(bottom: bottom),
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

  double _narrowChromeMaxWidth(BuildContext context) =>
      ResponsiveUtils.preferGeolocationSidebar(context)
      ? _mapChromeMaxWidth
      : double.infinity;

  Widget _constrainMapChrome(
    Widget child, {
    required Alignment alignment,
    double? maxWidth,
  }) {
    final width = maxWidth ?? ResponsiveUtils.getFormMaxWidth(context);
    if (width == double.infinity) return child;
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: child,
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

    final mapCache = ref.watch(mapTileCachesProvider).asData?.value.map;

    return LayoutBuilder(
      builder: (context, constraints) => Scaffold(
        body: Stack(
          children: [
            FlutterMap(
              mapController: _animatedMapController.mapController,
              options: _optionsFor(lat, lon),
              children: [
                buildRainMapDarkModeFilter(
                  isDark: Theme.of(context).brightness == Brightness.dark,
                  child: buildRainMapTileLayer(cacheStore: mapCache),
                ),
                const CoverageTileLayer(),
                const SatelliteTileLayer(),
                const RadarTileLayer(),
                AlertsLayer(hitNotifier: _alertHitNotifier),
                const StormCellsLayer(),
                const LightningLayer(),
                buildRainMapAttribution(
                  includeLibreWxr: includeLibreWxr,
                  includeLightning: radarChrome.showLightning,
                ),
                MapWeatherMarkers(onMarkerTap: _onMarkerTap),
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
            RadarScrubber(
              bottomInset: cardInset,
              fabClearance: _fabClearanceAnimation,
              constrain: (child) => _constrainMapChrome(
                child,
                alignment: Alignment.bottomCenter,
                maxWidth: _narrowChromeMaxWidth(context),
              ),
            ),
            MapSearchBar(
              lat: lat,
              lon: lon,
              controller: _controllerSearch,
              focusNode: _focusNode,
              mapController: _animatedMapController,
              constrain: (child, {required alignment}) => _constrainMapChrome(
                child,
                alignment: alignment,
                maxWidth: _narrowChromeMaxWidth(context),
              ),
            ),
          ],
        ),
        floatingActionButtonLocation: ExpandableFab.location,
        floatingActionButton: _buildMapFab(
          lat: lat,
          lon: lon,
          mapWidth: constraints.maxWidth,
        ),
      ),
    );
  }
}
