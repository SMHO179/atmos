import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atmos/core/providers/preferences_provider.dart';
import 'package:atmos/features/cities/data/models/city.dart';
import 'package:atmos/features/cities/presentation/pages/cities_page.dart';
import 'package:atmos/features/cities/providers/city_provider.dart';
import 'package:atmos/features/cities/providers/city_search_provider.dart';

class _FakeSearch extends CitySearchNotifier {
  static const List<City> results = <City>[
    City(
      id: 115019,
      name: 'شیراز',
      latitude: 29.61031,
      longitude: 52.53113,
      timezone: 'Asia/Tehran',
      country: 'ایران',
      admin1: 'فارس',
    ),
  ];

  @override
  Future<List<City>> build() async => const <City>[];

  @override
  Future<void> search(String query) async {
    state = AsyncData(results);
  }
}

void main() {
  testWidgets('city search results can be selected', (tester) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    City? selected;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          citySearchProvider.overrideWith(() => _FakeSearch()),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: CitiesPage(onSelected: (city) => selected = city),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'شیراز');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('شیراز'), findsNWidgets(2));
    expect(find.textContaining('فارس'), findsOneWidget);

    await tester.tap(find.text('شیراز').last);
    await tester.pumpAndSettle();

    expect(selected?.name, 'شیراز');
    expect(prefs.getString(SelectedCityNotifier.storageKey), contains('شیراز'));
  });
}
