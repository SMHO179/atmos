import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/glass_card.dart';
import '../../../../core/utils/persian_formatters.dart';
import '../../data/models/weather_condition.dart';
import '../../data/models/weather_models.dart';
import 'section_title.dart';
import 'weather_icon.dart';

class HourlyForecastSection extends StatelessWidget {
  const HourlyForecastSection({super.key, required this.hours});

  final List<HourlyWeather> hours;

  @override
  Widget build(BuildContext context) {
    if (hours.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SectionTitle('پیشبینی ساعتی'),
        const SizedBox(height: 12),
        GlassCard(
          radius: 22,
          opacity: 0.76,
          child: SizedBox(
            height: 132,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              itemCount: hours.length,
              itemBuilder: (context, index) =>
                  _HourTile(hour: hours[index], isCurrent: index == 0),
            ),
          ),
        ),
      ],
    );
  }
}

class _HourTile extends StatelessWidget {
  const _HourTile({required this.hour, required this.isCurrent});

  final HourlyWeather hour;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final condition = WeatherCondition.fromCode(hour.weatherCode);
    final probability = hour.precipitationProbability;

    return Container(
      width: 64,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: isCurrent ? AppColors.elevatedSurface : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: isCurrent
            ? Border.all(color: AppColors.primary, width: 0.8)
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            isCurrent ? 'اکنون' : PersianDigits.from(hour.time.hour),
            style: theme.textTheme.labelMedium?.copyWith(
              color: isCurrent ? AppColors.primary : AppColors.secondaryText,
              fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Icon(
            weatherIcon(condition.visual),
            size: 20,
            color: AppColors.primary,
          ),
          const SizedBox(height: 4),
          Text(
            PersianDigits.temperature(hour.temperature),
            textDirection: TextDirection.ltr,
            style: theme.textTheme.titleMedium?.copyWith(fontSize: 14),
          ),
          if (probability != null && probability >= 20)
            Text(
              PersianDigits.percent(probability),
              textDirection: TextDirection.ltr,
              style: theme.textTheme.labelMedium?.copyWith(fontSize: 9),
            ),
        ],
      ),
    );
  }
}
