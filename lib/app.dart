import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:bishkek_air/l10n/app_localizations.dart';
import 'package:bishkek_air/l10n/locale_controller.dart';
import 'package:bishkek_air/screens/main_shell.dart';
import 'package:bishkek_air/services/air_quality_provider.dart';
import 'package:bishkek_air/services/settings_service.dart';
import 'package:bishkek_air/services/weather_provider.dart';
import 'package:bishkek_air/theme/app_theme.dart';

class CleanAirApp extends StatelessWidget {
  const CleanAirApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleController()..load()),
        ChangeNotifierProvider(create: (_) => SettingsService()..load()),
        ChangeNotifierProvider(create: (_) => AirQualityProvider()),
        ChangeNotifierProvider(create: (_) => WeatherProvider()),
      ],
      child: Consumer2<LocaleController, SettingsService>(
        builder: (context, localeController, settings, _) {
          return MaterialApp(
            title: 'CleanAir KG',
            debugShowCheckedModeBanner: false,
            theme: buildLightTheme(),
            darkTheme: buildDarkTheme(),
            themeMode: settings.themeMode,
            locale: localeController.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localeListResolutionCallback: (locales, supported) {
              if (locales == null || locales.isEmpty) {
                return supported.first;
              }
              for (final locale in locales) {
                for (final supportedLocale in supported) {
                  if (supportedLocale.languageCode == locale.languageCode) {
                    return supportedLocale;
                  }
                }
              }
              return supported.first;
            },
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const _ForegroundAutoRefresh(child: MainShell()),
          );
        },
      ),
    );
  }
}

class _ForegroundAutoRefresh extends StatefulWidget {
  const _ForegroundAutoRefresh({required this.child});

  final Widget child;

  @override
  State<_ForegroundAutoRefresh> createState() => _ForegroundAutoRefreshState();
}

class _ForegroundAutoRefreshState extends State<_ForegroundAutoRefresh> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final aq = context.read<AirQualityProvider>();
      final weather = context.read<WeatherProvider>();
      aq.startForegroundAutoRefresh(interval: const Duration(minutes: 1));
      weather.loadForCity(aq.selectedCity);
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
