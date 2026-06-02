import 'package:flutter/material.dart';
import 'package:bishkek_air/l10n/app_localizations.dart';
import 'package:bishkek_air/theme/app_theme_extension.dart';
import 'package:bishkek_air/utils/aqi_utils.dart';

class AqiIndicator extends StatelessWidget {
  const AqiIndicator({
    super.key,
    required this.aqi,
    this.heroTag,
    this.size = 140,
  });

  final int aqi;
  final String? heroTag;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final color = AqiUtils.colorForAqi(aqi);
    final label = context.l10n.aqiLevelLabel(aqi);

    final circle = RepaintBoundary(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withOpacity(0.25),
          border: Border.all(color: color, width: 4),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.35),
              blurRadius: 16,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$aqi',
              style: TextStyle(
                fontSize: size * 0.35,
                fontWeight: FontWeight.w800,
                color: theme.textPrimary,
              ),
            ),
            Text(
              context.l10n.aqi,
              style: TextStyle(
                fontSize: size * 0.1,
                color: theme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );

    return Column(
      children: [
        heroTag != null ? Hero(tag: heroTag!, child: circle) : circle,
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
              ),
        ),
      ],
    );
  }
}
