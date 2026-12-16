import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../../features/cities/presentation/pages/cities_page.dart';
import '../../features/cities/data/models/city.dart';
import '../../features/weather/data/models/weather_condition.dart';
import '../../features/weather/presentation/pages/weather_page.dart';
import '../../features/weather/presentation/widgets/weather_background.dart'
    show AtmospherePhase, WeatherBackground;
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
    final now = DateTime.now().toUtc().add(
      Duration(seconds: snapshot?.data.utcOffsetSeconds ?? 12600),
    );
    final today = snapshot?.data.daily.isEmpty ?? true
        ? null
        : snapshot!.data.daily.first;
    final phase = _phase(now, today?.sunrise, today?.sunset, isDay);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: TickerMode(
              enabled: _index == 0,
              child: WeatherBackground(
                visual: visual,
                isDay: isDay,
                phase: phase,
              ),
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

  static AtmospherePhase _phase(
    DateTime now,
    DateTime? sunrise,
    DateTime? sunset,
    bool isDay,
  ) {
    if (sunrise == null || sunset == null) {
      return isDay ? AtmospherePhase.day : AtmospherePhase.night;
    }
    if (now.difference(sunrise).inMinutes.abs() <= 45) {
      return AtmospherePhase.sunrise;
    }
    if (now.difference(sunset).inMinutes.abs() <= 45) {
      return AtmospherePhase.sunset;
    }
    return isDay ? AtmospherePhase.day : AtmospherePhase.night;
  }
}
