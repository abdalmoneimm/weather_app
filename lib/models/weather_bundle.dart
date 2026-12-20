import 'current_weather.dart';
import 'daily_forecast.dart';
import 'city.dart';

/// Everything one city screen needs: the city, its current weather and the
/// 7-day forecast. This is the object passed from the home screen to the
/// details screen through go_router's `extra`.
class WeatherBundle {
  const WeatherBundle({
    required this.city,
    required this.current,
    required this.daily,
  });

  factory WeatherBundle.fromJson({
    required City city,
    required Map<String, dynamic> json,
  }) {
    final Map<String, dynamic> current =
        (json['current'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final Map<String, dynamic> daily =
        (json['daily'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    return WeatherBundle(
      city: city,
      current: CurrentWeather.fromJson(current),
      daily: DailyForecast.listFromJson(daily),
    );
  }

  final City city;
  final CurrentWeather current;
  final List<DailyForecast> daily;
}
