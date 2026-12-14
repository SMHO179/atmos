abstract final class AppConstants {
  static const String cityName = 'مشهد';
  static const double latitude = 36.2972;
  static const double longitude = 59.6067;
  static const String timezone = 'Asia/Tehran';

  static const int utcOffsetSeconds = 3 * 3600 + 30 * 60;

  static const String apiBaseUrl = 'https://api.open-meteo.com/v1/';
  static const int forecastDays = 7;
  static const int hourlyForecastCount = 24;

  static const String legacyWeatherCacheKey = 'atmos_weather_cache_v1';

  static String weatherCacheKeyFor(int cityId) =>
      'atmos_weather_cache_v1_$cityId';

  static const Duration cacheMaxAge = Duration(minutes: 10);
}
