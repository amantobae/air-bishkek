import 'package:flutter/material.dart';
import 'package:bishkek_air/l10n/app_localizations.dart';
import 'package:bishkek_air/theme/app_theme.dart';
import 'package:bishkek_air/theme/app_theme_extension.dart';
import 'package:bishkek_air/widgets/disclaimer_banner.dart';

class FreshnessBanner extends StatelessWidget {
  const FreshnessBanner({
    super.key,
    required this.updatedAt,
    required this.maxAge,
  });

  final DateTime? updatedAt;
  final Duration maxAge;

  @override
  Widget build(BuildContext context) {
    if (updatedAt == null) return const DisclaimerBanner();

    final theme = context.appTheme;
    final age = DateTime.now().difference(updatedAt!);
    if (age <= maxAge) {
      final minutes = age.inMinutes;
      final label = context.l10n.freshnessLabel(minutes);

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: theme.backgroundSecondary.withOpacity(0.88),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.good.withOpacity(0.45), width: 0.8),
        ),
        child: Row(
          children: [
            const Icon(Icons.update, size: 18, color: AppColors.good),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 12, color: theme.textSecondary),
              ),
            ),
          ],
        ),
      );
    }

    return const DisclaimerBanner();
  }
}
