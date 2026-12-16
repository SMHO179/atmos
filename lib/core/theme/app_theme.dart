import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_radius.dart';

abstract final class AppFonts {
  static const String family = 'Arad';
}

class AtmosPageTransitionsBuilder extends PageTransitionsBuilder {
  const AtmosPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }
}

abstract final class AppTheme {
  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: AppFonts.family,

    scaffoldBackgroundColor: AppColors.background,
    canvasColor: AppColors.background,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.android: AtmosPageTransitionsBuilder(),
        TargetPlatform.iOS: AtmosPageTransitionsBuilder(),
      },
    ),

    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.info,
      onSecondary: AppColors.background,
      surface: AppColors.surface,
      onSurface: AppColors.text,
      error: AppColors.error,
      onError: AppColors.background,
      outline: AppColors.outline,
      surfaceContainerHighest: AppColors.elevatedSurface,
    ),

    textTheme: const TextTheme(
      displayLarge: TextStyle(
        color: AppColors.text,
        fontSize: 84,
        height: 1,
        fontWeight: FontWeight.w300,
      ),
      headlineSmall: TextStyle(
        color: AppColors.text,
        fontSize: 24,
        height: 1.4,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: TextStyle(
        color: AppColors.text,
        fontSize: 20,
        height: 1.4,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: TextStyle(
        color: AppColors.text,
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: TextStyle(color: AppColors.text, fontSize: 15, height: 1.6),
      bodyMedium: TextStyle(
        color: AppColors.secondaryText,
        fontSize: 13,
        height: 1.6,
      ),
      labelLarge: TextStyle(
        color: AppColors.text,
        fontSize: 14,
        height: 1.4,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: TextStyle(
        color: AppColors.secondaryText,
        fontSize: 12,
        height: 1.4,
        fontWeight: FontWeight.w500,
      ),
    ),

    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: const BorderSide(color: AppColors.outline, width: 0.7),
      ),
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.text,
      elevation: 0,
      centerTitle: true,
      scrolledUnderElevation: 0,
    ),

    iconTheme: const IconThemeData(color: AppColors.secondaryText, size: 22),

    dividerTheme: const DividerThemeData(
      color: AppColors.outline,
      thickness: 0.7,
      space: 0,
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          fontFamily: AppFonts.family,
        ),
      ),
    ),

    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
      linearTrackColor: AppColors.elevatedSurface,
      circularTrackColor: AppColors.elevatedSurface,
    ),

    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.elevatedSurface,
      contentTextStyle: const TextStyle(
        color: AppColors.text,
        fontFamily: AppFonts.family,
      ),
      behavior: SnackBarBehavior.floating,
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      hintStyle: const TextStyle(color: AppColors.secondaryText, fontSize: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.3),
      ),
    ),
  );
}
