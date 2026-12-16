import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/glass_card.dart';
import '../../../../core/utils/persian_formatters.dart';
import '../../data/models/weather_condition.dart';
import '../../data/models/weather_models.dart';
import 'section_title.dart';
import 'weather_icon.dart';

class HourlyForecastSection extends StatefulWidget {
  const HourlyForecastSection({super.key, required this.hours});

  final List<HourlyWeather> hours;

  @override
  State<HourlyForecastSection> createState() => _HourlyForecastSectionState();
}

class _HourlyForecastSectionState extends State<HourlyForecastSection> {
  int _selected = 0;

  @override
  void didUpdateWidget(covariant HourlyForecastSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hours != widget.hours) _selected = 0;
  }

  @override
  Widget build(BuildContext context) {
    final hours = widget.hours;
    if (hours.isEmpty) return const SizedBox.shrink();
    if (_selected >= hours.length) _selected = 0;

    final selected = hours[_selected];
    final condition = WeatherCondition.fromCode(selected.weatherCode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionTitle(
          'پیشبینی ساعتی',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                weatherIcon(condition.visual),
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                PersianDigits.temperature(selected.temperature),
                textDirection: TextDirection.ltr,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: AppColors.text),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        GlassCard(
          radius: 24,
          opacity: 0.72,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            children: <Widget>[
              SizedBox(
                height: 150,
                child: LayoutBuilder(
                  builder: (context, constraints) => GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (details) {
                      final total = constraints.maxWidth <= 0
                          ? 1
                          : constraints.maxWidth;
                      final index =
                          ((details.localPosition.dx / total) *
                                  (hours.length - 1))
                              .round();
                      setState(() {
                        _selected = index.clamp(0, hours.length - 1);
                      });
                    },
                    child: RepaintBoundary(
                      child: _HourlyChart(hours: hours, selected: _selected),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  for (var i = 0; i < hours.length; i += 4)
                    Text(
                      i == 0 ? 'اکنون' : PersianDigits.from(hours[i].time.hour),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: i == _selected
                            ? AppColors.primary
                            : AppColors.secondaryText,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HourlyChart extends StatelessWidget {
  const _HourlyChart({required this.hours, required this.selected});

  final List<HourlyWeather> hours;
  final int selected;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _HourlyPainter(hours: hours, selected: selected),
      child: const SizedBox.expand(),
    );
  }
}

class _HourlyPainter extends CustomPainter {
  const _HourlyPainter({required this.hours, required this.selected});

  final List<HourlyWeather> hours;
  final int selected;

  @override
  void paint(Canvas canvas, Size size) {
    if (hours.isEmpty) return;
    final temps = hours.map((h) => h.temperature).toList();
    final min = temps.reduce(mathMin);
    final max = temps.reduce(mathMax);
    final span = (max - min).abs() < 1 ? 1 : max - min;
    const top = 18.0;
    final bottom = size.height - 26;
    final usable = bottom - top;
    final step = size.width / (hours.length - 1);

    Offset pointAt(int index) =>
        Offset(index * step, top + usable * (1 - (temps[index] - min) / span));

    for (var i = 0; i < hours.length; i++) {
      final probability = hours[i].precipitationProbability ?? 0;
      if (probability < 15) continue;
      final x = i * step;
      final barHeight = (probability / 100) * 22;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 2, size.height - barHeight, 4, barHeight),
          const Radius.circular(2),
        ),
        Paint()..color = AppColors.info.withValues(alpha: 0.35),
      );
    }

    final line = Path();
    for (var i = 0; i < hours.length; i++) {
      final p = pointAt(i);
      if (i == 0) {
        line.moveTo(p.dx, p.dy);
      } else {
        line.lineTo(p.dx, p.dy);
      }
    }
    final area = Path()
      ..moveTo(0, bottom)
      ..addPath(line, Offset.zero)
      ..lineTo(size.width, bottom)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            AppColors.primary.withValues(alpha: 0.28),
            AppColors.primary.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromLTWH(0, top, size.width, usable)),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = AppColors.primary
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final current = pointAt(0);
    canvas.drawCircle(current, 5, Paint()..color = AppColors.text);
    canvas.drawCircle(current, 2.5, Paint()..color = AppColors.primary);

    if (selected != 0 && selected < hours.length) {
      final p = pointAt(selected);
      canvas.drawLine(
        Offset(p.dx, top - 6),
        Offset(p.dx, bottom + 6),
        Paint()
          ..color = AppColors.outline
          ..strokeWidth = 1,
      );
      canvas.drawCircle(p, 5.5, Paint()..color = AppColors.primary);
      canvas.drawCircle(p, 2.5, Paint()..color = AppColors.background);
    }
  }

  static double mathMin(double a, double b) => a < b ? a : b;
  static double mathMax(double a, double b) => a > b ? a : b;

  @override
  bool shouldRepaint(covariant _HourlyPainter old) =>
      old.hours != hours || old.selected != selected;
}
