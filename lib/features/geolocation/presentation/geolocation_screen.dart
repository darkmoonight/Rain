import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:gap/gap.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:latlong2/latlong.dart';
import 'package:rain/core/utils/place_form_helpers.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/core/utils/url_launcher_util.dart';
import 'package:rain/core/widgets/city_search_field.dart';
import 'package:rain/core/widgets/map_tiles.dart';
import 'package:rain/core/widgets/place_form_fields.dart';
import 'package:rain/domain/entities/city_search_result.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/providers.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/core/navigation/app_routes.dart';
import 'package:rain/i18n/tr.dart';
import 'package:go_router/go_router.dart';
import 'package:rain/core/theme/theme_text.dart';
import 'package:rain/core/widgets/app_back_button.dart';
import 'package:rain/core/widgets/button.dart';
import 'package:rain/core/widgets/confirmation_dialog.dart';
import 'package:rain/core/utils/navigation_helper.dart';
import 'package:rain/core/utils/show_snack_bar.dart';

/// Onboarding or in-app screen for choosing the primary weather location.
class SelectGeolocation extends ConsumerStatefulWidget {
  const SelectGeolocation({super.key, required this.isStart});

  /// First-run onboarding when [true]; in-app edit when [false].
  final bool isStart;

  @override
  ConsumerState<SelectGeolocation> createState() => _SelectGeolocationState();
}

/// Map-first location picker: search and confirm chrome over a full-bleed map.
///
/// Tall viewports show all place fields; short/landscape uses Edit details with
/// scroll and a sticky Done. Wide layouts cap chrome at [_chromeMaxWidth].
class _SelectGeolocationState extends ConsumerState<SelectGeolocation> {
  static const int _coordDecimals = 5;
  static const double _pad = 16;
  static const double _chromeMaxWidth = 520;
  static const double _searchBarClearance = 72;
  static const double _submitReserve = 72;
  static const double _attributionBottomClearance = 176;
  static const double _sheetTallFraction = 0.78;
  static const double _sheetShortExpandedFraction = 0.5;
  static const double _sheetShortCollapsedFraction = 0.55;

  bool get _isWideChrome => ResponsiveUtils.preferGeolocationSidebar(context);
  bool get _isShortHeight => ResponsiveUtils.preferCompactNow(context);

  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _editDetailsExpanded = false;
  final formKeySearch = GlobalKey<FormState>();
  final _focusNode = FocusNode();

  final _controller = TextEditingController();
  final _controllerLat = TextEditingController();
  final _controllerLon = TextEditingController();
  final _controllerCity = TextEditingController();
  final _controllerDistrict = TextEditingController();

  final mapController = MapController();
  LatLng? _selectedPoint;

  @override
  void initState() {
    super.initState();
    _controllerLat.addListener(_onPlaceFieldsChanged);
    _controllerLon.addListener(_onPlaceFieldsChanged);
    _controllerCity.addListener(_onPlaceFieldsChanged);
    _controllerDistrict.addListener(_onPlaceFieldsChanged);
  }

  @override
  void dispose() {
    _controllerLat.removeListener(_onPlaceFieldsChanged);
    _controllerLon.removeListener(_onPlaceFieldsChanged);
    _controllerCity.removeListener(_onPlaceFieldsChanged);
    _controllerDistrict.removeListener(_onPlaceFieldsChanged);
    _focusNode.dispose();
    _controller.dispose();
    _controllerLat.dispose();
    _controllerLon.dispose();
    _controllerCity.dispose();
    _controllerDistrict.dispose();
    mapController.dispose();
    super.dispose();
  }

  String _formatCoord(num value) => value.toStringAsFixed(_coordDecimals);

  void _onPlaceFieldsChanged() {
    final lat = double.tryParse(_controllerLat.text.trim());
    final lon = double.tryParse(_controllerLon.text.trim());
    final next = (lat != null && lon != null && lat >= -90 && lat <= 90)
        ? LatLng(lat, lon)
        : null;
    final pointChanged =
        next?.latitude != _selectedPoint?.latitude ||
        next?.longitude != _selectedPoint?.longitude;
    setState(() {
      if (pointChanged) _selectedPoint = next;
    });
  }

