import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/weather_exception.dart';
import '../models/city.dart';
import '../models/weather_bundle.dart';
import '../providers/app_providers.dart';
import '../router/app_router.dart';
import '../widgets/favorite_city_tile.dart';
import '../widgets/state_views.dart';

/// Screen 4: the cities saved in shared_preferences.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  Future<void> _openCity(
    BuildContext context,
    WidgetRef ref,
    City city,
  ) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final GoRouter router = GoRouter.of(context);
    messenger.showSnackBar(
      SnackBar(content: Text('Loading ${city.name}...')),
    );
    try {
      final WeatherBundle bundle =
          await ref.read(cityWeatherProvider(city).future);
      messenger.hideCurrentSnackBar();
      router.pushNamed(AppRoutes.detailsName, extra: bundle);
    } on WeatherException catch (error) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<City> favorites = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Saved cities')),
      body: SafeArea(
        child: favorites.isEmpty
            ? EmptyView(
                title: 'No saved cities yet',
                message:
                    'Search for a city on the home screen and tap "Save city" to keep it here.',
                actionLabel: 'Back to home',
                onAction: () => context.goNamed(AppRoutes.homeName),
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                itemCount: favorites.length,
                itemBuilder: (BuildContext context, int index) {
                  final City city = favorites[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: FavoriteCityTile(
                      city: city,
                      onOpen: () => _openCity(context, ref, city),
                      onRemove: () =>
                          ref.read(favoritesProvider.notifier).remove(city),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
