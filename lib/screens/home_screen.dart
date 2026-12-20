import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/weather_exception.dart';
import '../models/city.dart';
import '../models/weather_bundle.dart';
import '../providers/app_providers.dart';
import '../router/app_router.dart';
import '../widgets/city_search_form.dart';
import '../widgets/state_views.dart';
import '../widgets/weather_hero_card.dart';
import '../widgets/weather_metrics_grid.dart';

/// Screen 2: search a city and show its current weather.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _cityController = TextEditingController();
  String _lastQuery = '';

  @override
  void initState() {
    super.initState();
    // The city typed on the login form is searched straight away.
    final String savedCity = ref.read(authRepositoryProvider).preferredCity;
    if (savedCity.isEmpty) {
      return;
    }
    _cityController.text = savedCity;
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      if (mounted) {
        unawaited(_search(savedCity));
      }
    });
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    final String text = query.trim();
    if (text.isEmpty) {
      return;
    }
    FocusScope.of(context).unfocus();
    _lastQuery = text;
    await ref.read(homeWeatherProvider.notifier).search(text);
  }

  Future<void> _retry() => _search(_lastQuery);

  Future<void> _signOut() async {
    await ref.read(authRepositoryProvider).signOut();
  }

  @override
  Widget build(BuildContext context) {
    final String userName = ref.watch(authRepositoryProvider).userName;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Now'),
        actions: <Widget>[
          IconButton(
            onPressed: () => context.pushNamed(AppRoutes.favoritesName),
            tooltip: 'Saved cities',
            icon: const Icon(Icons.star_rounded),
          ),
          IconButton(
            onPressed: _signOut,
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (userName.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        'Hi $userName',
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  CitySearchForm(
                    formKey: _formKey,
                    controller: _cityController,
                    onSubmitted: _search,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Consumer(
                builder: (BuildContext context, WidgetRef ref, Widget? child) {
                  return ref.watch(homeWeatherProvider).when(
                        data: (WeatherBundle? bundle) {
                          if (bundle == null) {
                            return const EmptyView(
                              title: 'Search for a city',
                              message:
                                  'Type a city name above to see its current weather and 7-day forecast.',
                            );
                          }
                          return WeatherOverview(bundle: bundle);
                        },
                        loading: () => const LoadingView(
                          message: 'Loading the weather...',
                        ),
                        error: (Object error, StackTrace stackTrace) {
                          return ErrorView(
                            message: error is WeatherException
                                ? error.message
                                : 'Something went wrong. Please try again.',
                            onRetry: _retry,
                          );
                        },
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

/// The scrollable result area: hero card, metrics grid, then the two actions.
class WeatherOverview extends ConsumerWidget {
  const WeatherOverview({super.key, required this.bundle});

  final WeatherBundle bundle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<City> favorites = ref.watch(favoritesProvider);
    final bool isSaved = favorites.any(
      (City city) => city.matches(bundle.city),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: <Widget>[
        WeatherHeroCard(bundle: bundle),
        const SizedBox(height: 14),
        WeatherMetricsGrid(current: bundle.current),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () =>
                    ref.read(favoritesProvider.notifier).toggle(bundle.city),
                icon: Icon(
                  isSaved ? Icons.star_rounded : Icons.star_border_rounded,
                ),
                label: Text(isSaved ? 'Saved' : 'Save city'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => context.pushNamed(
                  AppRoutes.detailsName,
                  extra: bundle,
                ),
                icon: const Icon(Icons.calendar_month_rounded, size: 18),
                label: const Text('7-day'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
