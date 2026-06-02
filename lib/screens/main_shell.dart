import 'package:flutter/material.dart';
import 'package:bishkek_air/screens/analytics_screen.dart';
import 'package:bishkek_air/screens/education_screen.dart';
import 'package:bishkek_air/screens/home_screen.dart';
import 'package:bishkek_air/screens/locations_screen.dart';
import 'package:bishkek_air/screens/map_screen.dart';
import 'package:bishkek_air/screens/settings_screen.dart';
import 'package:bishkek_air/l10n/app_localizations.dart';
import 'package:bishkek_air/theme/app_theme_extension.dart';
import 'package:bishkek_air/widgets/app_gradient_background.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _screens = [
    HomeScreen(),
    MapScreen(),
    AnalyticsScreen(),
    LocationsScreen(),
    EducationScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = context.appTheme;
    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: IndexedStack(
          index: _index,
          children: _screens,
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: theme.navBarBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.glassBorder),
              boxShadow: [
                BoxShadow(
                  color: theme.shadowColor,
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  label: l10n.navHome,
                  selected: _index == 0,
                  theme: theme,
                  onTap: () => setState(() => _index = 0),
                ),
                _NavItem(
                  icon: Icons.map_outlined,
                  label: l10n.navMap,
                  selected: _index == 1,
                  theme: theme,
                  onTap: () => setState(() => _index = 1),
                ),
                _NavItem(
                  icon: Icons.show_chart_rounded,
                  label: l10n.navStats,
                  selected: _index == 2,
                  theme: theme,
                  onTap: () => setState(() => _index = 2),
                ),
                _NavItem(
                  icon: Icons.place_outlined,
                  label: l10n.navCities,
                  selected: _index == 3,
                  theme: theme,
                  onTap: () => setState(() => _index = 3),
                ),
                _NavItem(
                  icon: Icons.chat_bubble_outline_rounded,
                  label: l10n.navHandbook,
                  selected: _index == 4,
                  theme: theme,
                  onTap: () => setState(() => _index = 4),
                ),
                _NavItem(
                  icon: Icons.settings_outlined,
                  label: l10n.navSettings,
                  selected: _index == 5,
                  theme: theme,
                  onTap: () => setState(() => _index = 5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.theme,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final AppThemeExtension theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? theme.navSelected : theme.navUnselected;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: theme.navSelected.withOpacity(0.35),
                            blurRadius: 14,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: Icon(icon, color: color, size: 19),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? theme.navSelectedLabel : theme.navUnselected,
                  fontSize: 10.2,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
