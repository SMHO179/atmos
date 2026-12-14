import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

abstract final class GlassTokens {
  static const double radius = 24;
  static const double blurSigma = 6;
  static const double borderWidth = 0.8;

  static Color surface(double opacity) => Color.fromARGB(
    (opacity * 255).round().clamp(0, 255),
    (AppColors.surface.r * 255).round(),
    (AppColors.surface.g * 255).round(),
    (AppColors.surface.b * 255).round(),
  );

  static Color border(double opacity) =>
      Color.fromARGB((opacity * 255).round().clamp(0, 255), 255, 255, 255);

  static const Color shadow = Color(0x33000000);
}
