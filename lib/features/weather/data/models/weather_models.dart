import 'dart:math' as math;

import '../../../../core/constants/app_constants.dart';

class CurrentWeather {
  const CurrentWeather({
    required this.temperature,
    required this.time,
    this.feelsLike,
    this.humidity,
    this.windSpeed,
    this.uvIndex,
    this.visibility,
    this.pressure,
    this.weatherCode,
    this.isDay = true,
  });

  final double temperature;
  final DateTime? time;
  final double? feelsLike;
  final int? humidity;
  final double? windSpeed;
  final double? uvIndex;
  final double? visibility;
  final double? pressure;
  final int? weatherCode;
  final bool isDay;
}

class HourlyWeather {
  const HourlyWeather({
    required this.time,
    required this.temperature,
    this.weatherCode,
    this.precipitationProbability,
  });

  final DateTime time;
  final double temperature;
  final int? weatherCode;
  final int? precipitationProbability;
}

class DailyWeather {
  const DailyWeather({
    required this.date,
    this.sunrise,
    this.sunset,
    this.weatherCode,
    this.maxTemperature,
    this.minTemperature,
    this.precipitationProbability,
    this.uvIndexMax,
  });

  final DateTime date;
  final DateTime? sunrise;
  final DateTime? sunset;
  final int? weatherCode;
  final double? maxTemperature;
  final double? minTemperature;
  final int? precipitationProbability;
  final double? uvIndexMax;
}

class WeatherData {
  const WeatherData({
    required this.current,
    required this.hourly,
    required this.daily,
    required this.utcOffsetSeconds,
    this.currentTime,
  });

  final CurrentWeather current;
  final List<HourlyWeather> hourly;
  final List<DailyWeather> daily;
  final int utcOffsetSeconds;
  final DateTime? currentTime;

  factory WeatherData.fromApiJson(Object? json) {
    final root = _asMap(json);
    final currentMap = _asMap(root['current']);
    final temperature = _double(currentMap, 'temperature_2m');
    if (temperature == null || !temperature.isFinite) {
      throw const FormatException('پاسخ هواشناسی فاقد دمای فعلی است');
    }

    final hourlyMap = _asMap(root['hourly']);
    final dailyMap = _asMap(root['daily']);

    return WeatherData(
      current: CurrentWeather(
        temperature: temperature,
        time: _parseTime(currentMap['time']),
        feelsLike: _double(currentMap, 'apparent_temperature'),
        humidity: _clampInt(_int(currentMap, 'relative_humidity_2m'), 0, 100),
        windSpeed: _clampDouble(_double(currentMap, 'wind_speed_10m'), 0, 500),
        uvIndex: _clampDouble(_double(currentMap, 'uv_index'), 0, 20),
        visibility: _clampDouble(_double(currentMap, 'visibility'), 0, 200000),
        pressure: _clampDouble(_double(currentMap, 'pressure_msl'), 800, 1100),
        weatherCode: _int(currentMap, 'weather_code'),
        isDay: _int(currentMap, 'is_day') == 1,
      ),
      currentTime: _parseTime(currentMap['time']),
      hourly: _parseHourly(hourlyMap),
      daily: _parseDaily(dailyMap),
      utcOffsetSeconds:
          _int(root, 'utc_offset_seconds') ?? AppConstants.utcOffsetSeconds,
    );
  }

  List<HourlyWeather> upcomingHours([
    int limit = AppConstants.hourlyForecastCount,
  ]) {
    if (hourly.isEmpty) return const <HourlyWeather>[];

    final anchor =
        currentTime ??
        DateTime.now().toUtc().add(Duration(seconds: utcOffsetSeconds));
    final start = DateTime.utc(
      anchor.year,
      anchor.month,
      anchor.day,
      anchor.hour,
    );
    final index = hourly.indexWhere((hour) => !hour.time.isBefore(start));
    if (index < 0) return const <HourlyWeather>[];
    return hourly.skip(index).take(limit).toList();
  }

  static List<HourlyWeather> _parseHourly(Map<String, dynamic> map) {
    final times = _asList(map['time']);
    final temperatures = _asList(map['temperature_2m']);
    final codes = _asList(map['weather_code']);
    final precipitations = _asList(map['precipitation_probability']);
    final count = math.min(times.length, temperatures.length);

    final result = <HourlyWeather>[];
    for (var i = 0; i < count; i++) {
      final time = _parseTime(times[i]);
      final temperature = _asFiniteDouble(temperatures[i]);
      if (time == null || temperature == null) continue;
      result.add(
        HourlyWeather(
          time: time,
          temperature: temperature,
          weatherCode: _asInt(i < codes.length ? codes[i] : null),
          precipitationProbability: _clampInt(
            _asInt(i < precipitations.length ? precipitations[i] : null),
            0,
            100,
          ),
        ),
      );
    }
    return result;
  }

  static List<DailyWeather> _parseDaily(Map<String, dynamic> map) {
    final dates = _asList(map['time']);
    final sunrises = _asList(map['sunrise']);
    final sunsets = _asList(map['sunset']);
    final codes = _asList(map['weather_code']);
    final maxima = _asList(map['temperature_2m_max']);
    final minima = _asList(map['temperature_2m_min']);
    final probabilities = _asList(map['precipitation_probability_max']);
    final uvMaxima = _asList(map['uv_index_max']);
    final count = dates.length;

    final result = <DailyWeather>[];
    for (var i = 0; i < count; i++) {
      final date = _parseTime(dates[i]);
      if (date == null) continue;
      result.add(
        DailyWeather(
          date: date,
          sunrise: _parseTime(i < sunrises.length ? sunrises[i] : null),
          sunset: _parseTime(i < sunsets.length ? sunsets[i] : null),
          weatherCode: _asInt(i < codes.length ? codes[i] : null),
          maxTemperature: _asFiniteDouble(i < maxima.length ? maxima[i] : null),
          minTemperature: _asFiniteDouble(i < minima.length ? minima[i] : null),
          precipitationProbability: _clampInt(
            _asInt(i < probabilities.length ? probabilities[i] : null),
            0,
            100,
          ),
          uvIndexMax: _clampDouble(
            _asFiniteDouble(i < uvMaxima.length ? uvMaxima[i] : null),
            0,
            20,
          ),
        ),
      );
    }
    return result;
  }

  static Map<String, dynamic> _asMap(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  static List<dynamic> _asList(Object? value) =>
      value is List ? value : <dynamic>[];

  static double? _double(Map<String, dynamic> map, String key) =>
      _asFiniteDouble(map[key]);

  static double? _asFiniteDouble(Object? value) {
    if (value is num) return value.isFinite ? value.toDouble() : null;
    if (value is String) return double.tryParse(value);
    return null;
  }

  static int? _int(Map<String, dynamic> map, String key) => _asInt(map[key]);

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.isFinite ? value.round() : null;
    if (value is String) return int.tryParse(value);
    return null;
  }

  static DateTime? _parseTime(Object? value) {
    if (value is! String || value.isEmpty) return null;
    final normalized = value.length == 10 ? '${value}T00:00:00Z' : '${value}Z';
    return DateTime.tryParse(normalized);
  }

  static int? _clampInt(int? value, int min, int max) =>
      value?.clamp(min, max).toInt();

  static double? _clampDouble(double? value, double min, double max) =>
      value?.clamp(min, max).toDouble();
}
