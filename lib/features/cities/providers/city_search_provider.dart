import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/city.dart';
import '../data/services/city_search_service.dart';

final citySearchServiceProvider = Provider<CitySearchService>(
  (ref) => CitySearchService(),
);

final citySearchProvider =
    AsyncNotifierProvider<CitySearchNotifier, List<City>>(
      CitySearchNotifier.new,
      retry: (_, _) => null,
    );

class CitySearchNotifier extends AsyncNotifier<List<City>> {
  CancelToken? _token;

  @override
  Future<List<City>> build() async => const <City>[];

  Future<void> search(String query) async {
    _token?.cancel();
    final token = CancelToken();
    _token = token;

    if (query.trim().length < 2) {
      state = AsyncData(const <City>[]);
      return;
    }

    state = const AsyncLoading<List<City>>();
    try {
      final results = await ref
          .read(citySearchServiceProvider)
          .search(query, cancelToken: token);
      if (!identical(_token, token)) return;
      state = AsyncData(results);
    } catch (error, stack) {
      if (!identical(_token, token)) return;
      state = AsyncError<List<City>>(error, stack);
    }
  }

  void clear() {
    _token?.cancel();
    _token = null;
    state = AsyncData(const <City>[]);
  }
}
