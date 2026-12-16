import 'package:flutter_test/flutter_test.dart';
import 'package:atmos/features/weather/data/models/weather_models.dart';

Map<String, dynamic> _payload() {
  final times = <String>[];
  final temperatures = <double>[];
  for (var day = 13; day <= 14; day++) {
    for (var hour = 0; hour < 24; hour++) {
      times.add(
        '2026-12-${day.toString().padLeft(2, '0')}T'
        '${hour.toString().padLeft(2, '0')}:00',
      );
      temperatures.add(hour.toDouble());
    }
  }

  return <String, dynamic>{
    'utc_offset_seconds': 12600,
    'current': <String, dynamic>{
      'time': '2026-12-13T17:30',
      'interval': 900,
      'temperature_2m': 4.1,
      'apparent_temperature': 0.8,
      'relative_humidity_2m': 51,
      'wind_speed_10m': 3.5,
      'uv_index': 0.0,
      'visibility': 48260.0,
      'pressure_msl': 1017.4,
      'weather_code': 0,
      'is_day': 0,
    },
    'hourly': <String, dynamic>{
      'time': times,
      'temperature_2m': temperatures,
      'weather_code': List<int>.filled(48, 3),
      'precipitation_probability': List<int>.filled(48, 20),
    },
    'daily': <String, dynamic>{
      'time': <String>[
        '2026-12-13',
        '2026-12-14',
        '2026-12-15',
        '2026-12-16',
        '2026-12-17',
        '2026-12-18',
        '2026-12-19',
      ],
      'sunrise': <String>[
        '2026-12-13T06:35',
        '2026-12-14T06:36',
        '2026-12-15T06:36',
        '2026-12-16T06:37',
        '2026-12-17T06:37',
        '2026-12-18T06:38',
        '2026-12-19T06:38',
      ],
      'sunset': <String>[
        '2026-12-13T16:16',
        '2026-12-14T16:16',
        '2026-12-15T16:17',
        '2026-12-16T16:17',
        '2026-12-17T16:18',
        '2026-12-18T16:19',
        '2026-12-19T16:20',
      ],
      'weather_code': <int>[3, 3, 61, 1, 61, 61, 45],
      'temperature_2m_max': <double>[8.1, 9.6, 12.3, 10.5, 11.4, 9.8, 7.2],
      'temperature_2m_min': <double>[-2.9, -2.6, 1.8, -2.1, -2.5, 1.6, -2.1],
      'precipitation_probability_max': <int?>[0, 3, 8, 3, 58, 88, null],
      'uv_index_max': <double>[3.15, 2.7, 2.85, 3.1, 3.05, 2.8, 1.2],
    },
  };
}

void main() {
  group('WeatherData.fromApiJson', () {
    test('parses current, hourly and daily values safely', () {
      final data = WeatherData.fromApiJson(_payload());

      expect(data.utcOffsetSeconds, 12600);
      expect(data.current.temperature, 4.1);
      expect(data.current.feelsLike, 0.8);
      expect(data.current.humidity, 51);
      expect(data.current.windSpeed, 3.5);
      expect(data.current.uvIndex, 0);
      expect(data.current.visibility, 48260);
      expect(data.current.pressure, 1017.4);
      expect(data.current.weatherCode, 0);
      expect(data.current.isDay, false);
      expect(data.currentTime, DateTime.utc(2026, 12, 13, 17, 30));

      expect(data.hourly, hasLength(48));
      expect(data.daily, hasLength(7));
      expect(data.daily.first.maxTemperature, 8.1);
      expect(data.daily.first.minTemperature, -2.9);
      expect(data.daily.first.precipitationProbability, 0);
      expect(data.daily.first.sunrise, DateTime.utc(2026, 12, 13, 6, 35));
      expect(data.daily.first.sunset, DateTime.utc(2026, 12, 13, 16, 16));
      expect(data.daily.last.precipitationProbability, isNull);
    });

    test('upcoming hours start at the current hour and are limited to 24', () {
      final data = WeatherData.fromApiJson(_payload());
      final hours = data.upcomingHours();

      expect(hours, hasLength(24));
      expect(hours.first.time, DateTime.utc(2026, 12, 13, 17));
      expect(hours.last.time, DateTime.utc(2026, 12, 14, 16));
      expect(hours.first.temperature, 17);
    });

    test('tolerates missing arrays and invalid optional values', () {
      final data = WeatherData.fromApiJson(<String, dynamic>{
        'current': <String, dynamic>{
          'temperature_2m': 12,
          'relative_humidity_2m': 180,
          'uv_index': -4,
          'wind_speed_10m': 'not-a-number',
          'weather_code': null,
        },
      });

      expect(data.current.temperature, 12);
      expect(data.current.humidity, 100);
      expect(data.current.uvIndex, 0);
      expect(data.current.windSpeed, isNull);
      expect(data.current.weatherCode, isNull);
      expect(data.hourly, isEmpty);
      expect(data.daily, isEmpty);
      expect(data.upcomingHours(), isEmpty);
      expect(data.utcOffsetSeconds, 12600);
    });

    test('rejects a response without a valid current temperature', () {
      expect(
        () => WeatherData.fromApiJson(<String, dynamic>{
          'current': <String, dynamic>{'temperature_2m': 'bad'},
        }),
        throwsFormatException,
      );
      expect(
        () => WeatherData.fromApiJson(<String, dynamic>{}),
        throwsFormatException,
      );
    });
  });
}
