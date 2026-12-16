import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/atmos_widgets.dart';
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
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.outline, width: 0.7),
          bottom: BorderSide(color: AppColors.outline, width: 0.7),
        ),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: AtmosStat(
                  icon: Icons.water_drop_outlined,
                  label: 'رطوبت',
                  value: PersianDigits.percent(current.humidity),
                ),
              ),
              const _Divider(),
              Expanded(
                child: AtmosStat(
                  icon: Icons.air_rounded,
                  label: 'باد',
                  value: PersianDigits.wind(current.windSpeed),
                ),
              ),
              const _Divider(),
              Expanded(
                child: AtmosStat(
                  icon: Icons.wb_sunny_outlined,
                  label: 'فرابنفش',
                  value: PersianDigits.uv(current.uvIndex),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: <Widget>[
              Expanded(
                child: AtmosStat(
                  icon: Icons.umbrella_outlined,
                  label: 'بارش',
                  value: PersianDigits.percent(today?.precipitationProbability),
                ),
              ),
              const _Divider(),
              Expanded(
                child: AtmosStat(
                  icon: Icons.visibility_outlined,
                  label: 'دید',
                  value: PersianDigits.distance(current.visibility),
                ),
              ),
              const _Divider(),
              Expanded(
                child: AtmosStat(
                  icon: Icons.speed_rounded,
                  label: 'فشار',
                  value: PersianDigits.pressure(current.pressure),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 0.7,
      height: 44,
      color: AppColors.outline,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    );
  }
}
