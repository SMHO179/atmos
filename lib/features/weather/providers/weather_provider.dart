import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../data/repositories/weather_repository.dart';
import '../data/services/weather_api_service.dart';

final weatherApiServiceProvider = Provider<WeatherApiService>(
  (ref) => WeatherApiService(),
);

final weatherRepositoryProvider = Provider<WeatherRepository>(
  (ref) => WeatherRepository(
    api: ref.watch(weatherApiServiceProvider),
    prefs: ref.watch(sharedPreferencesProvider),
  ),
);

/// SharedPreferences قبل از اجرای برنامه تزریق میشود.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('SharedPreferences must be overridden'),
);

final weatherProvider =
    AsyncNotifierProvider<WeatherNotifier, WeatherSnapshot>(
  WeatherNotifier.new,
  // در Riverpod 3 خطاها بهصورت خودکار retry میشوند؛ اینجا خواسته نمیشود.
  retry: (_, _) => null,
);

class WeatherNotifier extends AsyncNotifier<WeatherSnapshot> {
  bool _refreshing = false;

  @override
  Future<WeatherSnapshot> build() async {
    final repository = ref.watch(weatherRepositoryProvider);
    final cached = await repository.readCache();
    if (cached != null) {
      final age = DateTime.now().toUtc().difference(cached.fetchedAt);
      if (age < AppConstants.cacheMaxAge) return cached;
    }

    try {
      return await repository.fetchFresh();
    } catch (_) {
      if (cached != null) return cached;
      rethrow;
    }
  }

  /// تنها درخواست صریح کاربر (کشیدن صفحه یا دکمهٔ بهروزرسانی) اجرا میشود.
  Future<void> refresh() async {
    final current = state.value;
    if (_refreshing || current == null) return;
    _refreshing = true;
    state = AsyncData(
      current.copyWith(isRefreshing: true, clearRefreshError: true),
    );

    try {
      final fresh = await ref.read(weatherRepositoryProvider).fetchFresh();
      state = AsyncData(fresh);
    } catch (error) {
      final message = error is WeatherFailure
          ? error.message
          : 'بهروزرسانی اطلاعات هوا ممکن نشد.';
      state = AsyncData(
        current.copyWith(isRefreshing: false, refreshError: message),
      );
    } finally {
      _refreshing = false;
    }
  }
}
