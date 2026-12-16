import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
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

    final temps = days
        .expand(
          (day) => <double>[
            if (day.minTemperature != null) day.minTemperature!,
            if (day.maxTemperature != null) day.maxTemperature!,
          ],
        )
        .toList();
    final globalMin = temps.isEmpty ? 0.0 : temps.reduce(_min);
    final globalMax = temps.isEmpty ? 1.0 : temps.reduce(_max);
    final span = (globalMax - globalMin).abs() < 1
        ? 1.0
        : globalMax - globalMin;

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
        const SizedBox(height: AppSpacing.md),
        Column(
          children: <Widget>[
            for (var i = 0; i < days.length; i++) ...<Widget>[
              Container(height: 0.7, color: AppColors.outline),
              _DayRow(
                day: days[i],
                isToday: i == 0,
                globalMin: globalMin,
                span: span,
              ),
            ],
            Container(height: 0.7, color: AppColors.outline),
          ],
        ),
      ],
    );
  }

  static double _min(double a, double b) => a < b ? a : b;
  static double _max(double a, double b) => a > b ? a : b;
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.day,
    required this.isToday,
    required this.globalMin,
    required this.span,
  });

  final DailyWeather day;
  final bool isToday;
  final double globalMin;
  final double span;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final condition = WeatherCondition.fromCode(day.weatherCode);
    final weekday = JalaliDate.weekdayNames[JalaliDate.weekdayIndex(day.date)];
    final min = day.minTemperature;
    final max = day.maxTemperature;
    final left = min == null ? 0.0 : ((min - globalMin) / span).clamp(0.0, 1.0);
    final right = max == null
        ? 0.0
        : ((max - globalMin) / span).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 70,
            child: Text(
              isToday ? 'امروز' : weekday,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
          Icon(
            weatherIcon(condition.visual),
            size: 20,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (min != null && max != null)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      return SizedBox(
                        height: 4,
                        child: Stack(
                          children: <Widget>[
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.outline,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            Positioned(
                              left: left * width,
                              width:
                                  (right - left).clamp(0.0, 1.0).toDouble() *
                                  width,
                              top: 0,
                              bottom: 0,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  )
                else
                  Text('—', style: theme.textTheme.labelMedium),
                if (day.precipitationProbability != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.water_drop_outlined,
                          size: 11,
                          color: AppColors.info,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          PersianDigits.percent(day.precipitationProbability),
                          textDirection: TextDirection.ltr,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '${PersianDigits.temperature(max)} / ${PersianDigits.temperature(min)}',
            textDirection: TextDirection.ltr,
            style: theme.textTheme.titleMedium?.copyWith(fontSize: 14),
          ),
        ],
      ),
    );
  }
}
