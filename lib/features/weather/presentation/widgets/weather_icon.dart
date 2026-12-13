import 'package:material_ui/material_ui.dart';

import '../../data/models/weather_condition.dart';

/// آیکون ساده و یکدست برای هر وضعیت هوا.
IconData weatherIcon(WeatherVisual visual, {bool isDay = true}) {
  return switch (visual) {
    WeatherVisual.clear =>
      isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round,
    WeatherVisual.partlyCloudy =>
      isDay ? Icons.wb_cloudy_rounded : Icons.cloud_queue_rounded,
    WeatherVisual.cloudy => Icons.cloud_rounded,
    WeatherVisual.fog => Icons.foggy,
    WeatherVisual.drizzle => Icons.grain_rounded,
    WeatherVisual.rain => Icons.water_drop_rounded,
    WeatherVisual.snow => Icons.ac_unit_rounded,
    WeatherVisual.showers => Icons.umbrella_rounded,
    WeatherVisual.thunderstorm => Icons.thunderstorm_rounded,
    WeatherVisual.unknown => Icons.cloud_rounded,
  };
}
