import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/preferences_provider.dart';
import '../data/models/city.dart';

final selectedCityProvider = NotifierProvider<SelectedCityNotifier, City>(
  SelectedCityNotifier.new,
);

class SelectedCityNotifier extends Notifier<City> {
  static const String storageKey = 'atmos_selected_city_v1';

  @override
  City build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final text = prefs.getString(storageKey);
    if (text != null) {
      try {
        return City.fromJson(jsonDecode(text));
      } catch (_) {}
    }
    return City.mashhad;
  }

  Future<void> select(City city) async {
    if (city == state) return;
    state = city;
    try {
      await ref
          .read(sharedPreferencesProvider)
          .setString(storageKey, jsonEncode(city.toJson()));
    } catch (_) {}
  }
}
