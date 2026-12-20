import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/city.dart';

/// Saves the favourite cities as a list of JSON strings in shared_preferences,
/// so they are still there after the app is closed and reopened.
class FavoritesRepository {
  FavoritesRepository(this._preferences);

  final SharedPreferences _preferences;

  static const String _favoritesKey = 'favorites.cities';

  List<City> load() {
    final List<String> stored =
        _preferences.getStringList(_favoritesKey) ?? const <String>[];
    final List<City> cities = <City>[];
    for (final String item in stored) {
      try {
        final Object? decoded = jsonDecode(item);
        if (decoded is Map<String, dynamic>) {
          cities.add(City.fromJson(decoded));
        }
      } on FormatException {
        // A broken entry should not hide the rest of the list.
        continue;
      }
    }
    return cities;
  }

  Future<void> save(List<City> cities) async {
    final List<String> encoded = cities
        .map((City city) => jsonEncode(city.toJson()))
        .toList(growable: false);
    await _preferences.setStringList(_favoritesKey, encoded);
  }
}
