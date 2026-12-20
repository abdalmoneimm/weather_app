import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/weather_codes.dart';
import '../models/daily_forecast.dart';

/// One row in the 7-day list on the details screen.
class ForecastDayTile extends StatelessWidget {
  const ForecastDayTile({
    super.key,
    required this.day,
    required this.isToday,
  });

  final DailyForecast day;
  final bool isToday;

  static const List<String> _weekdays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const List<String> _months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final WeatherInfo info = WeatherCodes.describe(day.weatherCode);
    final String dayName = isToday ? 'Today' : _weekdays[day.date.weekday - 1];
    final String dateLabel = '${day.date.day} ${_months[day.date.month - 1]}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: <Widget>[
          Icon(info.icon, color: AppTheme.primary, size: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(dayName, style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  '${info.description} · $dateLabel',
                  style: theme.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${day.maxTemp.round()}°',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(width: 6),
          Text(
            '${day.minTemp.round()}°',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
