import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// An ink panel with a feature-specific accent from the Date2 palette.
class FeatureIntro extends StatelessWidget {
  const FeatureIntro({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primary,
        border: Border.all(color: AppColors.encreBorderDark),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(9),
                child: Icon(icon, color: AppColors.primary, size: 20),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: text.displaySmall?.copyWith(color: AppColors.textInverse),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: text.bodyMedium?.copyWith(color: AppColors.border),
            ),
          ],
        ),
      ),
    );
  }
}
