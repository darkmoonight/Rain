class WidgetDefinition {
  const WidgetDefinition({
    required this.id,
    required this.androidName,
    required this.qualifiedAndroidName,
    required this.labelKey,
  });

  final String id;
  final String androidName;
  final String qualifiedAndroidName;

  final String labelKey;
}

/// Keep in sync with widget provider classes and AndroidManifest receivers.
const List<WidgetDefinition> rainWidgetRegistry = [
  WidgetDefinition(
    id: 'material_you_forecast_1x1',
    androidName: 'WidgetMaterialYouForecast1x1Provider',
    qualifiedAndroidName:
        'com.yoshi.rain.widget.providers.WidgetMaterialYouForecast1x1Provider',
    labelKey: 'widgetMaterialYouCompact',
  ),
  WidgetDefinition(
    id: 'material_you_current',
    androidName: 'WidgetMaterialYouCurrentProvider',
    qualifiedAndroidName:
        'com.yoshi.rain.widget.providers.WidgetMaterialYouCurrentProvider',
    labelKey: 'widgetMaterialYouCurrent',
  ),
  WidgetDefinition(
    id: 'clock',
    androidName: 'WidgetClockDayHorizontalProvider',
    qualifiedAndroidName:
        'com.yoshi.rain.widget.providers.WidgetClockDayHorizontalProvider',
    labelKey: 'widgetMaterialYouClock',
  ),
];
