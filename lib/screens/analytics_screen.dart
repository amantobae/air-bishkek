import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bishkek_air/l10n/app_localizations.dart';
import 'package:bishkek_air/services/air_quality_provider.dart';
import 'package:bishkek_air/theme/app_theme_extension.dart';
import 'package:bishkek_air/widgets/disclaimer_banner.dart';

enum AnalyticsPeriod { day, week, month }

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  AnalyticsPeriod _period = AnalyticsPeriod.day;

  List<AirHistoryPoint> _pointsForPeriod(
    List<AirHistoryPoint> history,
    AnalyticsPeriod period,
    String city,
  ) {
    final now = DateTime.now();
    final start = switch (period) {
      AnalyticsPeriod.day => now.subtract(const Duration(hours: 24)),
      AnalyticsPeriod.week => now.subtract(const Duration(days: 7)),
      AnalyticsPeriod.month => now.subtract(const Duration(days: 30)),
    };

    final points = history
        .where((p) => p.city == city && p.timestamp.isAfter(start))
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    return points;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = context.appTheme;
    final provider = context.watch<AirQualityProvider>();
    final selectedCity =
        l10n.cityDisplayName(provider.selectedCity.name);
    final points = _pointsForPeriod(provider.history, _period, selectedCity);

    final aqiValues = points.map((e) => e.aqi.toDouble()).toList();
    final pmValues = points.map((e) => e.pm25).toList();

    final spots = aqiValues
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value))
        .toList();

    final maxAqi = (aqiValues.isEmpty
        ? 100.0
        : (aqiValues.reduce((a, b) => a > b ? a : b) + 20).clamp(80, 500))
        .toDouble();
    final maxPm = (pmValues.isEmpty
        ? 60.0
        : (pmValues.reduce((a, b) => a > b ? a : b) + 10).clamp(30, 300))
        .toDouble();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(l10n.statsTitle)),
      body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const DisclaimerBanner(),
            const SizedBox(height: 16),
            SegmentedButton<AnalyticsPeriod>(
            style: ButtonStyle(
              backgroundColor: MaterialStateProperty.resolveWith((states) {
                if (states.contains(MaterialState.selected)) {
                  return theme.primary.withOpacity(0.2);
                }
                return theme.backgroundSecondary.withOpacity(0.85);
              }),
              foregroundColor: MaterialStateProperty.resolveWith((states) {
                if (states.contains(MaterialState.selected)) {
                  return theme.textPrimary;
                }
                return theme.textSecondary;
              }),
              side: MaterialStateProperty.all(
                BorderSide(color: theme.glassBorder),
              ),
              textStyle: MaterialStateProperty.resolveWith((states) {
                return TextStyle(
                  color: states.contains(MaterialState.selected)
                      ? theme.textPrimary
                      : theme.textSecondary,
                  fontWeight: FontWeight.w600,
                );
              }),
            ),
            segments: [
              ButtonSegment(value: AnalyticsPeriod.day, label: Text(l10n.periodDay)),
              ButtonSegment(value: AnalyticsPeriod.week, label: Text(l10n.periodWeek)),
              ButtonSegment(value: AnalyticsPeriod.month, label: Text(l10n.periodMonth)),
            ],
            selected: {_period},
            onSelectionChanged: (s) => setState(() => _period = s.first),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.cityStats(selectedCity),
            style: TextStyle(color: theme.textSecondary, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          if (points.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  l10n.notEnoughData(selectedCity),
                  style: TextStyle(color: theme.textSecondary),
                ),
              ),
            ),
          if (points.isNotEmpty) ...[
            Text(
              '${l10n.recordsCount}: ${points.length}',
              style: TextStyle(color: theme.textSecondary),
            ),
            const SizedBox(height: 8),
          ],
          Text(l10n.aqi, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: maxAqi,
                gridData: FlGridData(show: true, drawVerticalLine: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      getTitlesWidget: (v, _) => Text(v.toInt().toString()),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) {
                        if (_period == AnalyticsPeriod.day &&
                            v.toInt() % 15 != 0) {
                          return const SizedBox.shrink();
                        }
                        return Text('${v.toInt()}');
                      },
                    ),
                  ),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: Theme.of(context).primaryColor,
                    barWidth: 3,
                    dotData: FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: Theme.of(context).primaryColor.withOpacity(0.15),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(l10n.pm25ChartTitle, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxPm,
                barTouchData: BarTouchData(enabled: true),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 28),
                  ),
                  bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(show: true, drawVerticalLine: false),
                borderData: FlBorderData(show: false),
                barGroups: pmValues
                    .take(_period == AnalyticsPeriod.month ? 40 : pmValues.length)
                    .toList()
                    .asMap()
                    .entries
                    .map(
                      (e) => BarChartGroupData(
                        x: e.key,
                        barRods: [
                          BarChartRodData(
                            toY: e.value,
                            color: Theme.of(context).primaryColor,
                            width: 8,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
            const SizedBox(height: 12),
            Text(
              l10n.chartsNote,
              style: TextStyle(fontSize: 12, color: theme.textTertiary),
            ),
          ],
        ),
    );
  }
}
