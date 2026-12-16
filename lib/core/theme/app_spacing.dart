import 'package:material_ui/material_ui.dart';

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  static const double screenHorizontal = 20;
  static const EdgeInsets page = EdgeInsets.symmetric(
    horizontal: screenHorizontal,
  );
}
