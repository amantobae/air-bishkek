import 'package:flutter/material.dart';

/// Семантические цвета и градиенты UI (зависят от светлой/тёмной темы).
@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.scaffoldBackground,
    required this.backgroundSecondary,
    required this.backgroundTertiary,
    required this.primary,
    required this.secondary,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textDisabled,
    required this.appBackground,
    required this.glassBackground,
    required this.glassBorder,
    required this.glassRadius,
    required this.cardSurface,
    required this.cardSurfaceAlt,
    required this.navBarBackground,
    required this.navSelected,
    required this.navUnselected,
    required this.navSelectedLabel,
    required this.shadowColor,
    required this.segmentTrack,
    required this.metricCardGradient,
    required this.heroCardGradient,
    required this.cityCardGradient,
    required this.cityCardSelectedEnd,
    required this.isDark,
  });

  final Color scaffoldBackground;
  final Color backgroundSecondary;
  final Color backgroundTertiary;
  final Color primary;
  final Color secondary;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textDisabled;
  final LinearGradient appBackground;
  final Color glassBackground;
  final Color glassBorder;
  final BorderRadius glassRadius;
  final Color cardSurface;
  final Color cardSurfaceAlt;
  final Color navBarBackground;
  final Color navSelected;
  final Color navUnselected;
  final Color navSelectedLabel;
  final Color shadowColor;
  final Color segmentTrack;
  final List<Color> metricCardGradient;
  final List<Color> heroCardGradient;
  /// Градиент карточки города (экран «Города»).
  final List<Color> cityCardGradient;
  /// Нижний/правый цвет градиента выбранной карточки.
  final Color cityCardSelectedEnd;
  final bool isDark;

  static const dark = AppThemeExtension(
    scaffoldBackground: Color(0xFF0D1117),
    backgroundSecondary: Color(0xFF161B22),
    backgroundTertiary: Color(0xFF1F2937),
    primary: Color(0xFF64FFDA),
    secondary: Color(0xFF00E5FF),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFD1D5DB),
    textTertiary: Color(0xFF9CA3AF),
    textDisabled: Color(0xFF6B7280),
    appBackground: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0D1117), Color(0xFF172033), Color(0xFF1B2735)],
    ),
    glassBackground: Color(0x14FFFFFF),
    glassBorder: Color(0x1FFFFFFF),
    glassRadius: BorderRadius.all(Radius.circular(28)),
    cardSurface: Color(0xEB121C2E),
    cardSurfaceAlt: Color(0xFF1A2332),
    navBarBackground: Color(0xEB0C1320),
    navSelected: Color(0xFF00E676),
    navUnselected: Color(0xFF808A9A),
    navSelectedLabel: Color(0xFFE8F5E9),
    shadowColor: Color(0x8C000000),
    segmentTrack: Color(0xFF0A121F),
    metricCardGradient: [Color(0xF21A2744), Color(0xEB121C2E)],
    heroCardGradient: [
      Color(0x1A64FFDA),
      Color(0x143A7BD5),
      Color(0x125C258D),
    ],
    cityCardGradient: [Color(0x1A1D4ED8), Color(0x141F2A56)],
    cityCardSelectedEnd: Color(0xFF1F2937),
    isDark: true,
  );

  static const light = AppThemeExtension(
    scaffoldBackground: Color(0xFFF4F9FC),
    backgroundSecondary: Color(0xFFFFFFFF),
    backgroundTertiary: Color(0xFFE8F0F6),
    primary: Color(0xFF0D9488),
    secondary: Color(0xFF0891B2),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textTertiary: Color(0xFF64748B),
    textDisabled: Color(0xFF94A3B8),
    appBackground: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFE8F4FC),
        Color(0xFFF0F9FF),
        Color(0xFFE6F7F5),
      ],
    ),
    glassBackground: Color(0xB8FFFFFF),
    glassBorder: Color(0xFFD6E4EF),
    glassRadius: BorderRadius.all(Radius.circular(28)),
    cardSurface: Color(0xF5FFFFFF),
    cardSurfaceAlt: Color(0xFFF8FCFF),
    navBarBackground: Color(0xF0FFFFFF),
    navSelected: Color(0xFF059669),
    navUnselected: Color(0xFF94A3B8),
    navSelectedLabel: Color(0xFF065F46),
    shadowColor: Color(0x1A0D9488),
    segmentTrack: Color(0xFFE2EEF5),
    metricCardGradient: [Color(0xFFF8FCFF), Color(0xFFEDF6FA)],
    heroCardGradient: [
      Color(0x332DD4BF),
      Color(0x2638BDF8),
      Color(0x1AA78BFA),
    ],
    cityCardGradient: [Color(0xFFFFFFFF), Color(0xFFC5D8E8)],
    cityCardSelectedEnd: Color(0xFFFFFFFF),
    isDark: false,
  );

  Color get onPrimary => isDark ? const Color(0xFF0A121F) : Colors.white;

  @override
  AppThemeExtension copyWith({
    Color? scaffoldBackground,
    Color? backgroundSecondary,
    Color? backgroundTertiary,
    Color? primary,
    Color? secondary,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textDisabled,
    LinearGradient? appBackground,
    Color? glassBackground,
    Color? glassBorder,
    BorderRadius? glassRadius,
    Color? cardSurface,
    Color? cardSurfaceAlt,
    Color? navBarBackground,
    Color? navSelected,
    Color? navUnselected,
    Color? navSelectedLabel,
    Color? shadowColor,
    Color? segmentTrack,
    List<Color>? metricCardGradient,
    List<Color>? heroCardGradient,
    List<Color>? cityCardGradient,
    Color? cityCardSelectedEnd,
    bool? isDark,
  }) {
    return AppThemeExtension(
      scaffoldBackground: scaffoldBackground ?? this.scaffoldBackground,
      backgroundSecondary: backgroundSecondary ?? this.backgroundSecondary,
      backgroundTertiary: backgroundTertiary ?? this.backgroundTertiary,
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textDisabled: textDisabled ?? this.textDisabled,
      appBackground: appBackground ?? this.appBackground,
      glassBackground: glassBackground ?? this.glassBackground,
      glassBorder: glassBorder ?? this.glassBorder,
      glassRadius: glassRadius ?? this.glassRadius,
      cardSurface: cardSurface ?? this.cardSurface,
      cardSurfaceAlt: cardSurfaceAlt ?? this.cardSurfaceAlt,
      navBarBackground: navBarBackground ?? this.navBarBackground,
      navSelected: navSelected ?? this.navSelected,
      navUnselected: navUnselected ?? this.navUnselected,
      navSelectedLabel: navSelectedLabel ?? this.navSelectedLabel,
      shadowColor: shadowColor ?? this.shadowColor,
      segmentTrack: segmentTrack ?? this.segmentTrack,
      metricCardGradient: metricCardGradient ?? this.metricCardGradient,
      heroCardGradient: heroCardGradient ?? this.heroCardGradient,
      cityCardGradient: cityCardGradient ?? this.cityCardGradient,
      cityCardSelectedEnd: cityCardSelectedEnd ?? this.cityCardSelectedEnd,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) return this;
    return t < 0.5 ? this : other;
  }
}

extension AppThemeContext on BuildContext {
  AppThemeExtension get appTheme =>
      Theme.of(this).extension<AppThemeExtension>() ?? AppThemeExtension.dark;
}
