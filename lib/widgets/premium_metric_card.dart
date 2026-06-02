import 'package:flutter/material.dart';
import 'package:bishkek_air/theme/app_theme_extension.dart';
import 'package:bishkek_air/utils/weather_scene_utils.dart';
import 'package:bishkek_air/widgets/metric_card_illustrations.dart';

enum PremiumMetricType { temperature, humidity, wind, pm25 }

class PremiumMetricCard extends StatefulWidget {
  const PremiumMetricCard({
    super.key,
    required this.type,
    required this.label,
    required this.value,
    required this.status,
    this.statusColor,
    this.delay = Duration.zero,
    this.weatherCode = 0,
    this.isDay = true,
    this.humidityPercent,
    this.windSpeedKmh,
    this.aqi,
  });

  final PremiumMetricType type;
  final String label;
  final String value;
  final String status;
  final Color? statusColor;
  final Duration delay;
  final int weatherCode;
  final bool isDay;
  final int? humidityPercent;
  final double? windSpeedKmh;
  final int? aqi;

  @override
  State<PremiumMetricCard> createState() => _PremiumMetricCardState();
}

class _PremiumMetricCardState extends State<PremiumMetricCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    Future.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: theme.metricCardGradient,
            ),
            border: Border.all(color: theme.glassBorder),
            boxShadow: [
              BoxShadow(
                color: theme.shadowColor,
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 110,
                child: _buildIllustration(theme),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 112, 14),
                child: Row(
                  children: [
                    _MetricIconBox(
                      type: widget.type,
                      primary: theme.primary,
                      weatherCode: widget.weatherCode,
                      isDay: widget.isDay,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            widget.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: theme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.value,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: theme.textPrimary,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.status,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: widget.statusColor ?? theme.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIllustration(AppThemeExtension theme) {
    switch (widget.type) {
      case PremiumMetricType.temperature:
        return WeatherSceneIllustration(
          weatherCode: widget.weatherCode,
          isDay: widget.isDay,
          isUiDark: theme.isDark,
        );
      case PremiumMetricType.humidity:
        return HumidityGaugeIllustration(
          percent: (widget.humidityPercent ?? 0).toDouble(),
          accent: theme.primary,
        );
      case PremiumMetricType.wind:
        return WindSceneIllustration(
          speedKmh: widget.windSpeedKmh ?? 0,
          isUiDark: theme.isDark,
        );
      case PremiumMetricType.pm25:
        return AqiRingIllustration(
          aqi: widget.aqi ?? 0,
          textPrimary: theme.textPrimary,
          textTertiary: theme.textTertiary,
        );
    }
  }
}

class _MetricIconBox extends StatelessWidget {
  const _MetricIconBox({
    required this.type,
    required this.primary,
    this.weatherCode = 0,
    this.isDay = true,
  });

  final PremiumMetricType type;
  final Color primary;
  final int weatherCode;
  final bool isDay;

  IconData _temperatureIcon() {
    final kind = WeatherSceneUtils.kindFromWmo(weatherCode);
    return switch (kind) {
      WeatherSceneKind.thunderstorm => Icons.thunderstorm_rounded,
      WeatherSceneKind.rain || WeatherSceneKind.drizzle => Icons.water_drop_rounded,
      WeatherSceneKind.snow => Icons.ac_unit_rounded,
      WeatherSceneKind.fog => Icons.foggy,
      WeatherSceneKind.overcast => Icons.cloud_rounded,
      WeatherSceneKind.partlyCloudy => Icons.wb_cloudy_rounded,
      WeatherSceneKind.clear => isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round,
    };
  }

  @override
  Widget build(BuildContext context) {
    final (gradient, icon) = switch (type) {
      PremiumMetricType.temperature => (
          isDay
              ? const [Color(0xFF0288D1), Color(0xFF01579B)]
              : const [Color(0xFF1E3A5F), Color(0xFF0D2137)],
          _temperatureIcon(),
        ),
      PremiumMetricType.humidity => (
          const [Color(0xFF00897B), Color(0xFF004D40)],
          Icons.water_drop_outlined,
        ),
      PremiumMetricType.wind => (
          const [Color(0xFF1A237E), Color(0xFF0D47A1)],
          Icons.air,
        ),
      PremiumMetricType.pm25 => (
          const [Color(0xFF6A1B9A), Color(0xFF311B92)],
          Icons.blur_on,
        ),
    };

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 24),
    );
  }
}
