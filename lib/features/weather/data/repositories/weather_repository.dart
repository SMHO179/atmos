import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../models/weather_models.dart';
import '../services/weather_api_service.dart';

/// وضعیت نمایشدادنی هوا بههمراه زمان بهروزرسانی و منبع داده.
class WeatherSnapshot {
  const WeatherSnapshot({
    required this.data,
    required this.fetchedAt,
    required this.isCached,
    this.isRefreshing = false,
    this.refreshError,
  });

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
      data: data ?? this.data,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      isCached: isCached ?? this.isCached,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      refreshError:
          clearRefreshError ? null : refreshError ?? this.refreshError,
    );
  }
}

/// واسطهای میان سرویس آنلاین و حافظهٔ محلی.
class WeatherRepository {
  WeatherRepository({required this.api, required this.prefs});

  final WeatherApiService api;
  final SharedPreferences prefs;

  Future<WeatherSnapshot> fetchFresh() async {
    final raw = await api.fetchForecast();
    final data = WeatherData.fromApiJson(raw);
    final fetchedAt = DateTime.now().toUtc();

    // شکست در ذخیرهسازی نباید مانع نمایش هوا شود.
    try {
      await prefs.setString(
        AppConstants.weatherCacheKey,
        jsonEncode(<String, dynamic>{
          'fetched_at': fetchedAt.toIso8601String(),
          'payload': raw,
        }),
      );
    } catch (_) {
      // حافظهٔ محلی اختیاری است.
    }

    return WeatherSnapshot(data: data, fetchedAt: fetchedAt, isCached: false);
  }

  Future<WeatherSnapshot?> readCache() async {
    try {
      final text = prefs.getString(AppConstants.weatherCacheKey);
      if (text == null) return null;
      final decoded = jsonDecode(text);
      if (decoded is! Map) return null;

      final fetchedAt = DateTime.tryParse(decoded['fetched_at'] as String? ?? '');
      final payload = decoded['payload'];
      if (fetchedAt == null || payload == null) return null;

      return WeatherSnapshot(
        data: WeatherData.fromApiJson(payload),
        fetchedAt: fetchedAt.toUtc(),
        isCached: true,
      );
    } catch (_) {
      return null;
    }
  }
}