  void _moveCameraTo(LatLng point, {double? zoom}) {
    try {
      mapController.move(point, zoom ?? AppConstants.mapSearchZoom);
    } catch (_) {
      // Map may not be ready on the first frame.
    }
  }

  /// Applies a city-search selection to the form and map pin.
  void fillController(CitySearchResult selection) {
    fillPlaceControllers(
      selection: selection,
      latitude: _controllerLat,
      longitude: _controllerLon,
      city: _controllerCity,
      district: _controllerDistrict,
      search: _controller,
      focusNode: _focusNode,
    );
    if (selection.hasCoordinates) {
      _controllerLat.text = _formatCoord(selection.latitude!);
      _controllerLon.text = _formatCoord(selection.longitude!);
    }
    if (!selection.hasCoordinates) return;
    final point = LatLng(selection.latitude!, selection.longitude!);
    setState(() {
      _selectedPoint = point;
      _editDetailsExpanded = false;
    });
    _moveCameraTo(point);
  }

  /// Applies a GPS / reverse-geocode payload to the form and map pin.
  void fillControllerGeo(Map<String, dynamic> location) {
    final lat = (location['lat'] as num?)?.toDouble();
    final lon = (location['lon'] as num?)?.toDouble();
    _controllerLat.text = lat == null ? '' : _formatCoord(lat);
    _controllerLon.text = lon == null ? '' : _formatCoord(lon);
    _controllerCity.text = location['city'] ?? '';
    _controllerDistrict.text = location['district'] ?? '';
    if (lat == null || lon == null) return;
    final point = LatLng(lat, lon);
    setState(() {
      _selectedPoint = point;
      _editDetailsExpanded = false;
    });
    _moveCameraTo(point);
  }

  /// Applies a map long-press coordinate to the form and pin.
  void fillMap(double latitude, double longitude) {
    _controllerLat.text = _formatCoord(latitude);
    _controllerLon.text = _formatCoord(longitude);
    final point = LatLng(latitude, longitude);
    setState(() {
      _selectedPoint = point;
      if (_controllerCity.text.trim().isEmpty) {
        _editDetailsExpanded = true;
      }
    });
    _moveCameraTo(point, zoom: AppConstants.mapDefaultZoom);
  }

