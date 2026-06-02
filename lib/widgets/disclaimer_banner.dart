import 'package:flutter/material.dart';
import 'package:bishkek_air/l10n/app_localizations.dart';
import 'package:bishkek_air/theme/app_theme.dart';
import 'package:bishkek_air/theme/app_theme_extension.dart';

class DisclaimerBanner extends StatelessWidget {
  const DisclaimerBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.backgroundSecondary.withOpacity(0.88),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.moderate.withOpacity(0.35), width: 0.8),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 18, color: Color(0xFFFFD54F)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.l10n.disclaimerText,
              style: TextStyle(fontSize: 11, color: theme.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
