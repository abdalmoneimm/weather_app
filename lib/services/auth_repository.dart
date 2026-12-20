import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the "who is using the app" state in shared_preferences.
///
/// [loggedIn] is a [ValueNotifier] so go_router can listen to it: when it
/// changes, the router re-runs its redirect and the guard sends the user to the
/// right screen without any manual navigation.
class AuthRepository {
  AuthRepository(this._preferences) {
    loggedIn.value = isLoggedIn;
  }

  final SharedPreferences _preferences;

  static const String _nameKey = 'auth.user_name';
  static const String _cityKey = 'auth.home_city';
  static const String _loggedInKey = 'auth.logged_in';

  final ValueNotifier<bool> loggedIn = ValueNotifier<bool>(false);

  bool get isLoggedIn => _preferences.getBool(_loggedInKey) ?? false;

  String get userName => _preferences.getString(_nameKey) ?? '';

  /// The city typed on the login form, used to pre-fill the search box.
  String get preferredCity => _preferences.getString(_cityKey) ?? '';

  Future<void> signIn({required String name, required String city}) async {
    await _preferences.setString(_nameKey, name.trim());
    await _preferences.setString(_cityKey, city.trim());
    await _preferences.setBool(_loggedInKey, true);
    loggedIn.value = true;
  }

  Future<void> signOut() async {
    await _preferences.setBool(_loggedInKey, false);
    loggedIn.value = false;
  }
}
