import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/preferences_provider.dart';
import '../data/models/city.dart';
import 'city_provider.dart';

final savedCitiesProvider = NotifierProvider<SavedCitiesNotifier, List<City>>(
  SavedCitiesNotifier.new,
);

class SavedCitiesNotifier extends Notifier<List<City>> {
  static const String storageKey = 'atmos_saved_cities_v1';
  static const String legacySelectedKey = 'atmos_selected_city_v1';

  @override
  List<City> build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final text = prefs.getString(storageKey);
    if (text != null) {
      final restored = _decodeList(text);
      if (restored != null && restored.isNotEmpty) return restored;
    }

    final migrated = <City>[City.mashhad];
    final legacy = _decodeCity(prefs.getString(legacySelectedKey));
    if (legacy != null && legacy != City.mashhad) migrated.add(legacy);
    unawaited(_persist(migrated));
    return migrated;
  }

  bool contains(int id) => state.any((city) => city.id == id);

  Future<void> add(City city) async {
    if (contains(city.id)) return;
    final updated = <City>[...state, city];
    state = updated;
    await _persist(updated);
  }

  Future<void> remove(int cityId) async {
    if (state.length <= 1) return;
    final updated = state.where((city) => city.id != cityId).toList();
    if (updated.length == state.length) return;
    state = updated;
    await _persist(updated);

    final selected = ref.read(selectedCityProvider);
    if (selected.id == cityId) {
      await ref.read(selectedCityProvider.notifier).select(updated.first);
    }
  }

  Future<void> _persist(List<City> cities) async {
    try {
      await ref
          .read(sharedPreferencesProvider)
          .setString(
            storageKey,
            jsonEncode(cities.map((c) => c.toJson()).toList()),
          );
    } catch (_) {}
  }

  static List<City>? _decodeList(String text) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is! List) return null;
      final cities = <City>[];
      final seen = <int>{};
      for (final item in decoded) {
        final city = City.fromJson(item);
        if (seen.add(city.id)) cities.add(city);
      }
      return cities.isEmpty ? null : cities;
    } catch (_) {
      return null;
    }
  }

  static City? _decodeCity(String? text) {
    if (text == null) return null;
    try {
      return City.fromJson(jsonDecode(text));
    } catch (_) {
      return null;
    }
  }
}
