import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/glass_card.dart';
import '../../../../core/utils/persian_formatters.dart';
import '../../data/models/weather_condition.dart';
import '../../data/models/weather_models.dart';
import 'weather_icon.dart';

class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({
    super.key,
    required this.current,
    required this.today,
  });

  final CurrentWeather current;
  final DailyWeather? today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final condition = WeatherCondition.fromCode(current.weatherCode);

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      child: Column(
        children: <Widget>[
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 340;
              final iconSize = compact ? 56.0 : 68.0;
              final gap = compact ? 12.0 : 18.0;
              final temperatureSize = compact ? 68.0 : 84.0;

              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    child: Container(
                      key: ValueKey('${condition.visual}_${current.isDay}'),
                      width: iconSize,
                      height: iconSize,
                      decoration: const BoxDecoration(
                        color: AppColors.elevatedSurface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        weatherIcon(condition.visual, isDay: current.isDay),
                        size: compact ? 30 : 36,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  SizedBox(width: gap),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: current.temperature),
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOut,
                        builder: (context, value, _) => Text(
                          PersianDigits.temperature(value),
                          textDirection: TextDirection.ltr,
                          style: theme.textTheme.displayLarge?.copyWith(
                            fontSize: temperatureSize,
                          ),
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        child: Text(
                          condition.label,
                          key: ValueKey<int?>(current.weatherCode),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text('احساس میشود ', style: theme.textTheme.bodyMedium),
              Text(
                PersianDigits.temperature(current.feelsLike),
                textDirection: TextDirection.ltr,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
          if (today != null &&
              (today!.maxTemperature != null ||
                  today!.minTemperature != null)) ...<Widget>[
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: _RangePill(
                    label: 'بیشینه',
                    value: PersianDigits.temperature(today!.maxTemperature),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _RangePill(
                    label: 'کمینه',
                    value: PersianDigits.temperature(today!.minTemperature),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RangePill extends StatelessWidget {
  const _RangePill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.elevatedSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              '$label ',
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: AppColors.text, fontSize: 12),
            ),
            Text(
              value,
              textDirection: TextDirection.ltr,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: AppColors.text, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
