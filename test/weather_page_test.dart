import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atmos/core/providers/preferences_provider.dart';
import 'package:atmos/features/cities/data/models/city.dart';
import 'package:atmos/features/weather/data/models/weather_models.dart';
import 'package:atmos/features/weather/data/repositories/weather_repository.dart';
import 'package:atmos/features/weather/providers/weather_provider.dart';
import 'package:atmos/main.dart';

class _FakeWeatherNotifier extends WeatherNotifier {
  _FakeWeatherNotifier(this.snapshot);

  final WeatherSnapshot snapshot;

  @override
  Future<WeatherSnapshot> build() async => snapshot;
}

void main() {
  testWidgets('the main weather screen renders all sections', (tester) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();

    final data = WeatherData.fromApiJson(<String, dynamic>{
      'utc_offset_seconds': 12600,
      'current': <String, dynamic>{
        'time': '2026-12-13T17:30',
        'temperature_2m': 4.1,
        'apparent_temperature': 0.8,
        'relative_humidity_2m': 51,
        'wind_speed_10m': 3.5,
        'uv_index': 2.7,
        'weather_code': 0,
        'is_day': 0,
      },
      'hourly': <String, dynamic>{
        'time': <String>['2026-12-13T17:00', '2026-12-13T18:00'],
        'temperature_2m': <double>[4, 3],
        'weather_code': <int>[0, 2],
        'precipitation_probability': <int>[0, 20],
      },
      'daily': <String, dynamic>{
        'time': <String>['2026-12-13', '2026-12-14'],
        'weather_code': <int>[0, 3],
        'temperature_2m_max': <double>[8, 9],
        'temperature_2m_min': <double>[-3, -2],
        'precipitation_probability_max': <int>[0, 20],
      },
    });
    final snapshot = WeatherSnapshot(
      city: City.mashhad,
      data: data,
      fetchedAt: DateTime.utc(2026, 12, 13, 17, 35),
      isCached: false,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          weatherProvider.overrideWith(() => _FakeWeatherNotifier(snapshot)),
        ],
        child: const AtmosApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('مشهد'), findsOneWidget);
    expect(find.text('آسمان صاف'), findsOneWidget);
    expect(find.text('پیشبینی ساعتی'), findsOneWidget);
    expect(find.text('پیشبینی هفتگی'), findsOneWidget);
    expect(find.text('امروز'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
