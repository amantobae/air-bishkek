import 'package:flutter/material.dart';
import 'package:bishkek_air/theme/app_theme_extension.dart';

/// Цвета AQI — одинаковы в обеих темах.
class AppColors {
  static const good = Color(0xFF00E676);
  static const moderate = Color(0xFFFFD54F);
  static const unhealthySensitive = Color(0xFFFF7043);
  static const unhealthy = Color(0xFFF44336);
  static const veryUnhealthy = Color(0xFF8E24AA);
  static const hazardous = Color(0xFF5E35B1);
}

/// @deprecated Используйте [AppThemeExtension] через `context.appTheme`.
class AppGradients {
  static LinearGradient get appBackground => AppThemeExtension.dark.appBackground;
}

/// @deprecated Используйте `context.appTheme`.
class GlassStyle {
  static BorderRadius get radius => AppThemeExtension.dark.glassRadius;
  static Color get background => AppThemeExtension.dark.glassBackground;
  static Color get border => AppThemeExtension.dark.glassBorder;
}

ThemeData buildDarkTheme() => _buildTheme(AppThemeExtension.dark);

ThemeData buildLightTheme() => _buildTheme(AppThemeExtension.light);

ThemeData _buildTheme(AppThemeExtension ext) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: ext.primary,
    brightness: ext.isDark ? Brightness.dark : Brightness.light,
    primary: ext.primary,
    surface: ext.scaffoldBackground,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: ext.isDark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: ext.scaffoldBackground,
    primaryColor: ext.primary,
    colorScheme: colorScheme,
    extensions: [ext],
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: ext.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: ext.textPrimary),
      titleTextStyle: TextStyle(
        color: ext.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    ),
    cardTheme: CardTheme(
      elevation: ext.isDark ? 0 : 1,
      shadowColor: ext.shadowColor,
      shape: RoundedRectangleBorder(
        borderRadius: ext.glassRadius,
        side: BorderSide(color: ext.glassBorder, width: 1),
      ),
      color: ext.glassBackground,
    ),
    dividerColor: ext.glassBorder,
    textTheme: TextTheme(
      bodyLarge: TextStyle(color: ext.textPrimary),
      bodyMedium: TextStyle(color: ext.textSecondary),
      titleLarge: TextStyle(
        color: ext.textPrimary,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: TextStyle(
        color: ext.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) return ext.primary;
        return ext.textTertiary;
      }),
      trackColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return ext.primary.withOpacity(0.45);
        }
        return ext.backgroundTertiary;
      }),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: ext.primary,
      inactiveTrackColor: ext.backgroundTertiary,
      thumbColor: ext.primary,
      overlayColor: ext.primary.withOpacity(0.16),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: ext.navBarBackground,
      indicatorColor: ext.primary.withOpacity(0.18),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: ext.secondary,
      foregroundColor: ext.isDark ? Colors.white : Colors.white,
    ),
  );
}

/// Для обратной совместимости.
ThemeData buildAppTheme() => buildDarkTheme();
