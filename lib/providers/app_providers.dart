import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/city.dart';
import '../models/weather_bundle.dart';
import '../services/auth_repository.dart';
import '../services/favorites_repository.dart';
import '../services/weather_service.dart';

/// Overridden with the real instance in `main()` before the app starts.
final Provider<SharedPreferences> sharedPreferencesProvider =
    Provider<SharedPreferences>(
  (Ref ref) => throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main()',
  ),
);

/// One Dio instance for the whole app, with timeouts so a dead connection
/// fails with a clear message instead of spinning forever.
final Provider<Dio> dioProvider = Provider<Dio>((Ref ref) {
  final Dio dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      responseType: ResponseType.json,
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

final Provider<WeatherService> weatherServiceProvider =
    Provider<WeatherService>((Ref ref) {
  return WeatherService(ref.watch(dioProvider));
});

final Provider<AuthRepository> authRepositoryProvider =
    Provider<AuthRepository>((Ref ref) {
  final AuthRepository repository =
      AuthRepository(ref.watch(sharedPreferencesProvider));
  ref.onDispose(repository.loggedIn.dispose);
  return repository;
});

final Provider<FavoritesRepository> favoritesRepositoryProvider =
    Provider<FavoritesRepository>((Ref ref) {
  return FavoritesRepository(ref.watch(sharedPreferencesProvider));
});

/// The saved cities. Any screen that watches this rebuilds when a city is
/// added or removed.
class FavoritesNotifier extends Notifier<List<City>> {
  @override
  List<City> build() => ref.watch(favoritesRepositoryProvider).load();

  bool contains(City city) => state.any((City item) => item.matches(city));

  Future<void> toggle(City city) async {
    final List<City> next = <City>[...state];
    if (contains(city)) {
      next.removeWhere((City item) => item.matches(city));
    } else {
      next.add(city);
    }
    await _save(next);
  }

  Future<void> remove(City city) async {
    final List<City> next = <City>[...state]
      ..removeWhere((City item) => item.matches(city));
    await _save(next);
  }

  Future<void> _save(List<City> cities) async {
    state = List<City>.unmodifiable(cities);
    await ref.read(favoritesRepositoryProvider).save(cities);
  }
}

final NotifierProvider<FavoritesNotifier, List<City>> favoritesProvider =
    NotifierProvider<FavoritesNotifier, List<City>>(FavoritesNotifier.new);

/// The weather shown on the home screen.
///
/// `null` means "nothing to show yet" (the empty state), an [AsyncLoading]
/// state is the spinner and an [AsyncError] carries the [WeatherException]
/// message plus the retry button.
class HomeWeatherNotifier extends AutoDisposeAsyncNotifier<WeatherBundle?> {
  String _lastQuery = '';

  String get lastQuery => _lastQuery;

  @override
  Future<WeatherBundle?> build() async => null;

  Future<void> search(String query) async {
    final String text = query.trim();
    if (text.isEmpty) {
      return;
    }
    _lastQuery = text;
    state = const AsyncLoading<WeatherBundle?>();

    state = await AsyncValue.guard<WeatherBundle?>(() async {
      final WeatherService service = ref.read(weatherServiceProvider);
      final List<City> cities = await service.searchCities(text);
      if (cities.isEmpty) {
        // No city matched: the screen shows the empty state.
        return null;
      }
      return service.fetchWeather(cities.first);
    });
  }
}

final AutoDisposeAsyncNotifierProvider<HomeWeatherNotifier, WeatherBundle?>
    homeWeatherProvider =
    AsyncNotifierProvider.autoDispose<HomeWeatherNotifier, WeatherBundle?>(
  HomeWeatherNotifier.new,
);

/// Used by the favourites screen to load one city before opening its details.
final FutureProviderFamily<WeatherBundle, City> cityWeatherProvider =
    FutureProvider.family<WeatherBundle, City>((Ref ref, City city) {
  return ref.watch(weatherServiceProvider).fetchWeather(city);
});
