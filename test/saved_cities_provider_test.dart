import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atmos/core/providers/preferences_provider.dart';
import 'package:atmos/features/cities/data/models/city.dart';
import 'package:atmos/features/cities/providers/city_provider.dart';
import 'package:atmos/features/cities/providers/saved_cities_provider.dart';

const shiraz = City(
  id: 115019,
  name: 'شیراز',
  latitude: 29.61031,
  longitude: 52.53113,
  timezone: 'Asia/Tehran',
  country: 'ایران',
  admin1: 'فارس',
);

const isfahan = City(
  id: 124667,
  name: 'اصفهان',
  latitude: 32.65,
  longitude: 51.66,
  timezone: 'Asia/Tehran',
  country: 'ایران',
  admin1: 'اصفهان',
);

ProviderContainer _container(SharedPreferences prefs) => ProviderContainer(
  overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
);

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test(
    'migrates the legacy selected city into a deduplicated saved list',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        SavedCitiesNotifier.legacySelectedKey: jsonEncode(shiraz.toJson()),
      });
      final prefs = await SharedPreferences.getInstance();
      final container = _container(prefs);

      expect(container.read(savedCitiesProvider), <City>[City.mashhad, shiraz]);
      await _flush();
      expect(
        prefs.getString(SavedCitiesNotifier.storageKey),
        contains('شیراز'),
      );

      container.dispose();
    },
  );

  test('migration does not duplicate Mashhad', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      SavedCitiesNotifier.legacySelectedKey: jsonEncode(City.mashhad.toJson()),
    });
    final container = _container(await SharedPreferences.getInstance());
    expect(container.read(savedCitiesProvider), <City>[City.mashhad]);
    container.dispose();
  });

  test('adds cities once and ignores duplicates', () async {
    final prefs = await SharedPreferences.getInstance();
    final container = _container(prefs);
    final notifier = container.read(savedCitiesProvider.notifier);

    await notifier.add(shiraz);
    await notifier.add(shiraz);
    await notifier.add(isfahan);

    expect(container.read(savedCitiesProvider), hasLength(3));
    expect(prefs.getString(SavedCitiesNotifier.storageKey), contains('اصفهان'));

    container.dispose();
  });

  test('removes a saved city and switches the selected city', () async {
    final prefs = await SharedPreferences.getInstance();
    final container = _container(prefs);
    await container.read(savedCitiesProvider.notifier).add(shiraz);
    await container.read(selectedCityProvider.notifier).select(shiraz);

    await container.read(savedCitiesProvider.notifier).remove(shiraz.id);

    expect(container.read(savedCitiesProvider), <City>[City.mashhad]);
    expect(container.read(selectedCityProvider), City.mashhad);
    expect(prefs.getString(SavedCitiesNotifier.storageKey), isNotNull);

    container.dispose();
  });

  test('never removes the last saved city', () async {
    final container = _container(await SharedPreferences.getInstance());
    await container.read(savedCitiesProvider.notifier).remove(City.mashhad.id);
    expect(container.read(savedCitiesProvider), <City>[City.mashhad]);
    container.dispose();
  });

  test('falls back safely when the saved list is corrupted', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      SavedCitiesNotifier.storageKey: 'not-json',
      SavedCitiesNotifier.legacySelectedKey: jsonEncode(shiraz.toJson()),
    });
    final container = _container(await SharedPreferences.getInstance());
    expect(container.read(savedCitiesProvider), <City>[City.mashhad, shiraz]);
    container.dispose();
  });
}
