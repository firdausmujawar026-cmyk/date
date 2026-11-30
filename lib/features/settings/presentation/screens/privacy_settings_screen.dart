import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inclusive_dating/core/theme/app_colors.dart';
import 'package:inclusive_dating/core/theme/app_typography.dart';
import 'package:inclusive_dating/core/widgets/feature_intro.dart';
import 'package:inclusive_dating/core/widgets/primary_button.dart';
import 'package:inclusive_dating/core/widgets/secondary_button.dart';
import 'package:inclusive_dating/features/discovery/presentation/providers/discovery_provider.dart';
import 'package:inclusive_dating/features/onboarding/presentation/providers/onboarding_provider.dart';

class PrivacySettingsScreen extends ConsumerWidget {
  const PrivacySettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final incognitoOn = ref.watch(incognitoShieldProvider);
    final isDiscoveryPaused =
        ref.watch(onboardingProvider).profile.isDiscoveryPaused;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark ? AppColors.backgroundDark : AppColors.background;
    final cardBg = isDark ? AppColors.surfaceDark : AppColors.surface;
    final textPrimary = isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondary;
    final border = isDark ? AppColors.borderDark : AppColors.border;
    final accent = AppColors.adaptiveAccent(isDark);

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: scaffoldBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Privacy & Shields',
          style: AppTypography.headlineMedium.copyWith(
            color: textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        children: [
          // Incognito Shield Toggle Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: incognitoOn
                  ? (isDark ? AppColors.surfaceElevatedDark : AppColors.glacierLight)
                  : cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: incognitoOn
                    ? (isDark ? AppColors.accent : AppColors.glacierBorder)
                    : border,
                width: incognitoOn ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      incognitoOn ? Icons.shield_moon : Icons.shield_outlined,
                      color: incognitoOn ? accent : textSecondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Incognito Privacy Shield',
                        style: TextStyle(
                          color: textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    Switch(
                      value: incognitoOn,
                      activeColor: isDark ? AppColors.accent : AppColors.primary,
                      onChanged: (val) {
                        ref.read(incognitoShieldProvider.notifier).set(val);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'When Incognito Shield is active, your profile is hidden from the public discovery pool and only visible to accounts that you explicitly like. Backend discovery isolation is active.',
                  style: TextStyle(color: textSecondary, fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Pause Discovery Card -> Opens "Take a breather." screen
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDiscoveryPaused
                  ? (isDark
                      ? AppColors.surfaceElevatedDark
                      : AppColors.glacierLight)
                  : cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDiscoveryPaused
                    ? (isDark ? AppColors.accent : AppColors.glacierBorder)
                    : border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isDiscoveryPaused
                          ? Icons.pause_circle_filled_rounded
                          : Icons.pause_circle_outline_rounded,
                      color: isDiscoveryPaused ? accent : textSecondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Pause Discovery',
                        style: TextStyle(
                          color: textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const PauseDiscoveryScreen(),
                          ),
                        );
                      },
                      child: Text(
                        isDiscoveryPaused ? 'Paused' : 'Manage',
                        style: TextStyle(
                          color: isDark ? AppColors.accent : AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  isDiscoveryPaused
                      ? 'Your card is currently paused from public discovery while existing chats stay active.'
                      : 'Take a breather from swiping anytime without losing existing matches or chats.',
                  style: TextStyle(color: textSecondary, fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Volatile Biometric Guarantee Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppColors.borderDark : AppColors.glacierBorder,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.memory,
                      color: isDark ? AppColors.accent : AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Volatile Biometric Memory Guarantee',
                        style: TextStyle(color: textPrimary, fontWeight: FontWeight.w700, fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '• Biometric camera frames are processed strictly in volatile RAM.\n• Never permanently stored on disk or uploaded to persistent cloud object storage.\n• Image EXIF and device metadata are stripped before any transmission.\n• Image buffers are immediately wiped and zeroed out upon verification response.',
                  style: TextStyle(color: textSecondary, fontSize: 12, height: 1.5),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Video Stream Moderation Settings
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'REAL-TIME VIDEO STREAM SAFETY',
                  style: TextStyle(
                    color: isDark ? AppColors.accent : AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Date² runs on-device TensorFlow Lite NSFW classification every 2 seconds during active video calls. Connections with detected violations are terminated instantly to safeguard all members.',
                  style: TextStyle(color: textSecondary, fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

/// Figma PDF: "Take a breather." — Pause Discovery confirmation & resume screen.
class PauseDiscoveryScreen extends ConsumerWidget {
  const PauseDiscoveryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPaused = ref.watch(onboardingProvider).profile.isDiscoveryPaused;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.background;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surface;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;
    final mutedColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Discovery Visibility',
          style: AppTypography.headlineMedium.copyWith(color: textColor),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FeatureIntro(
                title: 'Take a breather.',
                description:
                    'Pausing hides your profile from new people nearby. Existing matches and chats remain untouched.',
                icon: Icons.self_improvement_rounded,
                accent: AppColors.accentTeal,
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.adaptiveBorder(isDark)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isPaused
                          ? 'Your discovery status: Paused'
                          : 'Your discovery status: Active',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: textColor,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '• New people will not see your profile in Explore.\n'
                      '• Active conversations, icebreakers, and scheduled date plans continue normally.\n'
                      '• Resume discovery in one tap whenever you are ready.',
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: isPaused ? 'Resume discovery' : 'Pause discovery',
                icon: isPaused
                    ? Icons.play_arrow_rounded
                    : Icons.pause_rounded,
                onPressed: () {
                  final nextPaused = !isPaused;
                  ref
                      .read(onboardingProvider.notifier)
                      .setDiscoveryPaused(nextPaused);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        nextPaused
                            ? 'Discovery paused. Existing chats remain active.'
                            : 'Discovery resumed!',
                      ),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                  Navigator.of(context).maybePop();
                },
              ),
              const SizedBox(height: 12),
              SecondaryButton(
                label: isPaused ? 'Keep paused' : 'Keep discovery on',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
