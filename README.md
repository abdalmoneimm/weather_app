# Weather Now — Flutter Final Project

A small Flutter app that shows the current weather and a 7-day forecast for any
city, keeps favourite cities on the device, and starts with a simple login form
that stays signed in after the app is restarted.

Built for the Flutter final project brief (multiple screens with `go_router` and
a route guard, responsive layouts, a validated form, `dio` networking in a
service class, `shared_preferences` local storage, `ThemeData`, local image
assets, and Riverpod as the state management extra).

---

## Screenshots

| Login | Home |
|---|---|
| ![Login](docs/screenshots/01-login.png) | ![Home](docs/screenshots/02-home.png) |

| 7-day forecast | Saved cities |
|---|---|
| ![Details](docs/screenshots/03-details.png) | ![Favorites](docs/screenshots/04-favorites.png) |

---

## App idea

The user signs in with a name and a city (both stored on the device only — there
is no backend). The app remembers the login, so the route guard lets the user
straight into the home screen next time. On the home screen the user searches
for a city; the app geocodes the name, loads the current weather and the 7-day
forecast, and shows a big "hero" card, a grid of extra numbers (feels like,
humidity, wind, condition) and two actions: save the city to favourites, or open
the full 7-day forecast. Saved cities live in `shared_preferences` and survive a
restart.

## API

