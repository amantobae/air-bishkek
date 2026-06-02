import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bishkek_air/l10n/app_localizations.dart';
import 'package:bishkek_air/l10n/locale_controller.dart';
import 'package:bishkek_air/services/settings_service.dart';
import 'package:bishkek_air/theme/app_theme_extension.dart';
import 'package:bishkek_air/widgets/app_gradient_background.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _notifySteps = [15, 30, 45, 60, 120];

  static int _nearestNotifyIndex(int minutes) {
    var best = 0;
    var diff = 9999;
    for (var i = 0; i < _notifySteps.length; i++) {
      final d = (minutes - _notifySteps[i]).abs();
      if (d < diff) {
        diff = d;
        best = i;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.watch<SettingsService>();
    final localeController = context.watch<LocaleController>();
    final notifyIndex = _nearestNotifyIndex(settings.notifyIntervalMinutes);
    final theme = context.appTheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppGradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              const SizedBox(height: 8),
              Text(
                l10n.settingsTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: theme.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 26,
                    ),
              ),
              const SizedBox(height: 24),
              _SettingsCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        _TealIconBadge(icon: Icons.palette_outlined, theme: theme),
                        const SizedBox(width: 10),
                        Text(
                          l10n.themeAppearance,
                          style: TextStyle(
                            color: theme.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _ThemeModeControl(
                      themeMode: settings.themeMode,
                      labels: (
                        light: l10n.themeLight,
                        dark: l10n.themeDark,
                        system: l10n.themeSystem,
                      ),
                      onChanged: settings.setThemeMode,
                      trackColor: theme.segmentTrack,
                      selectedColor: theme.primary,
                      onPrimary: theme.onPrimary,
                      unselectedText: theme.textPrimary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _SettingsCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        _TealIconBadge(icon: Icons.translate_rounded, theme: theme),
                        const SizedBox(width: 10),
                        Text(
                          l10n.language,
                          style: TextStyle(
                            color: theme.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _LanguageSegmentedControl(
                      selectedCode: localeController.locale.languageCode,
                      trackColor: theme.segmentTrack,
                      selectedColor: theme.primary,
                      onPrimary: theme.onPrimary,
                      unselectedText: theme.textPrimary,
                      options: [
                        (code: 'ru', label: l10n.languageRu),
                        (code: 'ky', label: l10n.languageKy),
                        (code: 'en', label: l10n.languageEn),
                      ],
                      onSelected: localeController.setLocale,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _SettingsCard(
                child: Row(
                  children: [
                    _TealIconBadge(icon: Icons.thermostat_rounded, theme: theme),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.tempCelsius,
                            style: TextStyle(
                              color: theme.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            settings.useCelsius ? l10n.celsius : l10n.fahrenheit,
                            style: TextStyle(
                              color: theme.textTertiary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: settings.useCelsius,
                      onChanged: settings.setUseCelsius,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _SettingsCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _TealIconBadge(icon: Icons.notifications_none_rounded, theme: theme),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.notifyInterval,
                                style: TextStyle(
                                  color: theme.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.notifyIntervalSubtitle(
                                  settings.notifyIntervalMinutes,
                                ),
                                style: TextStyle(
                                  color: theme.textTertiary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Slider(
                      value: notifyIndex.toDouble(),
                      min: 0,
                      max: (_notifySteps.length - 1).toDouble(),
                      divisions: _notifySteps.length - 1,
                      onChanged: (v) => settings.setNotifyIntervalMinutes(
                        _notifySteps[v.round()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _SettingsCard(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {},
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          _TealIconBadge(icon: Icons.eco_rounded, theme: theme),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.appTitle,
                                  style: TextStyle(
                                    color: theme.textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.aboutSubtitle,
                                  style: TextStyle(
                                    color: theme.textTertiary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: theme.textTertiary.withOpacity(0.8),
                            size: 26,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardSurfaceAlt,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.glassBorder),
        boxShadow: theme.isDark
            ? null
            : [
                BoxShadow(
                  color: theme.shadowColor,
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: child,
    );
  }
}

class _TealIconBadge extends StatelessWidget {
  const _TealIconBadge({required this.icon, required this.theme});

  final IconData icon;
  final AppThemeExtension theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.primary.withOpacity(0.12),
        border: Border.all(color: theme.primary.withOpacity(0.28)),
      ),
      child: Icon(icon, color: theme.primary, size: 22),
    );
  }
}

class _ThemeModeControl extends StatelessWidget {
  const _ThemeModeControl({
    required this.themeMode,
    required this.labels,
    required this.onChanged,
    required this.trackColor,
    required this.selectedColor,
    required this.onPrimary,
    required this.unselectedText,
  });

  final ThemeMode themeMode;
  final ({String light, String dark, String system}) labels;
  final ValueChanged<ThemeMode> onChanged;
  final Color trackColor;
  final Color selectedColor;
  final Color onPrimary;
  final Color unselectedText;

  String get _selectedKey => switch (themeMode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        _ => 'system',
      };

  @override
  Widget build(BuildContext context) {
    return _SegmentRow(
      selectedKey: _selectedKey,
      trackColor: trackColor,
      selectedColor: selectedColor,
      onPrimary: onPrimary,
      unselectedText: unselectedText,
      compact: true,
      options: [
        (key: 'light', label: labels.light),
        (key: 'dark', label: labels.dark),
        (key: 'system', label: labels.system),
      ],
      onSelected: (key) {
        onChanged(switch (key) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        });
      },
    );
  }
}

class _LanguageSegmentedControl extends StatelessWidget {
  const _LanguageSegmentedControl({
    required this.selectedCode,
    required this.options,
    required this.onSelected,
    required this.trackColor,
    required this.selectedColor,
    required this.onPrimary,
    required this.unselectedText,
  });

  final String selectedCode;
  final List<({String code, String label})> options;
  final ValueChanged<Locale> onSelected;
  final Color trackColor;
  final Color selectedColor;
  final Color onPrimary;
  final Color unselectedText;

  @override
  Widget build(BuildContext context) {
    return _SegmentRow(
      selectedKey: selectedCode,
      trackColor: trackColor,
      selectedColor: selectedColor,
      onPrimary: onPrimary,
      unselectedText: unselectedText,
      compact: options.length > 2,
      options: [
        for (final o in options) (key: o.code, label: o.label),
      ],
      onSelected: (key) => onSelected(Locale(key)),
    );
  }
}

class _SegmentRow extends StatelessWidget {
  const _SegmentRow({
    required this.selectedKey,
    required this.options,
    required this.onSelected,
    required this.trackColor,
    required this.selectedColor,
    required this.onPrimary,
    required this.unselectedText,
    this.compact = false,
  });

  final String selectedKey;
  final List<({String key, String label})> options;
  final ValueChanged<String> onSelected;
  final Color trackColor;
  final Color selectedColor;
  final Color onPrimary;
  final Color unselectedText;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: trackColor.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          for (final option in options)
            Expanded(
              child: _SegmentOption(
                label: option.label,
                selected: selectedKey == option.key,
                compact: compact,
                selectedColor: selectedColor,
                onPrimary: onPrimary,
                unselectedText: unselectedText,
                onTap: () => onSelected(option.key),
              ),
            ),
        ],
      ),
    );
  }
}

class _SegmentOption extends StatelessWidget {
  const _SegmentOption({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.selectedColor,
    required this.onPrimary,
    required this.unselectedText,
    this.compact = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color selectedColor;
  final Color onPrimary;
  final Color unselectedText;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: EdgeInsets.symmetric(vertical: compact ? 8 : 10, horizontal: 2),
          decoration: BoxDecoration(
            color: selected ? selectedColor : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (selected && !compact) ...[
                Icon(Icons.check_rounded, size: 16, color: onPrimary),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? onPrimary : unselectedText,
                    fontWeight: FontWeight.w600,
                    fontSize: compact ? 11 : 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
