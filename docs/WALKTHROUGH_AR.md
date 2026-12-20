# شرح المشروع بالعربي (اقرا ده قبل الأسئلة)

## ١. الفكرة في خمس سطور

تطبيق طقس. المستخدم بيكتب اسمه ومدينته في شاشة الدخول، والبيانات دي بتتحفظ على
الجهاز نفسه (مفيش سيرفر). بعد كده بيدخل على الشاشة الرئيسية ويدور على أي مدينة،
التطبيق بيجيب إحداثياتها من Open-Meteo وبعدها بيجيب الطقس الحالي وتوقعات ٧ أيام.
بيقدر يحفظ المدينة في المفضلة، والمفضلة بتفضل موجودة بعد ما يقفل التطبيق ويفتحه
تاني.

## ٢. رحلة المستخدم بالترتيب

1. التطبيق بيفتح على `/home`. الـ guard بيشوف `auth.logged_in` في
   `shared_preferences`. لو `false` بيحوّله على `/login`.
2. في `LoginScreen` المستخدم بيكتب الاسم والمدينة، والـ `Form` بيتحقق منهم.
3. `AuthRepository.signIn()` بيكتب الاسم والمدينة و `logged_in = true` في
   `shared_preferences`، وبعدها بيغيّر `loggedIn` (وهو `ValueNotifier`).
4. `go_router` سامع على الـ `ValueNotifier` عن طريق `refreshListenable`، فبيعيد
   الـ `redirect` وبيوديه `/home` لوحده.
5. `HomeScreen` بيلاقي المدينة المحفوظة (`preferredCity`) ويعمل بحث أوتوماتيك.
6. `HomeWeatherNotifier.search()` بيحوّل الحالة لـ `AsyncLoading`، بينادي
   `WeatherService.searchCities()` (geocoding) وبعدها
   `WeatherService.fetchWeather()`، وبيرجع `WeatherBundle`.
7. الواجهة بتعرض: كارت كبير (`WeatherHeroCard`)، جريد ٤ مربعات
   (`WeatherMetricsGrid`)، وزرارين: "Save city" و "7-day".
8. زرار "7-day" بيعمل `context.pushNamed('details', extra: bundle)`، وشاشة
   التفاصيل بتقرا `state.extra` وبتعرض الـ ٧ أيام بـ `ListView.builder`.
9. زرار "Save city" بينادي `favoritesProvider.notifier.toggle(city)`، واللي
   بيحفظ في `shared_preferences` تحت المفتاح `favorites.cities`.
10. شاشة "Saved cities" بتقرا نفس القايمة، والضغط على مدينة بيجيب طقسها بـ
    `cityWeatherProvider(city)` وبعدها بيفتح التفاصيل.

## ٣. الملفات: إيه اللي فين

| الملف | بيعمل إيه |
|---|---|
| `lib/main.dart` | بيحمّل `SharedPreferences` مرة واحدة وبعدها بيشغّل `ProviderScope` |
| `lib/app.dart` | `MaterialApp.router` + الثيم + الراوتر |
| `lib/router/app_router.dart` | المسارات الأربعة + الـ `redirect` (الـ guard) |
| `lib/core/app_theme.dart` | كل الألوان والخطوط في `ThemeData` |
| `lib/core/validators.dart` | قواعد التحقق بتاعة الفورم |
| `lib/core/weather_codes.dart` | بيحوّل كود الطقس (WMO) لوصف وأيقونة |
| `lib/core/weather_exception.dart` | بيحوّل خطأ `dio` لرسالة مفهومة للمستخدم |
| `lib/models/` | `City`, `CurrentWeather`, `DailyForecast`, `WeatherBundle` + `fromJson` |
| `lib/services/weather_service.dart` | كل طلبات HTTP (dio) — مفيش `dio` في أي ويدجت |
| `lib/services/auth_repository.dart` | حفظ/مسح حالة الدخول |
| `lib/services/favorites_repository.dart` | حفظ/قراءة المدن المفضلة |
| `lib/providers/app_providers.dart` | كل الـ providers (dio, service, auth, favorites, weather) |
| `lib/screens/` | الشاشات الأربعة |
| `lib/widgets/` | الويدجت الصغيرة اللي بتتكرر |

## ٤. أسئلة متوقعة وأجوبتها

**ليه استخدمت go_router مش `Navigator.push`؟**
لأن التكليف طالبه. وكمان بيديني حاجة مفيش في `Navigator` العادي: `redirect`
اللي بيشتغل قبل أي تنقّل، فمقدرش أفتح `/home` وأنا مش مسجّل دخول.

**إزاي الـ guard شغال بالظبط؟**
في `lib/router/app_router.dart` فيه `redirect` بيرجع `'/login'` لو
`authRepository.isLoggedIn` بـ `false` والمستخدم رايح على أي شاشة تانية. ولما
المستخدم يسجّل دخول، الـ `ValueNotifier` اسمه `loggedIn` بيتغيّر، و`go_router`
سامع عليه عن طريق `refreshListenable: authRepository.loggedIn`، فبيعيد يشغّل
الـ `redirect` لوحده. مش أنا اللي بعمل `context.go('/home')`.

**إزاي البيانات بتتنقل من شاشة لشاشة؟**
عن طريق `extra`: `context.pushNamed('details', extra: bundle)` في
`home_screen.dart`، وفي الراوتر: `state.extra as WeatherBundle?`. مش بعمل طلب
تاني للـ API في شاشة التفاصيل، أنا بستخدم نفس البيانات اللي اتحمّلت.

