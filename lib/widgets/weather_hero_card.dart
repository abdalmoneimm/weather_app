import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/weather_codes.dart';
import '../models/weather_bundle.dart';

/// The big card at the top of the home and details screens. A Stack puts the
/// background image, a gradient overlay and the text on top of each other.
class WeatherHeroCard extends StatelessWidget {
  const WeatherHeroCard({super.key, required this.bundle});

  final WeatherBundle bundle;

  @override
  Widget build(BuildContext context) {
    final WeatherInfo info = WeatherCodes.describe(bundle.current.weatherCode);
    const TextStyle whiteTitle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: Colors.white,
    );
    const TextStyle whiteSubtitle = TextStyle(
      fontSize: 13,
      color: Color(0xD9FFFFFF),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: Image.asset(
              'assets/images/backdrop.png',
              fit: BoxFit.cover,
            ),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: AppTheme.heroOverlay),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.place_rounded,
                      size: 18,
                      color: Color(0xD9FFFFFF),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        bundle.city.label,
                        style: whiteTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      '${bundle.current.temperature.round()}°',
                      style: const TextStyle(
                        fontSize: 54,
                        height: 1,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              info.description,
                              style: whiteTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Feels like ${bundle.current.feelsLike.round()}°C',
                              style: whiteSubtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(info.icon, size: 46, color: Colors.white),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  bundle.current.time.isEmpty
                      ? 'Open-Meteo'
                      : 'Updated ${bundle.current.time.replaceFirst('T', ' ')}',
                  style: whiteSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