  Widget _buildMap() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final point = _selectedPoint;
    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        backgroundColor: Theme.of(context).colorScheme.surface,
        initialCenter: const LatLng(
          AppConstants.mapInitialCenterLat,
          AppConstants.mapInitialCenterLon,
        ),
        initialZoom: AppConstants.mapInitialZoom,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
        cameraConstraint: CameraConstraint.contain(
          bounds: LatLngBounds(
            const LatLng(-90, -180),
            const LatLng(90, 180),
          ),
        ),
        onLongPress: (tapPosition, point) =>
            fillMap(point.latitude, point.longitude),
      ),
      children: [
        buildRainMapDarkModeFilter(
          isDark: isDark,
          child: buildRainMapTileLayer(),
        ),
        if (point != null)
          MarkerLayer(
            markers: [
              Marker(
                point: point,
                width: 40,
                height: 40,
                child: Icon(
                  IconsaxPlusBold.location,
                  color: Theme.of(context).colorScheme.primary,
                  size: 36,
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Material(
      elevation: AppConstants.elevationMedium,
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(AppConstants.borderRadiusXLarge),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 52,
        child: CitySearchField(
          controller: _controller,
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
          onSelected: fillController,
          iconButton: IconButton(
            tooltip: 'location'.tr,
            onPressed: _handleLocationButtonPress,
            icon: const Icon(IconsaxPlusLinear.location),
          ),
        ),
      ),
    );
  }

  Widget _buildAttributionOverlay() {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface.withValues(alpha: 0.88),
      shape: const CircleBorder(),
      elevation: 1,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => openUrl(AppConstants.openStreetMapCopyrightUrl),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(
            Icons.info_outline,
            size: 16,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Future<void> _handleLocationButtonPress() async {
    final serviceEnabled = await ref
        .read(locationServiceProvider)
        .isServiceEnabled();
    if (!serviceEnabled) {
      if (!context.mounted) return;
      await _showLocationDialog();
      return;
    }
    setState(() => _isLoading = true);
    try {
      if (ref.read(settingsProvider).location && !widget.isStart) {
        await ref
            .read(mainWeatherNotifierProvider.notifier)
            .getCurrentLocation(forceLoading: true);
        if (!mounted) return;
        NavigationHelper.back(context);
        return;
      }
      final place = await ref
          .read(locationServiceProvider)
          .getCurrentPlace(
            resolveLabels: (lat, lon) => ref
                .read(weatherRepositoryProvider)
                .reverseGeocode(
                  lat,
                  lon,
                  languageCode: ref.read(localeProvider).languageCode,
                ),
          );
      if (place == null) {
        if (mounted) showSnackBar('location_not_found'.tr, isError: true);
        return;
      }
      fillControllerGeo({
        'lat': place.lat,
        'lon': place.lon,
        'city': place.city,
        'district': place.district,
      });
    } catch (e, st) {
      debugLogError('SelectGeolocation._handleLocationButtonPress', e, st);
      if (mounted) showSnackBar('no_location'.tr, isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showLocationDialog() async {
    await showConfirmationDialog(
      context: context,
      title: 'location',
      message: 'no_location',
      icon: IconsaxPlusBold.location,
      confirmText: 'settings'.tr,
      onConfirm: () => ref.read(locationServiceProvider).openLocationSettings(),
    );
  }

  Widget _buildSubmitButton() => Padding(
    padding: const EdgeInsets.fromLTRB(_pad, 0, _pad, 12),
    child: MyTextButton(
      text: 'done'.tr,
      isLoading: _isSubmitting,
      onPressed: _handleSubmit,
    ),
  );

  String get _confirmTitle {
    final city = _controllerCity.text.trim();
    if (city.isNotEmpty) return city;
    final lat = _controllerLat.text.trim();
    final lon = _controllerLon.text.trim();
    if (lat.isNotEmpty && lon.isNotEmpty) return '$lat, $lon';
    return 'dropPinHint'.tr;
  }

  String get _confirmSubtitle {
    final city = _controllerCity.text.trim();
    if (city.isEmpty) return '';
    final district = _controllerDistrict.text.trim();
    final lat = _controllerLat.text.trim();
    final lon = _controllerLon.text.trim();
    final parts = <String>[
      if (district.isNotEmpty) district,
      if (lat.isNotEmpty && lon.isNotEmpty) '$lat, $lon',
    ];
    return parts.join(' · ');
  }

  Widget _buildPlaceSection() {
    final fields = PlaceFormFields(
      latitudeController: _controllerLat,
      longitudeController: _controllerLon,
      cityController: _controllerCity,
      districtController: _controllerDistrict,
      fieldMargin: const EdgeInsets.only(top: 4),
      fieldSpacing: 4,
      horizontalPadding: 0,
    );

    if (!_isShortHeight) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(_pad, 4, _pad, 4),
        child: fields,
      );
    }

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        key: ValueKey(_editDetailsExpanded),
        maintainState: true,
        initiallyExpanded: _editDetailsExpanded,
        onExpansionChanged: (expanded) {
          if (expanded == _editDetailsExpanded) return;
          setState(() => _editDetailsExpanded = expanded);
        },
        tilePadding: const EdgeInsets.symmetric(horizontal: _pad),
        childrenPadding: const EdgeInsets.fromLTRB(_pad, 0, _pad, 4),
        title: Text(
          'editDetails'.tr,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        children: [fields],
      ),
    );
  }

  List<Widget> _confirmSheetChildren(ColorScheme scheme) {
    final titleStyle = Theme.of(context).textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w600,
    );
    final subtitleStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return [
      const Gap(6),
      Center(
        child: Container(
          width: 32,
          height: 4,
          decoration: BoxDecoration(
            color: scheme.onSurfaceVariant.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(_pad, 10, _pad, 0),
        child: Center(
          child: Text(
            _confirmTitle,
            style: titleStyle,
            textAlign: TextAlign.center,
          ),
        ),
      ),
      if (_confirmSubtitle.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(_pad, 2, _pad, 0),
          child: Center(
            child: Text(
              _confirmSubtitle,
              style: subtitleStyle,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      _buildPlaceSection(),
    ];
  }

  Widget _buildConfirmCard({required double maxHeight}) {
    final scheme = Theme.of(context).colorScheme;
    final short = _isShortHeight;
    final children = _confirmSheetChildren(scheme);
    final done = _buildSubmitButton();

    final Widget body;
    if (short) {
      final scrollMax = (maxHeight - _submitReserve).clamp(0.0, maxHeight);
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRect(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: scrollMax),
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: children,
              ),
            ),
          ),
          done,
        ],
      );
    } else {
      body = ListView(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        children: [...children, done],
      );
    }

    return Material(
      elevation: AppConstants.elevationMedium,
      color: scheme.surface,
      borderRadius: _isWideChrome
          ? BorderRadius.circular(AppConstants.borderRadiusLarge)
          : const BorderRadius.vertical(
              top: Radius.circular(AppConstants.borderRadiusLarge),
            ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: body,
      ),
    );
  }

  Widget _constrainChrome(Widget child, {required Alignment alignment}) {
    if (!_isWideChrome) return child;
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _chromeMaxWidth),
        child: child,
      ),
    );
  }

  double _confirmMaxHeight(BoxConstraints constraints, {required bool wide}) {
    final bottomInset = wide ? _pad : 0.0;
    final available =
        constraints.maxHeight - _pad - _searchBarClearance - bottomInset;
    final fraction = !_isShortHeight
        ? _sheetTallFraction
        : _editDetailsExpanded
            ? _sheetShortExpandedFraction
            : _sheetShortCollapsedFraction;
    final fractionCap = constraints.maxHeight * fraction;
    return (available < fractionCap ? available : fractionCap)
        .clamp(0.0, double.infinity);
  }

  Widget _buildBody() {
    final wide = _isWideChrome;
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxConfirmHeight = _confirmMaxHeight(constraints, wide: wide);
        return Stack(
          children: [
            Positioned.fill(child: _buildMap()),
            Positioned(
              left: _pad,
              bottom: _attributionBottomClearance,
              child: _buildAttributionOverlay(),
            ),
            Positioned(
              top: _pad,
              left: _pad,
              right: _pad,
              child: _constrainChrome(
                _buildSearchBar(),
                alignment: Alignment.topCenter,
              ),
            ),
            Positioned(
              left: wide ? _pad : 0,
              right: wide ? _pad : 0,
              bottom: wide ? _pad : 0,
              child: _constrainChrome(
                _buildConfirmCard(maxHeight: maxConfirmHeight),
                alignment: Alignment.bottomCenter,
              ),
            ),
          ],
        );
      },
    );
  }

  /// Persists the chosen coordinates as the primary weather location.
  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;

    if (!formKeySearch.currentState!.validate()) {
      if (!_editDetailsExpanded) {
        setState(() => _editDetailsExpanded = true);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          formKeySearch.currentState?.validate();
        });
      }
      return;
    }

    trimPlaceController(_controllerLat);
    trimPlaceController(_controllerLon);
    trimPlaceController(_controllerCity);
    trimPlaceController(_controllerDistrict);
    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(mainCitiesSyncProvider)
          .setMainLocation(
            latitude: double.parse(_controllerLat.text),
            longitude: double.parse(_controllerLon.text),
            district: _controllerDistrict.text,
            city: _controllerCity.text,
          );
      if (!mounted) return;
      if (widget.isStart) {
        context.go(AppRoutes.home);
      } else {
        NavigationHelper.back(context);
      }
    } catch (error, stackTrace) {
      debugLogError('SelectGeolocation._handleSubmit', error, stackTrace);
      if (mounted) {
        showSnackBar('error_occurred'.tr, isError: true);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: formKeySearch,
    child: Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        centerTitle: true,
        leading: widget.isStart ? null : const AppBackButton(),
        automaticallyImplyLeading: false,
        title: Text(
          'searchCity'.tr,
          style: ThemeText.appBarTitle(Theme.of(context)),
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            _buildBody(),
            if (_isLoading)
              BackdropFilter(
                filter: ImageFilter.blur(sigmaY: 3, sigmaX: 3),
                child: const Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    ),
  );
}
