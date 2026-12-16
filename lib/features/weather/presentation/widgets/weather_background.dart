import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/weather_condition.dart';

enum AtmospherePhase { day, night, sunrise, sunset }

class WeatherBackground extends StatefulWidget {
  const WeatherBackground({
    super.key,
    required this.visual,
    required this.isDay,
    required this.phase,
  });

  final WeatherVisual visual;
  final bool isDay;
  final AtmospherePhase phase;

  @override
  State<WeatherBackground> createState() => _WeatherBackgroundState();
}

class _WeatherBackgroundState extends State<WeatherBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!MediaQuery.disableAnimationsOf(context)) _controller.repeat();
  }

  @override
  void didUpdateWidget(WeatherBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.visual != widget.visual || oldWidget.isDay != widget.isDay) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 0;
      } else {
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      child: IgnorePointer(
        key: ValueKey('${widget.visual}_${widget.isDay}_${widget.phase}'),
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => CustomPaint(
              painter: _WeatherPainter(
                visual: widget.visual,
                isDay: widget.isDay,
                phase: widget.phase,
                progress: _controller.value,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

class _WeatherPainter extends CustomPainter {
  const _WeatherPainter({
    required this.visual,
    required this.isDay,
    required this.phase,
    required this.progress,
  });

  final WeatherVisual visual;
  final bool isDay;
  final AtmospherePhase phase;
  final double progress;

  static Color _alpha(Color color, int alpha) => Color.fromARGB(
    alpha,
    (color.r * 255).round(),
    (color.g * 255).round(),
    (color.b * 255).round(),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final top = _topColor();
    final bottom = AppColors.background;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[top, bottom],
        ).createShader(rect),
    );

    switch (visual) {
      case WeatherVisual.clear:
        switch (phase) {
          case AtmospherePhase.sunrise:
            _horizonGlow(canvas, size, AppColors.warning);
          case AtmospherePhase.sunset:
            _horizonGlow(canvas, size, AppColors.orange);
          case AtmospherePhase.night:
            _stars(canvas, size);
          case AtmospherePhase.day:
            _sun(canvas, size);
        }
      case WeatherVisual.partlyCloudy:
        if (isDay) _sun(canvas, size, strength: 0.14);
        _clouds(canvas, size, count: 2, speed: 0.35);
      case WeatherVisual.cloudy:
        _clouds(canvas, size, count: 3, speed: 0.25);
      case WeatherVisual.fog:
        _fog(canvas, size);
      case WeatherVisual.drizzle:
        _precipitation(canvas, size, drops: 12, length: 10);
      case WeatherVisual.rain:
      case WeatherVisual.showers:
        _precipitation(canvas, size, drops: 26, length: 16);
      case WeatherVisual.snow:
        _snow(canvas, size);
      case WeatherVisual.thunderstorm:
        _storm(canvas, size);
      case WeatherVisual.unknown:
        break;
    }
  }

  Color _topColor() {
    if (visual == WeatherVisual.clear || visual == WeatherVisual.unknown) {
      return switch (phase) {
        AtmospherePhase.sunrise => const Color(0xFF36303C),
        AtmospherePhase.sunset => const Color(0xFF332B3B),
        AtmospherePhase.night => const Color(0xFF151C26),
        AtmospherePhase.day => const Color(0xFF253546),
      };
    }
    return switch (visual) {
      WeatherVisual.partlyCloudy => const Color(0xFF222C37),
      WeatherVisual.cloudy => const Color(0xFF212832),
      WeatherVisual.fog => const Color(0xFF252D35),
      WeatherVisual.drizzle ||
      WeatherVisual.rain ||
      WeatherVisual.showers => const Color(0xFF1B2530),
      WeatherVisual.snow => const Color(0xFF24313C),
      WeatherVisual.thunderstorm => const Color(0xFF161D26),
      WeatherVisual.clear || WeatherVisual.unknown => AppColors.background,
    };
  }

  void _sun(Canvas canvas, Size size, {double strength = 0.26}) {
    final center = Offset(size.width * 0.78, size.height * 0.16);
    final radius = math.max(size.width, size.height) * 0.5;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            _alpha(AppColors.primary, (strength * 255).round()),
            _alpha(AppColors.primary, 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  void _horizonGlow(Canvas canvas, Size size, Color tint) {
    final center = Offset(size.width * 0.72, size.height * 0.82);
    final radius = math.max(size.width, size.height) * 0.6;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[_alpha(tint, 42), _alpha(tint, 0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  void _stars(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x55DCE7F0);
    for (var i = 0; i < 26; i++) {
      final x = ((i * 73) % 1000) / 1000 * size.width;
      final y = ((i * 137) % 1000) / 1000 * size.height * 0.6;
      final twinkle = 0.55 + 0.45 * math.sin(progress * math.pi * 2 + i);
      paint.color = Color.fromARGB((90 * twinkle).round(), 220, 231, 240);
      canvas.drawCircle(Offset(x, y), 1.1 + (i % 3) * 0.4, paint);
    }
  }

  void _clouds(
    Canvas canvas,
    Size size, {
    required int count,
    required double speed,
  }) {
    final paint = Paint()..color = const Color(0x12FFFFFF);
    for (var i = 0; i < count; i++) {
      final drift = (progress * speed * size.width) % (size.width * 1.4);
      final x =
          ((i * size.width * 0.5 + drift) % (size.width * 1.4)) -
          size.width * 0.2;
      final y = size.height * (0.16 + i * 0.13);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: size.width * 0.8,
          height: 110,
        ),
        paint,
      );
    }
  }

  void _fog(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x12E5EDF3);
    for (var i = 0; i < 5; i++) {
      final y = size.height * (0.22 + i * 0.14);
      final drift = math.sin(progress * math.pi * 2 + i) * size.width * 0.06;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * 0.1 + drift, y, size.width * 0.8, 26),
          const Radius.circular(13),
        ),
        paint,
      );
    }
  }

  void _precipitation(
    Canvas canvas,
    Size size, {
    required int drops,
    required double length,
  }) {
    final paint = Paint()
      ..color = const Color(0x2B9EC9EA)
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < drops; i++) {
      final x = ((i * 47) % 100) / 100 * size.width;
      final y =
          (((i * 83) % 100) / 100 * size.height + progress * size.height) %
          size.height;
      canvas.drawLine(Offset(x, y), Offset(x - 5, y + length), paint);
    }
  }

  void _snow(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x59E8F0F5);
    for (var i = 0; i < 22; i++) {
      final x =
          ((i * 61) % 100) / 100 * size.width +
          math.sin(progress * math.pi * 2 + i) * 12;
      final y =
          (((i * 97) % 100) / 100 * size.height +
              progress * size.height * 0.8) %
          size.height;
      canvas.drawCircle(Offset(x, y), 1.2 + (i % 4) * 0.35, paint);
    }
  }

  void _storm(Canvas canvas, Size size) {
    _precipitation(canvas, size, drops: 18, length: 14);
    if (progress > 0.9) {
      final flash = (progress - 0.9) / 0.1;
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = Color.fromARGB((flash * 26).round(), 220, 230, 255),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WeatherPainter oldDelegate) =>
      oldDelegate.visual != visual ||
      oldDelegate.isDay != isDay ||
      oldDelegate.phase != phase ||
      oldDelegate.progress != progress;
}
