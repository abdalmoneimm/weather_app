import 'package:flutter/material.dart';

/// One description + icon pair for a WMO weather code.
class WeatherInfo {
  const WeatherInfo(this.description, this.icon);

  final String description;
  final IconData icon;
}

/// Open-Meteo returns WMO weather codes (0-99). This maps them to something a
/// person can read, and to a Material icon.
class WeatherCodes {
  const WeatherCodes._();

  static WeatherInfo describe(int code) {
    if (code == 0) {
      return const WeatherInfo('Clear sky', Icons.wb_sunny_rounded);
    }
    if (code <= 3) {
      return const WeatherInfo('Partly cloudy', Icons.wb_cloudy_rounded);
    }
    if (code <= 48) {
      return const WeatherInfo('Fog', Icons.foggy);
    }
    if (code <= 57) {
      return const WeatherInfo('Drizzle', Icons.grain_rounded);
    }
    if (code <= 67) {
      return const WeatherInfo('Rain', Icons.water_drop_rounded);
    }
    if (code <= 77) {
      return const WeatherInfo('Snow', Icons.ac_unit_rounded);
    }
    if (code <= 82) {
      return const WeatherInfo('Rain showers', Icons.thunderstorm_rounded);
    }
    if (code <= 86) {
      return const WeatherInfo('Snow showers', Icons.ac_unit_rounded);
    }
    return const WeatherInfo('Thunderstorm', Icons.flash_on_rounded);
  }
}