**فين `dio`؟ وليه مش في الويدجت؟**
كله في `lib/services/weather_service.dart`. الويدجت مبيفتحش HTTP بنفسه؛ هو
بيقرا provider، والـ provider بينادي الـ service. الفايدة: لو الـ API اتغيّر،
بعدّل ملف واحد بس.

**إيه اللي بيحصل لو النت قطع؟**
`dio` بيرمي `DioException`، والـ `WeatherException.fromDio()` بتبص على نوع
الخطأ: `connectionError` → "No internet connection..."، `connectionTimeout` →
"The server took too long..."، `badResponse` → رسالة فيها كود السيرفر،
`statusCode == 429` → "Too many requests...". والرسالة بتظهر في `ErrorView`
ومعاها زرار "Try again" بينادي `_retry()`.

**إيه الفرق بين loading و error و empty؟**
الاتنين الأولانيين من `AsyncValue.when`: `loading` → `LoadingView`، `error` →
`ErrorView`. أما `empty` فمش خطأ: `search()` بترجع `null` لما الـ geocoding
مالقاش المدينة، والواجهة بتعرض `EmptyView` ("Search for a city"). يعني
"مفيش نتايج" ≠ "حصل خطأ".

**إزاي البيانات بتفضل بعد ما أقفل التطبيق؟**
`shared_preferences` ملف تخزين على الجهاز. المفاتيح: `auth.user_name`,
`auth.home_city`, `auth.logged_in`, `favorites.cities`. `FavoritesRepository`
بيحوّل قايمة المدن لـ JSON string ويحفظها بـ `setStringList`، و`load()`
بترجعها تاني في `build()` بتاع `FavoritesNotifier`.

**إيه الفرق بين `Notifier` و `AsyncNotifier` و `FutureProvider`؟**
`Notifier<List<City>>` = حالة عادية بتتغيّر بالكود (المفضلة).
`AsyncNotifier<WeatherBundle?>` = حالة بتيجي من عملية async وفيها loading/error
(البحث). `FutureProvider.family` = عملية async بتتحسب لكل باراميتر لوحده (طقس
مدينة واحدة في شاشة المفضلة).

**ليه Riverpod أصلاً؟**
التكليف قال إنه أعلى أولوية في الإضافات. وكمان بيفصل المنطق عن الواجهة:
الـ widget بيقرا `ref.watch(...)` وبس، والمنطق في الـ notifier. وبيخليني
اختبر الخدمات لوحدها.

**إزاي منعت الـ overflow على الشاشات الصغيرة؟**
كل شاشة قابلة للسكرول (`SingleChildScrollView` أو `ListView`)، والنصوص كلها
`maxLines` + `TextOverflow.ellipsis`، والكارت الكبير بيستخدم `Expanded` جوه
الـ `Row`، وفورم الدخول محدود بـ `maxWidth: 420` عشان ميبقاش عريض أوي على
التابلت.

**فين الـ Form والـ GlobalKey؟**
`login_screen.dart`: `final GlobalKey<FormState> _formKey` + `Form(key: _formKey)`
+ `TextFormField`، والتحقق في `_submit()` عن طريق `_formKey.currentState!.validate()`.
ونفس الفكرة في `city_search_form.dart` للبحث.

**إزاي الصور بتتحمّل؟**
`assets/images/` متسجّلة في `pubspec.yaml` تحت `assets:`، وبتتعرض بـ
`Image.asset('assets/images/logo.png')`. مش من النت.

**إزاي الثيم شغال؟**
`lib/core/app_theme.dart` فيه `AppTheme.light` بيرجّع `ThemeData` فيه الألوان
والـ `InputDecorationTheme` والـ `ElevatedButtonThemeData`. الويدجت بتاخد
`Theme.of(context)`، فلو غيّرت اللون الأساسي بيتغيّر في التطبيق كله.

**لو الدكتور قال "ضيف مدينة تانية في المفضلة"؟**
مفيش حاجة تتعمل أصلاً: زرار "Save city" بيشتغل على أي مدينة. لو قال "اعرض
المفضلة في الشاشة الرئيسية" هزوّد `Wrap` فوق الكارت بيقرا `favoritesProvider`.

**لو قال "خلي التوقعات ١٤ يوم"؟**
في `weather_service.dart` أغيّر `'forecast_days': 7` لـ `14`. مفيش أي حاجة تانية
محتاجة تتغير، الشاشة بتلف على اللي راجع بـ `ListView.builder`.

**لو قال "خليها دارك مود"؟**
هزوّد `AppTheme.dark` في `app_theme.dart`، و`themeMode` في `app.dart`، وأحفظ
الاختيار في `shared_preferences` زي ما عملت في المفضلة.

**مين اللي بيعمل الطلب للـ API؟**
`WeatherService`، واللي بيتم إنشاءه في `weatherServiceProvider` من `dioProvider`.
الـ `dioProvider` هو المكان الوحيد اللي فيه إعدادات `Dio` (timeouts).

## ٥. أوامر التشغيل

```bash
flutter pub get
flutter run
flutter test
flutter build apk --release
```

الـ APK بيطلع في `build/app/outputs/flutter-apk/app-release.apk`.
المهم: التطبيق محتاج إنترنت وقت العرض، لأن الطقس بييجي من Open-Meteo مباشرة.
