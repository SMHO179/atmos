import 'package:dio/dio.dart';

import '../../../../core/constants/app_constants.dart';
import '../models/city.dart';

class CitySearchFailure implements Exception {
  const CitySearchFailure(this.message);

  final String message;

  @override
  String toString() => 'CitySearchFailure: $message';
}

class CitySearchService {
  CitySearchService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://geocoding-api.open-meteo.com/v1/',
              connectTimeout: const Duration(seconds: 8),
              sendTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 10),
              responseType: ResponseType.json,
            ),
          );

  final Dio _dio;

  Future<List<City>> search(String query, {CancelToken? cancelToken}) async {
    final name = query.trim();
    if (name.length < 2) return const <City>[];

    try {
      final response = await _dio.get<dynamic>(
        'search',
        queryParameters: <String, dynamic>{
          'name': name,
          'count': 8,
          'language': 'fa',
          'format': 'json',
        },
        cancelToken: cancelToken,
      );

      final data = response.data;
      if (data is! Map) {
        throw const CitySearchFailure('پاسخ جستجوی شهر معتبر نیست.');
      }
      final results = data['results'];
      if (results is! List) return const <City>[];

      final cities = <City>[];
      final seenIds = <int>{};
      for (final item in results) {
        final city = parseResult(item);
        if (city == null || !seenIds.add(city.id)) continue;
        cities.add(city);
      }

      cities.sort((a, b) {
        final rankA = a.country == 'ایران' ? 0 : 1;
        final rankB = b.country == 'ایران' ? 0 : 1;
        final rank = rankA.compareTo(rankB);
        return rank != 0 ? rank : a.name.compareTo(b.name);
      });
      return cities;
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel) return const <City>[];
      throw CitySearchFailure(_messageFor(error));
    } on CitySearchFailure {
      rethrow;
    } catch (_) {
      throw const CitySearchFailure('جستجوی شهر با خطا روبهرو شد.');
    }
  }

  static City? parseResult(Object? value) {
    if (value is! Map) return null;
    final patch = Map<String, dynamic>.from(value);
    patch.putIfAbsent('timezone', () => AppConstants.timezone);
    patch.putIfAbsent('country', () => '');
    patch.putIfAbsent('admin1', () => '');
    try {
      return City.fromJson(patch);
    } catch (_) {
      return null;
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
          return 'جستجو بیش از حد مجاز است. کمی بعد دوباره تلاش کنید.';
        }
        return 'سرویس جستجوی شهر در دسترس نیست.';
      case DioExceptionType.cancel:
        return 'جستجو لغو شد.';
      case DioExceptionType.badCertificate:
        return 'اتصال امن به سرویس جستجو برقرار نشد.';
    }
  }
}
