import 'package:flutter/material.dart';
import 'package:bishkek_air/theme/app_theme.dart';

enum AqiLevel {
  good,
  moderate,
  unhealthySensitive,
  unhealthy,
  veryUnhealthy,
  hazardous,
}

class AqiUtils {
  static AqiLevel levelFromAqi(int aqi) {
    if (aqi <= 50) return AqiLevel.good;
    if (aqi <= 100) return AqiLevel.moderate;
    if (aqi <= 150) return AqiLevel.unhealthySensitive;
    if (aqi <= 200) return AqiLevel.unhealthy;
    if (aqi <= 300) return AqiLevel.veryUnhealthy;
    return AqiLevel.hazardous;
  }

  static Color colorForAqi(int aqi) {
    switch (levelFromAqi(aqi)) {
      case AqiLevel.good:
        return AppColors.good;
      case AqiLevel.moderate:
        return AppColors.moderate;
      case AqiLevel.unhealthySensitive:
        return AppColors.unhealthySensitive;
      case AqiLevel.unhealthy:
        return AppColors.unhealthy;
      case AqiLevel.veryUnhealthy:
        return AppColors.veryUnhealthy;
      case AqiLevel.hazardous:
        return AppColors.hazardous;
    }
  }

  static String labelForAqi(int aqi) {
    switch (levelFromAqi(aqi)) {
      case AqiLevel.good:
        return 'Хорошо';
      case AqiLevel.moderate:
        return 'Умеренно';
      case AqiLevel.unhealthySensitive:
        return 'Нездорово для чувствительных';
      case AqiLevel.unhealthy:
        return 'Нездорово';
      case AqiLevel.veryUnhealthy:
        return 'Очень нездорово';
      case AqiLevel.hazardous:
        return 'Опасно';
    }
  }

  /// Нормы ВОЗ (мкг/м³, суточные ориентиры).
  static const whoPm25 = 15.0;
  static const whoPm10 = 45.0;
  static const whoNo2 = 25.0;
  static const whoSo2 = 40.0;

  /// Местные ПДК КР (мкг/м³).
  static const pdkPm25 = 35.0;
  static const pdkPm10 = 60.0;
  static const pdkNo2 = 100.0;
  static const pdkSo2 = 160.0;
}
