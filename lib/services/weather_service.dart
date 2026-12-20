import 'package:dio/dio.dart';

import '../core/weather_exception.dart';
import '../models/city.dart';
import '../models/weather_bundle.dart';

/// All HTTP calls to Open-Meteo live here. Widgets never touch [Dio]; they ask
/// a Riverpod provider for the result of these methods.
///
/// Open-Meteo needs no API key: geocoding turns a city name into coordinates,
/// then the forecast endpoint returns current weather plus a daily forecast.
class WeatherService {
  WeatherService(this._dio);

  final Dio _dio;

  static const String _geocodingBaseUrl = 'https://geocoding-api.open-meteo.com/v1';
  static const String _forecastBaseUrl = 'https://api.open-meteo.com/v1';

  /// Returns up to five matching cities. An empty list means "no city found",
  /// which the UI shows as the empty state.
  Future<List<City>> searchCities(String query) async {
    try {
      final Response<Map<String, dynamic>> response =
          await _dio.get<Map<String, dynamic>>(
        '$_geocodingBaseUrl/search',
        queryParameters: <String, dynamic>{
          'name': query.trim(),
          'count': 5,
          'language': 'en',
          'format': 'json',
        },
      );

      final Map<String, dynamic> data = response.data ?? <String, dynamic>{};
      final List<dynamic>? results = data['results'] as List<dynamic>?;
      if (results == null) {
        return const <City>[];
      }
      return results
          .whereType<Map<String, dynamic>>()
          .map(City.fromJson)
          .toList(growable: false);
    } on DioException catch (error) {
      throw WeatherException.fromDio(error);
    }
  }

  /// Loads the current weather and the 7-day forecast for [city].
  Future<WeatherBundle> fetchWeather(City city) async {
    try {
      final Response<Map<String, dynamic>> response =
          await _dio.get<Map<String, dynamic>>(
        '$_forecastBaseUrl/forecast',
        queryParameters: <String, dynamic>{
          'latitude': city.latitude,
          'longitude': city.longitude,
          'current':
              'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m',
          'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
          'timezone': 'auto',
          'forecast_days': 7,
        },
      );

      final Map<String, dynamic> data = response.data ?? <String, dynamic>{};
      return WeatherBundle.fromJson(city: city, json: data);
    } on DioException catch (error) {
      throw WeatherException.fromDio(error);
    }
  }
}
