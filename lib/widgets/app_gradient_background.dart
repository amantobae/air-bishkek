import 'package:flutter/material.dart';
import 'package:bishkek_air/theme/app_theme_extension.dart';

/// Фон экрана с тематическим градиентом.
class AppGradientBackground extends StatelessWidget {
  const AppGradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Container(
      decoration: BoxDecoration(gradient: theme.appBackground),
      child: child,
    );
  }
}
