import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atmos/core/providers/preferences_provider.dart';
import 'package:atmos/features/cities/data/models/city.dart';
import 'package:atmos/features/cities/providers/city_provider.dart';

const anotherCity = City(
  id: 115019,
  name: 'شیراز',
  latitude: 29.61031,
  longitude: 52.53113,
  timezone: 'Asia/Tehran',
  country: 'ایران',
  admin1: 'فارس',
);

ProviderContainer _container(SharedPreferences prefs) => ProviderContainer(
  overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('defaults to Mashhad on first run', () async {
    final container = _container(await SharedPreferences.getInstance());
    expect(container.read(selectedCityProvider), City.mashhad);
    container.dispose();
  });

  test('saves the selected city and restores it in a new session', () async {
    final prefs = await SharedPreferences.getInstance();
    final container = _container(prefs);

    await container.read(selectedCityProvider.notifier).select(anotherCity);
    expect(container.read(selectedCityProvider), anotherCity);
    expect(
      prefs.getString(SelectedCityNotifier.storageKey),
      jsonEncode(anotherCity.toJson()),
    );

    final restored = _container(await SharedPreferences.getInstance());
    expect(restored.read(selectedCityProvider), anotherCity);

    container.dispose();
    restored.dispose();
  });

  test('ignores corrupted persisted city data', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      SelectedCityNotifier.storageKey: 'not-json',
    });
    final container = _container(await SharedPreferences.getInstance());
    expect(container.read(selectedCityProvider), City.mashhad);
    container.dispose();
  });
}
