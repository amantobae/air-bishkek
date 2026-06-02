import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import 'package:bishkek_air/l10n/app_localizations.dart';

import 'package:bishkek_air/models/location_city.dart';

import 'package:bishkek_air/services/air_quality_provider.dart';

import 'package:bishkek_air/services/weather_provider.dart';

import 'package:bishkek_air/theme/app_theme.dart';

import 'package:bishkek_air/theme/app_theme_extension.dart';



class LocationsScreen extends StatelessWidget {

  const LocationsScreen({super.key});



  @override

  Widget build(BuildContext context) {

    final l10n = context.l10n;

    final theme = context.appTheme;

    final selected = context.watch<AirQualityProvider>().selectedCity;



    return Scaffold(

      backgroundColor: Colors.transparent,

      appBar: AppBar(title: Text(l10n.citiesTitle)),

      body: ListView.builder(

        padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),

        itemCount: LocationCity.kyrgyzstanCities.length,

        itemBuilder: (context, index) {

          final city = LocationCity.kyrgyzstanCities[index];

          final isSelected = city.name == selected.name;

          final accent = isSelected

              ? AppColors.good

              : Color.lerp(theme.secondary, AppColors.veryUnhealthy, index / 8)!;



          return Padding(

            padding: const EdgeInsets.only(bottom: 10),

            child: InkWell(

              borderRadius: BorderRadius.circular(18),

              onTap: () async {

                await Future.wait([

                  context.read<AirQualityProvider>().loadForCity(city),

                  context.read<WeatherProvider>().loadForCity(city),

                ]);

                if (context.mounted) {

                  ScaffoldMessenger.of(context).showSnackBar(

                    SnackBar(

                      content: Text(

                        l10n.selectedSnack(l10n.cityDisplayName(city.name)),

                      ),

                    ),

                  );

                }

              },

              child: AnimatedContainer(

                duration: const Duration(milliseconds: 220),

                curve: Curves.easeOut,

                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),

                decoration: BoxDecoration(

                  borderRadius: BorderRadius.circular(18),

                  border: Border.all(

                    color: isSelected

                        ? accent.withOpacity(0.75)

                        : theme.glassBorder,

                    width: isSelected ? 1.2 : 1,

                  ),

                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isSelected
                        ? [
                            accent.withOpacity(theme.isDark ? 0.22 : 0.16),
                            theme.cityCardSelectedEnd,
                          ]
                        : theme.cityCardGradient,
                  ),

                  boxShadow: [

                    if (isSelected)

                      BoxShadow(

                        color: accent.withOpacity(0.28),

                        blurRadius: 18,

                        spreadRadius: 1,

                      )

                    else if (!theme.isDark)
                      BoxShadow(
                        color: const Color(0x330F172A),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),

                  ],

                ),

                child: Row(

                  children: [

                    Container(

                      width: 42,

                      height: 42,

                      decoration: BoxDecoration(

                        shape: BoxShape.circle,

                        gradient: RadialGradient(

                          colors: [

                            accent.withOpacity(0.4),

                            accent.withOpacity(0.18),

                          ],

                        ),

                        border: Border.all(color: accent.withOpacity(0.45)),

                      ),

                      child: Icon(

                        Icons.location_city_rounded,

                        size: 20,

                        color: theme.textPrimary,

                      ),

                    ),

                    const SizedBox(width: 12),

                    Expanded(

                      child: Column(

                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [

                          Text(

                            l10n.cityDisplayName(city.name),

                            style: TextStyle(

                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,

                              color: theme.textPrimary,

                              fontSize: 18,

                            ),

                          ),

                          const SizedBox(height: 2),

                          Text(

                            city.region ?? '—',

                            style: TextStyle(

                              color: theme.textSecondary,

                              fontSize: 14,

                            ),

                          ),

                        ],

                      ),

                    ),

                    const SizedBox(width: 8),

                    AnimatedOpacity(

                      duration: const Duration(milliseconds: 200),

                      opacity: isSelected ? 1 : 0.4,

                      child: Container(

                        width: 26,

                        height: 26,

                        decoration: BoxDecoration(

                          shape: BoxShape.circle,

                          color: isSelected

                              ? accent.withOpacity(0.15)

                              : theme.glassBackground,

                          border: Border.all(

                            color: isSelected

                                ? accent.withOpacity(0.9)

                                : theme.glassBorder,

                          ),

                        ),

                        child: Icon(

                          isSelected ? Icons.check_rounded : Icons.arrow_forward_ios_rounded,

                          size: isSelected ? 16 : 12,

                          color: isSelected ? accent : theme.textTertiary,

                        ),

                      ),

                    ),

                  ],

                ),

              ),

            ),

          );

        },

      ),

    );

  }

}


