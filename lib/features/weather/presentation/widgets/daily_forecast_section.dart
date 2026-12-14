import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/glass_card.dart';
import '../../../../core/utils/persian_formatters.dart';
import '../../data/models/weather_condition.dart';
import '../../data/models/weather_models.dart';
import 'section_title.dart';
import 'weather_icon.dart';

class DailyForecastSection extends StatelessWidget {
  const DailyForecastSection({super.key, required this.days});

  final List<DailyWeather> days;

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionTitle(
          'پیشبینی هفتگی',
          trailing: Text(
            '${PersianDigits.from(days.length)} روز',
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ),
        const SizedBox(height: 12),
        GlassCard(
          radius: 22,
          opacity: 0.76,
          child: Column(
            children: <Widget>[
              for (var i = 0; i < days.length; i++) ...<Widget>[
                if (i > 0) const Divider(height: 1),
                _DayRow(day: days[i], isToday: i == 0),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.day, required this.isToday});

  final DailyWeather day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final condition = WeatherCondition.fromCode(day.weatherCode);
    final weekday = JalaliDate.weekdayNames[JalaliDate.weekdayIndex(day.date)];
    final probability = day.precipitationProbability;

    return SizedBox(
      height: 54,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 76,
              child: Text(
                isToday ? 'امروز' : weekday,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
            Icon(
              weatherIcon(condition.visual),
              size: 21,
              color: AppColors.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: probability == null
                  ? Text('—', style: theme.textTheme.labelMedium)
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.water_drop_outlined,
                          size: 13,
                          color: AppColors.secondaryText,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          PersianDigits.percent(probability),
                          textDirection: TextDirection.ltr,
                          style: theme.textTheme.labelMedium,
                        ),
                      ],
                    ),
            ),
            Text(
              '${PersianDigits.temperature(day.maxTemperature)} / '
              '${PersianDigits.temperature(day.minTemperature)}',
              textDirection: TextDirection.ltr,
              style: theme.textTheme.titleMedium?.copyWith(fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}
