import 'package:dio/dio.dart';

import '../../../../core/constants/app_constants.dart';

class WeatherFailure implements Exception {
  const WeatherFailure(this.message);

  final String message;

  @override
  String toString() => 'WeatherFailure: $message';
}

class WeatherApiService {
  WeatherApiService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: AppConstants.apiBaseUrl,
              connectTimeout: const Duration(seconds: 10),
              sendTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 12),
              responseType: ResponseType.json,
            ),
          );

  final Dio _dio;

  Future<Map<String, dynamic>> fetchForecast({
    required double latitude,
    required double longitude,
    required String timezone,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        'forecast',
        queryParameters: <String, dynamic>{
          'latitude': latitude,
          'longitude': longitude,
          'current': const <String>[
            'temperature_2m',
            'relative_humidity_2m',
            'apparent_temperature',
            'is_day',
            'weather_code',
            'wind_speed_10m',
            'uv_index',
            'visibility',
            'pressure_msl',
          ].join(','),
          'hourly': const <String>[
            'temperature_2m',
            'weather_code',
            'precipitation_probability',
          ].join(','),
          'daily': const <String>[
            'sunrise',
            'sunset',
            'weather_code',
            'temperature_2m_max',
            'temperature_2m_min',
            'precipitation_probability_max',
            'uv_index_max',
          ].join(','),
          'timezone': timezone,
          'forecast_days': AppConstants.forecastDays,
        },
      );

      final data = response.data;
      if (data is! Map) {
        throw const WeatherFailure('پاسخ سرویس هواشناسی معتبر نیست.');
      }
      return Map<String, dynamic>.from(data);
    } on DioException catch (error) {
      throw WeatherFailure(_messageFor(error));
    } on WeatherFailure {
      rethrow;
    } catch (_) {
      throw const WeatherFailure('دریافت اطلاعات هوا با خطا روبهرو شد.');
    }
  }

  static String _messageFor(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        return 'اتصال به اینترنت برقرار نیست.';
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode;
        if (status == 429) {
          return 'درخواستها بیش از حد مجاز است. کمی بعد دوباره تلاش کنید.';
        }
        return 'سرویس هواشناسی در دسترس نیست.';
      case DioExceptionType.cancel:
        return 'دریافت اطلاعات لغو شد.';
      case DioExceptionType.badCertificate:
        return 'اتصال امن به سرویس هواشناسی برقرار نشد.';
    }
  }
}
