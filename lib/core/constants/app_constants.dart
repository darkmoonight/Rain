class AppConstants {
  AppConstants._();

  // --- Animation ---

  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration shortAnimation = Duration(milliseconds: 150);
  static const Duration longAnimation = Duration(milliseconds: 250);
  static const Duration scrollToCurrentHourDelay = Duration(milliseconds: 30);
  static const Duration scrollToRetryDelay = Duration(milliseconds: 100);
  static const int maxScrollRetries = 10;

  // --- Size & shape ---

  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;
  static const double borderRadiusXLarge = 20.0;
  static const double borderRadiusXXLarge = 24.0;
  static const double mapBorderRadius = 20.0;
  static const double mapInitialCenterLat = 55.7522;
  static const double mapInitialCenterLon = 37.6156;
  static const double mapInitialZoom = 3.0;
  static const double mapSearchZoom = 14.0;
  static const double mapDefaultZoom = 8.0;
  static const double mapMarkerWidth = 100.0;
  static const double mapMarkerHeight = 50.0;

  // --- Elevation ---

  static const double elevationLow = 1.0;
  static const double elevationMedium = 6.0;
  static const double cardElevation = 4.0;

  // --- Spacing ---

  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 12.0;
  static const double spacingL = 16.0;
  static const double spacingXL = 20.0;
  static const double spacingXXL = 24.0;

  // --- Icon sizes ---

  static const double iconSizeSmall = 18.0;
  static const double iconSizeMedium = 20.0;
  static const double iconSizeLarge = 24.0;
  static const double iconSizeXLarge = 32.0;

  /// Scale passed to Image.asset for DailyCard icons.
  static const double dailyExtendedListIconScale = 6.5;

  // --- Layout constraints ---

  static const double maxDialogWidth = 400.0;
  static const double maxModalWidth = 500.0;

  // --- Border width ---

  static const double borderWidthThin = 1.0;
  static const double borderWidthMedium = 1.5;

  // --- Input debounce ---

  static const debounceDelay = Duration(milliseconds: 150);

  // --- Weather cache ---

  static const Duration cacheExpiry = Duration(hours: 12);

  static const Duration widgetRefreshInterval = Duration(minutes: 30);

  /// Bump when forecast cache schema changes to trigger a re-save migration.
  static const int weatherCacheSchemaVersion = 4;

  /// Bump when Android forecast channels change; requires reschedule.
  static const int notificationChannelSchemaVersion = 3;

  /// Bumped when a one-shot main-location backfill is required.
  static const int citiesSchemaVersion = 1;

  static DateTime weatherCacheExpiryThreshold() =>
      DateTime.now().subtract(cacheExpiry);
  static const Duration mapTileCacheDays = Duration(days: 30);

  // --- Home-screen widget UI ---

  static const double buttonHeight = 52.0;
  static const double hourlyWidgetHeight = 135.0;
  static const double hourlySeparatorIndent = 40.0;
  static const double dailyCardMarginVertical = 12.0;
  static const double hourlyItemMarginVertical = 5.0;
  static const double hourlyItemPaddingHorizontal = 20.0;
  static const double hourlyItemPaddingVertical = 5.0;
  static const double cardBottomMargin = 15.0;
  static const double cardPaddingHorizontal = 10.0;
  static const double cardPaddingVertical = 5.0;

  static const double dismissIconInset = 15.0;

  /// Hides the Android widget shape layer when used as a custom background.
  static const String transparentWidgetColorHex = '#00000000';

  static const int widgetOpacityMax = 100;
  static const int widgetOpacityDefault = 100;

  static const int widgetPaddingMax = 24;
  static const int widgetPaddingDefault = 0;

  // --- Weather detail grid ---

  static const double descGridSpacing = 8.0;

  static const double descGridRowHeight = 90.0;

  // --- Time & background work ---

  static const Duration scrollDuration = Duration(seconds: 2);
  static const Duration workManagerMinInterval = Duration(minutes: 15);
  static const Duration clockTickInterval = Duration(seconds: 30);
  static const Duration persistentNotificationInterval = Duration(minutes: 1);
  static const Duration restartDelay = Duration(milliseconds: 500);

  // --- Coordinates ---

  static const double minLatitude = -90.0;
  static const double maxLatitude = 90.0;
  static const double minLongitude = -180.0;
  static const double maxLongitude = 180.0;

  // --- Notification defaults ---

  /// Must match settings picker items 1–5.
  static const int minNotificationIntervalHours = 1;
  static const int maxNotificationIntervalHours = 5;

  static const int defaultNotificationIntervalHours = 1;
  static const String defaultNotificationTimeStart = '08:00';
  static const String defaultNotificationTimeEnd = '20:00';

  // --- Map tiles & geocoding ---

  static const String mapTilesCacheDir = 'MapTiles';
  static const String mapTileUrlTemplate =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String openStreetMapCopyrightUrl =
      'https://openstreetmap.org/copyright';
  static const String mapUserAgentPackageName = 'com.yoshi.rain';

  /// Nominatim requires a descriptive User-Agent.
  static const String nominatimReverseUrl =
      'https://nominatim.openstreetmap.org/reverse';
  static const String nominatimUserAgent =
      'Rain Weather App (com.yoshi.rain; https://github.com/darkmoonight/Rain)';

  // --- LibreWXR radar overlay ---

  static const String libreWxrWeatherMapsUrl =
      'https://api.librewxr.net/public/weather-maps.json';
  static const String libreWxrAlertsUrl = 'https://api.librewxr.net/v2/alerts';
  static const String libreWxrLightningUrl =
      'https://api.librewxr.net/v2/lightning';
  static const String libreWxrStormCellsUrl =
      'https://api.librewxr.net/v2/storm-cells';
  static const String libreWxrWsUrl = 'wss://api.librewxr.net/v2/ws';
  static const String libreWxrSiteUrl = 'https://librewxr.net/';
  static const String libreWxrDataSourcesUrl =
      'https://github.com/JoshuaKimsey/LibreWXR#data-sources';
  static const String libreWxrDefaultTileHost = 'https://tile.librewxr.net';
  static const String libreWxrRadarCacheDir = 'LibreWxrRadarTiles';
  static const String libreWxrWeatherMapsCacheFile = 'LibreWxrWeatherMaps.json';
  static const Duration libreWxrRadarTileCacheTtl = Duration(minutes: 15);
  static const Duration libreWxrRadarRefreshInterval = Duration(minutes: 5);
  static const Duration libreWxrAutoplayInterval = Duration(milliseconds: 900);
  static const Duration libreWxrAlertsDebounce = Duration(milliseconds: 500);
  static const Duration libreWxrAlertsTimeout = Duration(seconds: 30);
  static const Duration libreWxrWsReconnectMin = Duration(seconds: 2);
  static const Duration libreWxrWsReconnectMax = Duration(minutes: 2);
  static const int libreWxrRadarColorSchemeId = 2; // Universal Blue.
  static const int libreWxrRadarTileSize = 256;
  static const int libreWxrRadarTileSizeHiDpi = 512;
  static const String libreWxrRadarTileExt = 'webp';
  static const String libreWxrCoverageTileExt = 'png';
  static const String libreWxrLightningTileStyle = 'bolts';
  static const int libreWxrAlertsSimplify = 2000;
  static const int libreWxrAlertsSimplifyLarge = 5000;
  static const int libreWxrLightningLimit = 400;
  static const int libreWxrStormCellsLimit = 200;

  /// World bbox is too heavy for /v2/alerts queries.
  static const double libreWxrAlertsMaxLonSpan = 60;
  static const double libreWxrAlertsMaxLatSpan = 40;
  static const double libreWxrRadarOpacity = 0.7;
  static const double libreWxrSatelliteOpacity = 0.55;
  static const double libreWxrCoverageOpacity = 0.35;

  static int libreWxrTileSizeForDpr(double devicePixelRatio) =>
      devicePixelRatio >= 2
      ? libreWxrRadarTileSizeHiDpi
      : libreWxrRadarTileSize;

  // --- Map dark-mode color matrix ---

  static const double mapTextFieldElevation = 4.0;
  static const List<double> mapDarkColorFilterMatrix = <double>[
    -0.2,
    -0.7,
    -0.08,
    0,
    255,
    -0.2,
    -0.7,
    -0.08,
    0,
    255,
    -0.2,
    -0.7,
    -0.08,
    0,
    255,
    0,
    0,
    0,
    1,
    0,
  ];
}
