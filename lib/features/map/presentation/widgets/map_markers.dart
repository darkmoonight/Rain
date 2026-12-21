import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/utils/image_cache_size.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/utils/list_safe_at.dart';
import 'package:rain/core/weather/status_data.dart';
import 'package:rain/core/weather/time_index_helper.dart';
import 'package:rain/domain/entities/entities.dart';
import 'package:rain/features/cities/application/cities_notifier.dart';
import 'package:rain/features/weather/application/main_weather_notifier.dart';

/// City and main-location markers. Rebuilds independently of radar chrome.
class MapWeatherMarkers extends ConsumerStatefulWidget {
  const MapWeatherMarkers({super.key, required this.onMarkerTap});

  final ValueChanged<SavedPlace> onMarkerTap;

  @override
  ConsumerState<MapWeatherMarkers> createState() => _MapWeatherMarkersState();
}

class _MapWeatherMarkersState extends ConsumerState<MapWeatherMarkers> {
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
  Widget build(BuildContext context) {
    final markerSettings = ref.watch(statusDataProvider);
    final clockSkew = ref.watch(
      settingsProvider.select((s) => s.clockSkewSeconds),
    );
    final (:mainWeather, :location) = ref.watch(
      mainWeatherNotifierProvider.select(
        (s) => (mainWeather: s.mainWeather, location: s.location),
      ),
    );
    final markers = <Marker>[];
    if (location.lat != null &&
        location.lon != null &&
        mainWeather.hasDisplayableForecast) {
      final mainMarker = _buildCardMarker(
        _mainMarkerCard(mainWeather, location),
        statusData: markerSettings,
        clockSkewSeconds: clockSkew,
      );
      if (mainMarker != null) markers.add(mainMarker);
    }
    for (final card in ref.watch(
      citiesNotifierProvider.select((s) => s.cards),
    )) {
      final marker = _buildCardMarker(
        card,
        statusData: markerSettings,
        clockSkewSeconds: clockSkew,
      );
      if (marker != null) markers.add(marker);
    }
    return MarkerLayer(markers: markers);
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
      width: AppConstants.mapMarkerWidth,
      height: AppConstants.mapMarkerHeight,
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
                width: 512 / 18,
                height: 512 / 18,
                cacheWidth: imageCachePixels(context, 512 / 18),
                cacheHeight: imageCachePixels(context, 512 / 18),
              ),
              const SizedBox(width: 5),
              Text(
                statusData.getDegree(temperature2M),
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Marker? _buildCardMarker(
    SavedPlace weatherCardList, {
    required StatusData statusData,
    required int clockSkewSeconds,
  }) {
    final times = weatherCardList.time;
    final daily = weatherCardList.timeDaily;
    final lat = weatherCardList.lat;
    final lon = weatherCardList.lon;
    if (times == null ||
        times.isEmpty ||
        daily == null ||
        daily.isEmpty ||
        lat == null ||
        lon == null ||
        !weatherCardList.hasConsistentHourly ||
        !weatherCardList.hasConsistentDaily) {
      return null;
    }
    final clock = LocationClock.fromSavedPlace(
      weatherCardList,
      settingsClockSkewSeconds: clockSkewSeconds,
    );
    final hourOfDay = TimeIndexHelper.getTime(times, clock);
    final dayOfNow = TimeIndexHelper.getDay(daily, clock);
    final temperature = weatherCardList.temperature2M.at(hourOfDay);
    if (temperature == null) return null;

    return Marker(
      height: AppConstants.mapMarkerHeight,
      width: AppConstants.mapMarkerWidth,
      point: LatLng(lat, lon),
      child: GestureDetector(
        onTap: () => widget.onMarkerTap(weatherCardList),
        child: _buildStyleMarkers(
          weatherCardList.weathercode.at(hourOfDay) ?? 0,
          TimeIndexHelper.wallClockTimeString(clock),
          weatherCardList.sunrise.at(dayOfNow) ?? '',
          weatherCardList.sunset.at(dayOfNow) ?? '',
          temperature,
          statusData: statusData,
        ),
      ),
    );
  }
}
