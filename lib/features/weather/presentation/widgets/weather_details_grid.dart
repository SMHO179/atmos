import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/glass_card.dart';
import '../../../../core/utils/persian_formatters.dart';
import '../../data/models/weather_models.dart';

class WeatherDetailsGrid extends StatelessWidget {
  const WeatherDetailsGrid({
    super.key,
    required this.current,
    required this.today,
  });

  final CurrentWeather current;
  final DailyWeather? today;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: _DetailTile(
                icon: Icons.water_drop_outlined,
                label: 'رطوبت',
                value: PersianDigits.percent(current.humidity),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DetailTile(
                icon: Icons.air_rounded,
                label: 'باد',
                value: PersianDigits.wind(current.windSpeed),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: _DetailTile(
                icon: Icons.wb_sunny_outlined,
                label: 'اشعهٔ فرابنفش',
                value: PersianDigits.uv(current.uvIndex),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DetailTile(
                icon: Icons.umbrella_outlined,
                label: 'احتمال بارش',
                value: PersianDigits.percent(today?.precipitationProbability),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: _DetailTile(
                icon: Icons.visibility_outlined,
                label: 'دید',
                value: PersianDigits.distance(current.visibility),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DetailTile(
                icon: Icons.speed_rounded,
                label: 'فشار',
                value: PersianDigits.pressure(current.pressure),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassCard(
      radius: 18,
      opacity: 0.78,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 17, color: AppColors.primary),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}
