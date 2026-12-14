import 'package:flutter_test/flutter_test.dart';
import 'package:atmos/features/cities/data/models/city.dart';
import 'package:atmos/features/cities/data/services/city_search_service.dart';

void main() {
  group('City', () {
    test('serializes and restores selected city safely', () {
      const city = City(
        id: 115019,
        name: 'شیراز',
        latitude: 29.61031,
        longitude: 52.53113,
        timezone: 'Asia/Tehran',
        country: 'ایران',
        admin1: 'فارس',
      );

      final restored = City.fromJson(city.toJson());
      expect(restored, city);
      expect(restored.subtitle, 'فارس، ایران');
    });

    test('rejects incomplete or malformed JSON', () {
      expect(() => City.fromJson(<String, dynamic>{}), throwsFormatException);
      expect(
        () => City.fromJson(<String, dynamic>{
          'id': 'bad',
          'name': 'تهران',
          'latitude': 35.7,
          'longitude': 51.4,
          'timezone': 'Asia/Tehran',
        }),
        throwsFormatException,
      );
    });
  });

  group('CitySearchService.parseResult', () {
    test('maps a geocoding result with Persian names', () {
      final city = CitySearchService.parseResult(<String, dynamic>{
        'id': 124665,
        'name': 'مشهد',
        'latitude': 36.29807,
        'longitude': 59.60567,
        'timezone': 'Asia/Tehran',
        'country': 'ایران',
        'admin1': 'خراسان رضوی',
      });

      expect(city, isNotNull);
      expect(city!.name, 'مشهد');
      expect(city.country, 'ایران');
      expect(city.timezone, 'Asia/Tehran');
    });

    test('uses defaults and skips invalid results', () {
      final city = CitySearchService.parseResult(<String, dynamic>{
        'id': 1,
        'name': 'یک شهر',
        'latitude': 30,
        'longitude': 50,
      });
      expect(city?.timezone, 'Asia/Tehran');
      expect(city?.country, '');
      expect(CitySearchService.parseResult('bad'), isNull);
      expect(
        CitySearchService.parseResult(<String, dynamic>{'name': 'بی مختصات'}),
        isNull,
      );
    });
  });
}
