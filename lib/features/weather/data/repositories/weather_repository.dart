import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../cities/data/models/city.dart';
import '../models/weather_models.dart';
import '../services/weather_api_service.dart';

class WeatherSnapshot {
  const WeatherSnapshot({
    required this.city,
    required this.data,
    required this.fetchedAt,
    required this.isCached,
    this.isRefreshing = false,
    this.refreshError,
  });

  final City city;
  final WeatherData data;
  final DateTime fetchedAt;
  final bool isCached;
  final bool isRefreshing;
  final String? refreshError;

  WeatherSnapshot copyWith({
    WeatherData? data,
    DateTime? fetchedAt,
    bool? isCached,
    bool? isRefreshing,
    String? refreshError,
    bool clearRefreshError = false,
  }) {
    return WeatherSnapshot(
      city: city,
      data: data ?? this.data,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      isCached: isCached ?? this.isCached,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      refreshError: clearRefreshError
          ? null
          : refreshError ?? this.refreshError,
    );
  }
}

class WeatherRepository {
  WeatherRepository({required this.api, required this.prefs});

  final WeatherApiService api;
  final SharedPreferences prefs;

  Future<WeatherSnapshot> fetchFresh({required City city}) async {
    final raw = await api.fetchForecast(
      latitude: city.latitude,
      longitude: city.longitude,
      timezone: city.timezone,
    );
    final data = WeatherData.fromApiJson(raw);
    final fetchedAt = DateTime.now().toUtc();

    try {
      await prefs.setString(
        AppConstants.weatherCacheKeyFor(city.id),
        jsonEncode(<String, dynamic>{
          'fetched_at': fetchedAt.toIso8601String(),
          'city': city.toJson(),
          'payload': raw,
        }),
      );
    } catch (_) {}

    return WeatherSnapshot(
      city: city,
      data: data,
      fetchedAt: fetchedAt,
      isCached: false,
    );
  }

  Future<WeatherSnapshot?> readCache({required City city}) async {
    try {
      final text =
          prefs.getString(AppConstants.weatherCacheKeyFor(city.id)) ??
          (city == City.mashhad
              ? prefs.getString(AppConstants.legacyWeatherCacheKey)
              : null);
      if (text == null) return null;
      final decoded = jsonDecode(text);
      if (decoded is! Map) return null;

      final fetchedAt = DateTime.tryParse(
        decoded['fetched_at'] as String? ?? '',
      );
      final payload = decoded['payload'];
      if (fetchedAt == null || payload == null) return null;

      return WeatherSnapshot(
        city: city,
        data: WeatherData.fromApiJson(payload),
        fetchedAt: fetchedAt.toUtc(),
        isCached: true,
      );
    } catch (_) {
      return null;
    }
  }
}