[Open-Meteo](https://open-meteo.com/) — free, no API key and no sign-up.

| What | Endpoint |
|---|---|
| City name → coordinates | `https://geocoding-api.open-meteo.com/v1/search?name=Cairo&count=5` |
| Current weather + 7-day forecast | `https://api.open-meteo.com/v1/forecast?latitude=..&longitude=..&current=..&daily=..` |

Both are plain `GET` requests made with `dio` inside `WeatherService`.

## Packages used

| Package | Version | Why |
|---|---|---|
| `go_router` | ^14.6.1 | Mandatory navigation. Used for the 4 routes, data passing through `extra`, and the `redirect` guard. |
| `dio` | ^5.7.0 | Mandatory networking. One `Dio` instance with timeouts, wrapped by `WeatherService`. |
| `shared_preferences` | ^2.3.3 | Mandatory local storage: the login flag, the user name, the preferred city and the favourite cities. |
| `flutter_riverpod` | ^2.6.1 | State management (the brief's top-priority extra). Providers expose the services and the screen state. |
| `cupertino_icons` | ^1.0.8 | Default icon font shipped with `flutter create`. |

Dev dependencies: `flutter_test` and `flutter_lints`.

## State management: Riverpod, and how the data flows

* `sharedPreferencesProvider` — the `SharedPreferences` instance, loaded once in
  `main()` and injected with `overrideWithValue`.
* `dioProvider` — the single `Dio` client (timeouts configured).
* `weatherServiceProvider` — `WeatherService(dio)`. All HTTP lives here.
* `authRepositoryProvider` — `AuthRepository(prefs)`. Exposes a `ValueNotifier<bool>
  loggedIn`; `go_router` uses it as `refreshListenable`, so the guard re-runs
  whenever the user signs in or out.
* `favoritesProvider` — a `Notifier<List<City>>` that loads the saved cities from
  `shared_preferences` and writes them back on every change.
* `homeWeatherProvider` — an `AsyncNotifier<WeatherBundle?>` with one method,
  `search(city)`. It sets `AsyncLoading`, calls the service, and stores either the
  `WeatherBundle` (data state), `null` (no city found → empty state) or the thrown
  `WeatherException` (error state).
* `cityWeatherProvider` — a `FutureProvider.family` used by the favourites screen
  to load one saved city before opening its forecast.

Business logic stays in the notifiers and services; widgets only watch providers
and render.

## Where each requirement lives

| Requirement | Where |
|---|---|
| 3–4 screens | `lib/screens/` — `login_screen.dart`, `home_screen.dart`, `details_screen.dart`, `favorites_screen.dart` |
| `go_router` navigation | `lib/router/app_router.dart` |
| Route guard with `redirect` | `lib/router/app_router.dart` → `redirect:` + `refreshListenable` |
| Pass data screen → screen | Home → Details: `context.pushNamed(AppRoutes.detailsName, extra: bundle)` in `lib/screens/home_screen.dart`, read with `state.extra` in `lib/router/app_router.dart` |
| Row / Column / Stack / ListView.builder / GridView | `Row`: `weather_hero_card.dart`, `city_search_form.dart`; `Column`: all screens; `Stack`: `login_screen.dart`, `weather_hero_card.dart`; `ListView.builder`: `details_screen.dart`, `favorites_screen.dart`; `GridView`: `weather_metrics_grid.dart` |
| No overflow on small/large screens | Every screen scrolls (`SingleChildScrollView` / `ListView`), text uses `maxLines` + `TextOverflow.ellipsis`, the hero row uses `Expanded`, and the login form is capped at `maxWidth: 420` |
| Form + `TextFormField` + `GlobalKey<FormState>` | `login_screen.dart` (`_formKey`) and `city_search_form.dart` (`formKey`) |
| Clear validation messages | `lib/core/validators.dart` — "Please enter your name", "Enter a city name, for example Cairo", "Use letters only…" |
| `dio` calling a real API | `lib/services/weather_service.dart` |
| Model classes with `fromJson` | `lib/models/` — `city.dart`, `current_weather.dart`, `daily_forecast.dart`, `weather_bundle.dart` |
| API calls in a service, not in widgets | Only `WeatherService` touches `Dio`; widgets read providers (`lib/providers/app_providers.dart`) |
| Loading / error / empty states | `lib/widgets/state_views.dart`, switched with `AsyncValue.when` in `home_screen.dart` |
| Error handling by error type + retry | `lib/core/weather_exception.dart` (timeout / no connection / server error / 429), retry button in `ErrorView` calling `_retry()` |
| `shared_preferences` storage that survives restart | `lib/services/auth_repository.dart` (login) and `lib/services/favorites_repository.dart` (favourite cities) |
| `ThemeData` (no hard-coded colours in widgets) | `lib/core/app_theme.dart`; widgets use `Theme.of(context)` or `AppTheme` constants |
| Local images with `Image.asset` | `assets/images/backdrop.png`, `logo.png`, `empty_search.png`, registered in `pubspec.yaml` under `assets:` |
| Folder structure `screens/ widgets/ models/ services/ providers/` | `lib/` |
| Small reusable widgets, `const`, `super.key` | `lib/widgets/` (8 widgets), every constructor takes `super.key` |
| Private `_State` classes | `_LoginScreenState`, `_HomeScreenState` |
| Controllers disposed | `_LoginScreenState.dispose()`, `_HomeScreenState.dispose()` dispose their `TextEditingController`s |
| Naming conventions, no unused code | `flutter analyze` is clean apart from the SDK's own `material.dart` deprecation notice |

## Project structure

```
lib/
  main.dart                  # loads SharedPreferences, starts ProviderScope
  app.dart                   # MaterialApp.router + theme
  core/                      # theme, validators, weather-code map, exception
  models/                    # City, CurrentWeather, DailyForecast, WeatherBundle
  services/                  # WeatherService (dio), AuthRepository, FavoritesRepository
  providers/                 # all Riverpod providers
  router/                    # AppRoutes + GoRouter with the redirect guard
  screens/                   # login, home, details, favorites
  widgets/                   # small reusable widgets
assets/images/               # logo, backdrop, empty-state illustration
test/validators_test.dart    # unit tests for the form validators
```

## Get the APK without installing anything

The repository builds the APK on GitHub's servers, so no Flutter or Android
toolchain is needed on your machine:

1. Push the project to GitHub (see below), then open the repository page.
2. Click the **Actions** tab, then **Build release APK** in the left list.
3. Open the newest run (it starts by itself on every push to `main`).
4. Scroll to **Artifacts** at the bottom and download **weather-now-release-apk**.
5. Unzip it: inside is `app-release.apk`. Copy it to the phone and tap it to
   install (allow "install unknown apps" for the file manager once).

The workflow lives in `.github/workflows/build-apk.yml`. It runs
`flutter pub get`, `flutter analyze`, `flutter test` and
`flutter build apk --release` on `ubuntu-latest`, uploads the APK as an artifact,
and also attaches it to a GitHub release when a tag like `v1.0.0` is pushed.

## Run it locally (optional)

Only needed if you want to change the code:

```bash
flutter pub get
flutter run                     # on a connected phone or emulator
flutter test                    # 7 unit tests
flutter build apk --release     # build/app/outputs/flutter-apk/app-release.apk
```

The release APK is signed with the debug key, which is enough to install it on a
phone for the demo. `android.permission.INTERNET` is declared in
`android/app/src/main/AndroidManifest.xml`.

## Notes

* The login is local only on purpose: the brief asks for a route guard, not for a
  backend, so the form writes to `shared_preferences` and the guard reads it.
* If the network is off, the home screen shows the error message for that error
  type and a "Try again" button; if the city does not exist, it shows the empty
  state instead.
