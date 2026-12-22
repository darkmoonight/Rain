import 'package:rain/domain/entities/entities.dart';

class MainWeatherUserMessage {
  const MainWeatherUserMessage(this.key, {this.isError = false});

  final String key;
  final bool isError;
}

class MainWeatherState {
  MainWeatherState({
    this.isLoading = true,
    WeatherForecast? mainWeather,
    GeoPlace? location,
    this.hourOfDay = 0,
    this.dayOfNow = 0,
    this.userMessage,
    this.userMessageId = 0,
  }) : mainWeather = mainWeather ?? const WeatherForecast(),
       location = location ?? const GeoPlace();

  final bool isLoading;
  final WeatherForecast mainWeather;
  final GeoPlace location;
  final int hourOfDay;
  final int dayOfNow;

  final MainWeatherUserMessage? userMessage;

  /// Monotonic id so identical messages still trigger [ref.listen].
  final int userMessageId;

  String get city => location.city ?? '';

  String get locationLabel => location.displayLabel;

  String get district => location.district ?? '';

  MainWeatherState copyWith({
    bool? isLoading,
    WeatherForecast? mainWeather,
    GeoPlace? location,
    int? hourOfDay,
    int? dayOfNow,
    MainWeatherUserMessage? userMessage,
    int? userMessageId,
    bool clearUserMessage = false,
  }) => MainWeatherState(
    isLoading: isLoading ?? this.isLoading,
    mainWeather: mainWeather ?? this.mainWeather,
    location: location ?? this.location,
    hourOfDay: hourOfDay ?? this.hourOfDay,
    dayOfNow: dayOfNow ?? this.dayOfNow,
    userMessage: clearUserMessage ? null : (userMessage ?? this.userMessage),
    userMessageId: userMessageId ?? this.userMessageId,
  );
}
