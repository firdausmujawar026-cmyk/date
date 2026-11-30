import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inclusive_dating/core/routing/app_router.dart';
import 'package:inclusive_dating/core/theme/app_colors.dart';
import 'package:inclusive_dating/core/theme/app_typography.dart';
import 'package:inclusive_dating/core/widgets/feature_intro.dart';
import 'package:inclusive_dating/core/widgets/primary_button.dart';
import 'package:inclusive_dating/core/widgets/secondary_button.dart';
import 'package:inclusive_dating/features/onboarding/presentation/providers/onboarding_provider.dart';
import '../../domain/models/discovery_profile.dart';
import '../providers/discovery_provider.dart';

/// Figma PDF: "Find your kind." — Discovery Filters modal sheet.
class DiscoveryFiltersSheet extends ConsumerStatefulWidget {
  const DiscoveryFiltersSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const DiscoveryFiltersSheet(),
    );
  }

  @override
  ConsumerState<DiscoveryFiltersSheet> createState() =>
      _DiscoveryFiltersSheetState();
}

class _DiscoveryFiltersSheetState extends ConsumerState<DiscoveryFiltersSheet> {
  static const List<String> _intentions = [
    'Long-term',
    'Short-term',
    'Open to both',
  ];

  static const List<String> _quickInterests = [
    'Ceramics',
    'Coffee Roasts',
    'Indie Rock',
    'Architecture',
    'Hiking',
    'Film Photography',
    'Museums & Galleries',
    'Poetry',
  ];

  late double _maxDistanceKm;
  late RangeValues _ageRange;
  late String _selectedIntention;
  late Set<String> _selectedInterestFilters;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(onboardingProvider).profile;
    final discoveryState = ref.read(discoveryProvider);
    _maxDistanceKm = profile.maxDistanceKm.clamp(5, 100).toDouble();
    final minAge = profile.minAgePreference.clamp(18, 50).toDouble();
    final maxAge = profile.maxAgePreference.clamp(18, 50).toDouble();
    _ageRange = RangeValues(minAge, maxAge < minAge ? minAge : maxAge);
    _selectedIntention = _intentions.contains(profile.dateIntention)
        ? profile.dateIntention
        : 'Open to both';
    _selectedInterestFilters =
        Set<String>.from(discoveryState.interestFilters);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? AppColors.surfaceDark : AppColors.background;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;
    final mutedColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondary;
    final accent = AppColors.adaptiveAccent(isDark);

    return Container(
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        14,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.adaptiveBorder(isDark),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const FeatureIntro(
              title: 'Find your kind.',
              description:
                  'Adjust distance, age range, dating intention, and shared interests.',
              icon: Icons.tune_rounded,
              accent: AppColors.matchAccent,
            ),
            const SizedBox(height: 20),

            // Distance slider
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Maximum distance',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(color: textColor, fontWeight: FontWeight.w700),
                ),
                Text(
                  '${_maxDistanceKm.round()} km',
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            Slider(
              value: _maxDistanceKm,
              min: 5,
              max: 100,
              divisions: 19,
              activeColor: AppColors.primary,
              onChanged: (v) => setState(() => _maxDistanceKm = v),
            ),

            const SizedBox(height: 8),

            // Age range
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Age range',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(color: textColor, fontWeight: FontWeight.w700),
                ),
                Text(
                  '${_ageRange.start.round()} – ${_ageRange.end.round()}',
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            RangeSlider(
              values: _ageRange,
              min: 18,
              max: 50,
              divisions: 32,
              activeColor: AppColors.primary,
              onChanged: (v) => setState(() => _ageRange = v),
            ),

            const SizedBox(height: 12),

            // Date intention
            Text(
              'Date intention',
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(color: textColor, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _intentions.map((intention) {
                final selected = _selectedIntention == intention;
                return ChoiceChip(
                  label: Text(intention),
                  selected: selected,
                  selectedColor:
                      isDark ? AppColors.encreElevated : AppColors.secondary,
                  onSelected: (_) =>
                      setState(() => _selectedIntention = intention),
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // Shared interests
            Text(
              'Shared interests',
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(color: textColor, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Optional: prioritize people who share these tags.',
              style: TextStyle(color: mutedColor, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _quickInterests.map((tag) {
                final selected = _selectedInterestFilters.contains(tag);
                return FilterChip(
                  label: Text(tag),
                  selected: selected,
                  selectedColor:
                      isDark ? AppColors.encreElevated : AppColors.glacierLight,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedInterestFilters.add(tag);
                      } else {
                        _selectedInterestFilters.remove(tag);
                      }
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Apply filters',
              icon: Icons.check_rounded,
              onPressed: () {
                ref.read(onboardingProvider.notifier).updateDiscoveryPreferences(
                      minAge: _ageRange.start.round(),
                      maxAge: _ageRange.end.round(),
                      maxDistanceKm: _maxDistanceKm.round(),
                      dateIntention: _selectedIntention,
                    );
                ref.read(discoveryProvider.notifier).applyFilters(
                      interestFilters: _selectedInterestFilters.toList(),
                    );
                Navigator.of(context).pop();
              },
            ),
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context)
                      .pushNamed(AppRoutes.matchingPreferences);
                },
                child: Text(
                  'Open full matching preferences',
                  style: TextStyle(
                    color: isDark ? AppColors.accent : AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Figma PDF: "Passed too fast?" / "Undo pass" confirmation sheet.
class UndoPassSheet extends StatelessWidget {
  final DiscoveryProfile lastProfile;

  const UndoPassSheet({super.key, required this.lastProfile});

  static Future<bool> show(
    BuildContext context, {
    required DiscoveryProfile profile,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => UndoPassSheet(lastProfile: profile),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? AppColors.surfaceDark : AppColors.surface;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;
    final mutedColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondary;

    return Container(
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.adaptiveBorder(isDark),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 18),
          CircleAvatar(
            radius: 34,
            backgroundImage: lastProfile.photoUrls.isNotEmpty
                ? NetworkImage(lastProfile.photoUrls.first)
                : null,
            child: lastProfile.photoUrls.isEmpty
                ? const Icon(Icons.person_outline_rounded, size: 32)
                : null,
          ),
          const SizedBox(height: 14),
          Text(
            'Passed too fast?',
            style: AppTypography.headlineLarge.copyWith(color: textColor),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Back to ${lastProfile.name}? Bring ${lastProfile.name} (${lastProfile.age}) back to the top of your deck.',
            style: TextStyle(color: mutedColor, fontSize: 14, height: 1.4),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Undo pass',
            icon: Icons.undo_rounded,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'Keep exploring',
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    ),
    );
  }
}
