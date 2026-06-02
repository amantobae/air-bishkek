import 'package:flutter/material.dart';

/// Текущая погода (Open-Meteo).
class WeatherData {
  const WeatherData({
    required this.temperatureC,
    required this.humidity,
    required this.weatherCode,
    this.isDay,
    this.apparentTemperatureC,
    this.windSpeedKmh,
    this.updatedAt,
  });

  final double temperatureC;
  final int humidity;
  /// Код WMO (Open-Meteo).
  final int weatherCode;
  /// День (1) или ночь (0) в часовом поясе точки запроса.
  final bool? isDay;
  final double? apparentTemperatureC;
  final double? windSpeedKmh;
  final DateTime? updatedAt;

  factory WeatherData.fromOpenMeteoJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>? ?? {};
    return WeatherData(
      temperatureC: (current['temperature_2m'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).round(),
      weatherCode: (current['weather_code'] as num?)?.toInt() ?? 0,
      isDay: _parseIsDay(current['is_day']),
      apparentTemperatureC: (current['apparent_temperature'] as num?)?.toDouble(),
      windSpeedKmh: (current['wind_speed_10m'] as num?)?.toDouble(),
      updatedAt: current['time'] != null
          ? DateTime.tryParse(current['time'] as String)
          : null,
    );
  }

  static bool? _parseIsDay(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is num) return value != 0;
    return null;
  }
}

Color humidityStatusColor(int percent) {
  if (percent >= 30 && percent <= 60) {
    return const Color(0xFF00E676);
  }
  if (percent < 30) return const Color(0xFF64B5F6);
  return const Color(0xFFFFB74D);
}

Color windStatusColor(double kmh) {
  if (kmh < 12) return const Color(0xFF64B5F6);
  if (kmh < 25) return const Color(0xFF4FC3F7);
  return const Color(0xFFFFB74D);
}
