import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/weather_bundle.dart';
import '../router/app_router.dart';
import '../widgets/forecast_day_tile.dart';
import '../widgets/state_views.dart';
import '../widgets/weather_hero_card.dart';

/// Screen 3: the 7-day forecast.
///
/// The [WeatherBundle] is not fetched again here: the home screen passes the
/// object it already loaded through go_router's `extra`.
class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.bundle});

  final WeatherBundle? bundle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final WeatherBundle? data = bundle;

    if (data == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Forecast')),
        body: EmptyView(
          title: 'No forecast to show',
          message:
              'Open this screen from the home screen after searching for a city.',
          actionLabel: 'Back to home',
          onAction: () => context.goNamed(AppRoutes.homeName),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          data.city.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
              child: WeatherHeroCard(bundle: data),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 8),
              child: Row(
                children: <Widget>[
                  Text('7-day forecast', style: theme.textTheme.titleMedium),
                  const Spacer(),
                  Text(
                    '${data.daily.length} days',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Expanded(
              child: data.daily.isEmpty
                  ? const EmptyView(
                      title: 'No daily data',
                      message:
                          'The weather server did not send a forecast for this city.',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      itemCount: data.daily.length,
                      itemBuilder: (BuildContext context, int index) {
                        return ForecastDayTile(
                          day: data.daily[index],
                          isToday: index == 0,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
