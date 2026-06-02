import 'package:flutter/material.dart';
import 'package:bishkek_air/l10n/app_localizations.dart';
import 'package:bishkek_air/theme/app_theme.dart';
import 'package:bishkek_air/theme/app_theme_extension.dart';

class PmProgressBar extends StatelessWidget {
  const PmProgressBar({
    super.key,
    required this.label,
    required this.value,
    required this.whoLimit,
    required this.pdkLimit,
    required this.unit,
  });

  final String label;
  final double value;
  final double whoLimit;
  final double pdkLimit;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final max = (pdkLimit * 1.5).clamp(whoLimit, double.infinity);
    final progress = (value / max).clamp(0.0, 1.0);

    Color barColor;
    if (value <= whoLimit) {
      barColor = AppColors.good;
    } else if (value <= pdkLimit) {
      barColor = AppColors.unhealthySensitive;
    } else {
      barColor = AppColors.unhealthy;
    }

    return RepaintBoundary(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: theme.textPrimary,
                ),
              ),
              Text(
                '${value.toStringAsFixed(1)} $unit',
                style: TextStyle(color: barColor, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 12,
                  backgroundColor: theme.backgroundTertiary.withOpacity(0.9),
                  valueColor: AlwaysStoppedAnimation(barColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              _LimitChip(
                label: context.l10n.whoLimit(whoLimit),
                color: Colors.green.shade700,
              ),
              const SizedBox(width: 8),
              _LimitChip(
                label: context.l10n.pdkLimit(pdkLimit),
                color: Colors.orange.shade700,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LimitChip extends StatelessWidget {
  const _LimitChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(label, style: TextStyle(fontSize: 10, color: color));
  }
}
