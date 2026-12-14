import 'package:flutter_test/flutter_test.dart';
import 'package:atmos/features/weather/data/models/weather_condition.dart';

void main() {
  const knownCodes = <int>[
    0,
    1,
    2,
    3,
    45,
    48,
    51,
    53,
    55,
    56,
    57,
    61,
    63,
    65,
    66,
    67,
    71,
    73,
    75,
    77,
    80,
    81,
    82,
    85,
    86,
    95,
    96,
    99,
  ];

  test('every documented WMO code has a Persian label and a visual', () {
    for (final code in knownCodes) {
      final condition = WeatherCondition.fromCode(code);
      expect(condition.label, isNotEmpty, reason: 'code $code');
      expect(
        condition.visual,
        isNot(WeatherVisual.unknown),
        reason: 'code $code',
      );
    }
  });

  test('groups related codes into the same visual category', () {
    expect(WeatherCondition.fromCode(1).visual, WeatherVisual.partlyCloudy);
    expect(WeatherCondition.fromCode(61).visual, WeatherVisual.rain);
    expect(WeatherCondition.fromCode(75).visual, WeatherVisual.snow);
    expect(WeatherCondition.fromCode(95).visual, WeatherVisual.thunderstorm);
  });

  test('unknown or missing codes fall back gracefully', () {
    expect(WeatherCondition.fromCode(null).label, 'وضعیت نامشخص');
    expect(WeatherCondition.fromCode(999).visual, WeatherVisual.unknown);
  });
}
