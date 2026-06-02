import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bishkek_air/screens/sensor_details_screen.dart';
import 'package:bishkek_air/l10n/app_localizations.dart';
import 'package:bishkek_air/models/weather.dart';
import 'package:bishkek_air/services/air_quality_provider.dart';
import 'package:bishkek_air/services/settings_service.dart';
import 'package:bishkek_air/services/weather_provider.dart';
import 'package:bishkek_air/theme/app_theme_extension.dart';
import 'package:bishkek_air/widgets/aqi_indicator.dart';
import 'package:bishkek_air/utils/aqi_utils.dart';
import 'package:bishkek_air/widgets/premium_metric_card.dart';
import 'package:bishkek_air/utils/weather_scene_utils.dart';
import 'package:bishkek_air/widgets/freshness_banner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final aq = context.read<AirQualityProvider>();
      final city = aq.selectedCity;
      aq.loadForCity(city);
      context.read<WeatherProvider>().loadForCity(city);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<AirQualityProvider, WeatherProvider, SettingsService>(
      builder: (context, aq, weather, settings, _) {
        final l10n = context.l10n;
        final theme = context.appTheme;
        final data = aq.current;
        final w = weather.current;
        final city = l10n.cityDisplayName(aq.selectedCity.name);
        final temp = w?.temperatureC ?? data?.temperature;
        final humidity = w?.humidity ?? data?.humidity?.round();
        final banner = FreshnessBanner(
          updatedAt: data?.updatedAt,
          maxAge: const Duration(minutes: 2),
        );

        return RefreshIndicator(
          onRefresh: () async {
            await Future.wait([aq.refresh(), weather.refresh()]);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverAppBar(
                floating: true,
                title: Text(l10n.appTitle),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.my_location),
                    tooltip: l10n.myLocation,
                    onPressed: (aq.loading || weather.loading)
                        ? null
                        : () async {
                            await aq.loadForCurrentLocation();
                            if (!context.mounted) return;
                            final wp = context.read<WeatherProvider>();
                            if (aq.lastLat != null && aq.lastLng != null) {
                              await wp.loadForCoordinates(aq.lastLat!, aq.lastLng!);
                            } else {
                              await wp.loadForCurrentLocation();
                            }
                          },
                  ),
                ],
              ),
              if (aq.loading || weather.loading)
                const SliverToBoxAdapter(
                  child: LinearProgressIndicator(),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      banner,
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: theme.heroCardGradient,
                          ),
                          borderRadius: theme.glassRadius,
                          border: Border.all(color: theme.glassBorder),
                          boxShadow: [
                            BoxShadow(
                              color: theme.shadowColor,
                              blurRadius: 30,
                              offset: const Offset(0, 14),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              city,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            if (data?.isCityAverage == true &&
                                data?.stationCount != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                l10n.cityAverageLabel(data!.stationCount!),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: theme.textSecondary,
                                ),
                              ),
                            ] else if (data?.stationName != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                data!.stationName!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: theme.textSecondary,
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            Center(
                              child: GestureDetector(
                                onTap: data == null
                                    ? null
                                    : () => Navigator.push(
                                          context,
                                          PageRouteBuilder(
                                            pageBuilder: (_, __, ___) =>
                                                SensorDetailsScreen(
                                              airQuality: data,
                                              heroTag: 'aqi-main',
                                            ),
                                            transitionsBuilder:
                                                (context, animation, _, child) {
                                              return FadeTransition(
                                                opacity: animation,
                                                child: child,
                                              );
                                            },
                                          ),
                                        ),
                                child: AqiIndicator(
                                  aqi: data?.aqi ?? 0,
                                  heroTag: 'aqi-main',
                                  size: 160,
                                ),
                              ),
                            ),
                            if (data?.updatedAt != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                '${l10n.updatedAt}: ${_formatUpdatedTime(data!.updatedAt!)}',
                                style: TextStyle(
                                  color: theme.textTertiary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (data != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.glassBackground,
                            borderRadius: theme.glassRadius,
                            border: Border.all(color: theme.glassBorder),
                          ),
                          child: Text(
                            l10n.healthAdvice(data.aqi),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: theme.textPrimary),
                          ),
                        ),
                      const SizedBox(height: 20),
                      PremiumMetricCard(
                        type: PremiumMetricType.temperature,
                        label: w != null ? l10n.tempWeather : l10n.temp,
                        value: temp != null ? settings.formatTemp(temp) : l10n.dash,
                        status: w != null
                            ? l10n.weatherDescription(w.weatherCode)
                            : l10n.dash,
                        weatherCode: w?.weatherCode ?? 0,
                        isDay: WeatherSceneUtils.isDayFromApi(
                          isDay: w?.isDay,
                          observedAt: w?.updatedAt,
                        ),
                        delay: const Duration(milliseconds: 80),
                      ),
                      const SizedBox(height: 10),
                      PremiumMetricCard(
                        type: PremiumMetricType.humidity,
                        label: w != null ? l10n.humidityWeather : l10n.humidity,
                        value: humidity != null ? '$humidity%' : l10n.dash,
                        status: humidity != null
                            ? l10n.humidityStatus(humidity)
                            : l10n.dash,
                        statusColor:
                            humidity != null ? humidityStatusColor(humidity) : null,
                        humidityPercent: humidity,
                        delay: const Duration(milliseconds: 160),
                      ),
                      const SizedBox(height: 10),
                      PremiumMetricCard(
                        type: PremiumMetricType.wind,
                        label: l10n.wind,
                        value: w?.windSpeedKmh != null
                            ? l10n.windSpeedKmh(w!.windSpeedKmh!.round())
                            : l10n.dash,
                        status: w?.windSpeedKmh != null
                            ? l10n.windStatus(w!.windSpeedKmh!)
                            : l10n.dash,
                        statusColor: w?.windSpeedKmh != null
                            ? windStatusColor(w!.windSpeedKmh!)
                            : null,
                        windSpeedKmh: w?.windSpeedKmh ?? 0,
                        delay: const Duration(milliseconds: 240),
                      ),
                      const SizedBox(height: 10),
                      PremiumMetricCard(
                        type: PremiumMetricType.pm25,
                        label: l10n.pm25,
                        value: data != null
                            ? l10n.pm25Value(data.pm25)
                            : l10n.dash,
                        status: data != null
                            ? l10n.aqiLevelLabel(data.aqi)
                            : l10n.dash,
                        statusColor:
                            data != null ? AqiUtils.colorForAqi(data.aqi) : null,
                        aqi: data?.aqi ?? 0,
                        delay: const Duration(milliseconds: 320),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatUpdatedTime(DateTime dt) {
    final local = dt.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(local.day)}.${two(local.month)} ${two(local.hour)}:${two(local.minute)}';
  }
}
