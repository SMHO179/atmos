import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../../features/cities/presentation/pages/cities_page.dart';
import '../../features/cities/data/models/city.dart';
import '../../features/weather/data/models/weather_condition.dart';
import '../../features/weather/presentation/pages/weather_page.dart';
import '../../features/weather/presentation/widgets/weather_background.dart';
import '../../features/weather/providers/weather_provider.dart';
import 'glass_bottom_navigation.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(weatherProvider).value;
    final visual = snapshot == null
        ? WeatherVisual.clear
        : WeatherCondition.fromCode(snapshot.data.current.weatherCode).visual;
    final isDay = snapshot?.data.current.isDay ?? true;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: TickerMode(
              enabled: _index == 0,
              child: WeatherBackground(visual: visual, isDay: isDay),
            ),
          ),
          Positioned.fill(
            child: IndexedStack(
              index: _index,
              children: <Widget>[
                const WeatherPage(),
                CitiesPage(
                  onSelected: (City city) => setState(() => _index = 0),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GlassBottomNavigation(
              index: _index,
              onTap: (index) => setState(() => _index = index),
            ),
          ),
        ],
      ),
    );
  }
}
