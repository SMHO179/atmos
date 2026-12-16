import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/atmos_widgets.dart';
import '../../../../core/ui/glass_tokens.dart';
import '../../../../core/utils/persian_formatters.dart';
import '../../data/models/weather_condition.dart';
import '../../data/models/weather_models.dart';
import 'weather_icon.dart';

class WeatherHero extends StatelessWidget {
  const WeatherHero({
    super.key,
    required this.current,
    required this.today,
    required this.now,
  });

  final CurrentWeather current;
  final DailyWeather? today;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final condition = WeatherCondition.fromCode(current.weatherCode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: AppColors.elevatedSurface,
                shape: BoxShape.circle,
                border: Border.all(color: GlassTokens.border(0.16), width: 0.7),
              ),
              child: AnimatedSwitcher(
                duration: AppMotion.normal,
                child: Icon(
                  weatherIcon(condition.visual, isDay: current.isDay),
                  key: ValueKey('${condition.visual}_${current.isDay}'),
                  size: 30,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: AnimatedSwitcher(
                duration: AppMotion.normal,
                child: Text(
                  condition.label,
                  key: ValueKey<int?>(current.weatherCode),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: AppColors.text,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: <Color>[AppColors.primary, AppColors.text],
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
          ).createShader(bounds),
          blendMode: BlendMode.srcIn,
          child: AnimatedTemperature(
            value: current.temperature,
            style: theme.textTheme.displayLarge?.copyWith(
              fontSize: 86,
              fontWeight: FontWeight.w300,
              height: 1.05,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: <Widget>[
            Text('احساس میشود ', style: theme.textTheme.bodyMedium),
            AnimatedTemperature(
              value: current.feelsLike ?? current.temperature,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.text,
              ),
            ),
          ],
        ),
        if (today != null) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: <Widget>[
              AtmosChip(
                label:
                    'بیشینه ${PersianDigits.temperature(today!.maxTemperature)}',
                icon: Icons.arrow_upward_rounded,
              ),
              const SizedBox(width: AppSpacing.sm),
              AtmosChip(
                label:
                    'کمینه ${PersianDigits.temperature(today!.minTemperature)}',
                icon: Icons.arrow_downward_rounded,
                color: AppColors.secondaryText,
              ),
            ],
          ),
          if (today!.sunrise != null && today!.sunset != null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            SunArc(sunrise: today!.sunrise!, sunset: today!.sunset!, now: now),
          ],
        ],
      ],
    );
  }
}

class SunArc extends StatelessWidget {
  const SunArc({
    super.key,
    required this.sunrise,
    required this.sunset,
    required this.now,
  });

  final DateTime sunrise;
  final DateTime sunset;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final duration = sunset.difference(sunrise).inMinutes;
    final raw = duration <= 0
        ? 0.0
        : now.difference(sunrise).inMinutes / duration;
    final progress = raw.clamp(0.0, 1.0);
    final theme = Theme.of(context);

    final marker = AppMotion.reduced(context)
        ? _ArcPainter(progress: progress)
        : TweenAnimationBuilder<double>(
            tween: Tween<double>(end: progress),
            duration: AppMotion.slow,
            curve: AppMotion.standard,
            builder: (context, value, _) => _ArcPainter(progress: value),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(height: 74, child: marker),
        const SizedBox(height: AppSpacing.xs),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(
                  Icons.wb_twilight,
                  size: 15,
                  color: AppColors.warning,
                ),
                const SizedBox(width: 6),
                Text(
                  PersianDigits.clock(sunrise),
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
            Row(
              children: <Widget>[
                const Icon(
                  Icons.wb_twilight,
                  size: 15,
                  color: AppColors.orange,
                ),
                const SizedBox(width: 6),
                Text(
                  PersianDigits.clock(sunset),
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _ArcPainter extends StatelessWidget {
  const _ArcPainter({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SunArcPainter(progress),
      child: const SizedBox.expand(),
    );
  }
}

class _SunArcPainter extends CustomPainter {
  const _SunArcPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 14, size.width, size.height - 14);
    final center = rect.center;
    final radius = rect.width / 2;
    final track = Paint()
      ..color = AppColors.outline
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, track);

    final active = Paint()
      ..color = AppColors.warning
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi * progress, false, active);

    final angle = math.pi + math.pi * progress;
    final marker = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    canvas.drawCircle(marker, 7, Paint()..color = AppColors.outline);
    canvas.drawCircle(marker, 4, Paint()..color = AppColors.warning);

    if (size.width > 180) {
      canvas.drawLine(
        Offset(0, rect.bottom + 2),
        Offset(size.width, rect.bottom + 2),
        Paint()..color = AppColors.outline,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SunArcPainter old) => old.progress != progress;
}
