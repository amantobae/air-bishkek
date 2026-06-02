import 'package:flutter/material.dart';

import 'package:bishkek_air/l10n/app_localizations.dart';

import 'package:bishkek_air/models/air_quality.dart';

import 'package:bishkek_air/models/sensor_station.dart';

import 'package:bishkek_air/theme/app_theme_extension.dart';
import 'package:bishkek_air/widgets/app_gradient_background.dart';

import 'package:bishkek_air/utils/aqi_utils.dart';

import 'package:bishkek_air/widgets/aqi_indicator.dart';

import 'package:bishkek_air/widgets/disclaimer_banner.dart';

import 'package:bishkek_air/widgets/pm_progress_bar.dart';



class SensorDetailsScreen extends StatelessWidget {

  const SensorDetailsScreen({

    super.key,

    required this.airQuality,

    this.heroTag,

  });



  final AirQuality airQuality;

  final String? heroTag;



  factory SensorDetailsScreen.fromStation({

    required SensorStation station,

    String? heroTag,

  }) {

    return SensorDetailsScreen(

      heroTag: heroTag,

      airQuality: AirQuality(

        aqi: station.aqi,

        pm25: station.pm25,

        pm10: station.pm10,

        no2: station.no2,

        so2: station.so2,

        stationName: station.name,

        city: 'Бишкек',

        updatedAt: DateTime.now(),

      ),

    );

  }



  @override

  Widget build(BuildContext context) {

    final l10n = context.l10n;

    final theme = context.appTheme;

    final aq = airQuality;

    final title = aq.isCityAverage

        ? l10n.cityDisplayName(aq.city ?? l10n.cityAverageTitle)

        : (aq.stationName ?? l10n.sensorDetails);



    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(title),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          foregroundColor: theme.textPrimary,
          iconTheme: IconThemeData(color: theme.textPrimary),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [

          if (aq.isCityAverage && aq.stationCount != null)

            Padding(

              padding: const EdgeInsets.only(bottom: 12),

              child: Text(

                l10n.cityAverageLabel(aq.stationCount!),

                textAlign: TextAlign.center,

                style: TextStyle(color: theme.textSecondary),

              ),

            ),

          const DisclaimerBanner(),

          const SizedBox(height: 24),

          Center(

            child: AqiIndicator(

              aqi: aq.aqi,

              heroTag: heroTag,

              size: 120,

            ),

          ),

          const SizedBox(height: 16),

          Card(

            child: ListTile(

              leading: const Icon(Icons.health_and_safety),

              title: Text(l10n.aqiLevelLabel(aq.aqi)),

              subtitle: Text(l10n.healthAdvice(aq.aqi)),

            ),

          ),

          const SizedBox(height: 16),

          Text(

            l10n.pollutantConcentrations,

            style: Theme.of(context).textTheme.titleMedium,

          ),

          const SizedBox(height: 12),

          PmProgressBar(

            label: l10n.pm25,

            value: aq.pm25,

            whoLimit: AqiUtils.whoPm25,

            pdkLimit: AqiUtils.pdkPm25,

            unit: l10n.unitUg,

          ),

          const SizedBox(height: 16),

          PmProgressBar(

            label: 'PM10',

            value: aq.pm10,

            whoLimit: AqiUtils.whoPm10,

            pdkLimit: AqiUtils.pdkPm10,

            unit: l10n.unitUg,

          ),

          if (aq.no2 != null) ...[

            const SizedBox(height: 16),

            PmProgressBar(

              label: 'NO₂',

              value: aq.no2!,

              whoLimit: AqiUtils.whoNo2,

              pdkLimit: AqiUtils.pdkNo2,

              unit: l10n.unitUg,

            ),

          ],

          if (aq.so2 != null) ...[

            const SizedBox(height: 16),

            PmProgressBar(

              label: 'SO₂',

              value: aq.so2!,

              whoLimit: AqiUtils.whoSo2,

              pdkLimit: AqiUtils.pdkSo2,

              unit: l10n.unitUg,

            ),

          ],

          const SizedBox(height: 24),

          Text(

            l10n.limitsComparison,

            style: TextStyle(fontSize: 12, color: theme.textTertiary),

          ),

          ],
        ),
      ),
    );
  }
}


