/// One day of the 7-day forecast.
class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.maxTemp,
    required this.minTemp,
  });

  /// Open-Meteo sends the daily data as four parallel arrays. This zips them
  /// into a list of day objects, skipping any day whose date cannot be parsed.
  static List<DailyForecast> listFromJson(Map<String, dynamic> json) {
    final List<dynamic> dates = (json['time'] as List<dynamic>?) ?? <dynamic>[];
    final List<dynamic> codes = (json['weather_code'] as List<dynamic>?) ?? <dynamic>[];
    final List<dynamic> maxTemps =
        (json['temperature_2m_max'] as List<dynamic>?) ?? <dynamic>[];
    final List<dynamic> minTemps =
        (json['temperature_2m_min'] as List<dynamic>?) ?? <dynamic>[];

    final List<DailyForecast> days = <DailyForecast>[];
    for (int index = 0; index < dates.length; index++) {
      final DateTime? date = DateTime.tryParse(dates[index] as String? ?? '');
      if (date == null) {
        continue;
      }
      days.add(
        DailyForecast(
          date: date,
          weatherCode: _valueAt(codes, index)?.toInt() ?? 0,
          maxTemp: _valueAt(maxTemps, index)?.toDouble() ?? 0,
          minTemp: _valueAt(minTemps, index)?.toDouble() ?? 0,
        ),
      );
    }
    return days;
  }

  static num? _valueAt(List<dynamic> values, int index) {
    if (index >= values.length) {
      return null;
    }
    final Object? value = values[index];
    return value is num ? value : null;
  }

  final DateTime date;
  final int weatherCode;
  final double maxTemp;
  final double minTemp;
}
