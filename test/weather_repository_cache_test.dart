import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atmos/core/constants/app_constants.dart';
import 'package:atmos/features/weather/data/repositories/weather_repository.dart';
import 'package:atmos/features/weather/data/services/weather_api_service.dart';

Future<WeatherRepository> _repository() async => WeatherRepository(
      api: WeatherApiService(),
      prefs: await SharedPreferences.getInstance(),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('reads the last successful response from the cache', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      AppConstants.weatherCacheKey: jsonEncode(<String, dynamic>{
        'fetched_at': '2026-12-13T17:30:00.000Z',
        'payload': <String, dynamic>{
          'current': <String, dynamic>{
            'time': '2026-12-13T17:15',
            'temperature_2m': 4.1,
            'weather_code': 0,
          },
        },
      }),
    });

    final snapshot = await (await _repository()).readCache();

    expect(snapshot, isNotNull);
    expect(snapshot!.data.current.temperature, 4.1);
    expect(snapshot.fetchedAt, DateTime.utc(2026, 12, 13, 17, 30));
    expect(snapshot.isCached, true);
  });

  test('ignores a broken cache entry', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      AppConstants.weatherCacheKey: 'not-json',
    });
    expect(await (await _repository()).readCache(), isNull);
  });
}
