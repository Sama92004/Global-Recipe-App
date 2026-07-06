/// ==========================================================
/// AppConstants
/// General constants for the application: paths, API endpoints, etc.
/// ==========================================================
class AppConstants {
  AppConstants._();

  // ---------------- App Info ----------------
  static const String appName = 'Recipe App';

  // ---------------- REST API (TheMealDB) ----------------
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  static const String searchEndpoint = '$baseUrl/search.php?s=';
  static const String filterByCategoryEndpoint =
      '$baseUrl/filter.php?c=';
  static const String lookupByIdEndpoint = '$baseUrl/lookup.php?i=';
  static const String categoriesEndpoint = '$baseUrl/categories.php';
  static const String randomMealEndpoint = '$baseUrl/random.php';

  // ---------------- Shared Preferences Keys ----------------
  static const String prefKeyIsLoggedIn = 'is_logged_in';
  static const String prefKeyUserEmail = 'user_email';

  // ---------------- Durations ----------------
  static const Duration splashDuration = Duration(seconds: 2);
  static const Duration apiTimeout = Duration(seconds: 15);
}
