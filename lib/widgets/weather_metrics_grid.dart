import 'package:flutter/material.dart';

import '../core/weather_codes.dart';
import '../models/current_weather.dart';
import 'weather_metric_tile.dart';

/// The 2-column grid of extra numbers under the hero card.
class WeatherMetricsGrid extends StatelessWidget {
  const WeatherMetricsGrid({super.key, required this.current});

  final CurrentWeather current;

  @override
  Widget build(BuildContext context) {
    final List<Widget> tiles = <Widget>[
      WeatherMetricTile(
        icon: Icons.thermostat_rounded,
        label: 'Feels like',
        value: '${current.feelsLike.round()}°C',
      ),
      WeatherMetricTile(
        icon: Icons.water_drop_rounded,
        label: 'Humidity',
        value: '${current.humidity}%',
      ),
      WeatherMetricTile(
        icon: Icons.air_rounded,
        label: 'Wind',
        value: '${current.windSpeed.round()} km/h',
      ),
      WeatherMetricTile(
        icon: Icons.wb_sunny_rounded,
        label: 'Condition',
        value: WeatherCodes.describe(current.weatherCode).description,
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.75,
      children: tiles,
    );
  }
}
