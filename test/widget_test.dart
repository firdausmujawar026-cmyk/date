import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inclusive_dating/core/constants/app_constants.dart';
import 'package:inclusive_dating/core/theme/app_theme.dart';
import 'package:inclusive_dating/core/theme/app_typography.dart';
import 'package:inclusive_dating/core/widgets/main_navigation_screen.dart';
import 'package:inclusive_dating/features/auth/presentation/providers/auth_provider.dart';
import 'package:inclusive_dating/features/settings/presentation/screens/help_support_screen.dart';
import 'package:inclusive_dating/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:inclusive_dating/features/onboarding/presentation/screens/basic_profile_screen.dart';
import 'package:inclusive_dating/features/onboarding/presentation/screens/connection_preferences_screen.dart';
import 'package:inclusive_dating/features/onboarding/presentation/screens/gender_identity_screen.dart';
import 'package:inclusive_dating/features/onboarding/presentation/screens/interests_selection_screen.dart';
import 'package:inclusive_dating/features/onboarding/presentation/screens/matching_preferences_screen.dart';
import 'package:inclusive_dating/features/onboarding/presentation/screens/onboarding_flow_screen.dart';
import 'package:inclusive_dating/features/onboarding/presentation/screens/pronouns_screen.dart';
import 'package:inclusive_dating/features/onboarding/presentation/screens/review_profile_screen.dart';
import 'package:inclusive_dating/features/onboarding/presentation/screens/sexual_orientation_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Renders Welcome Screen and navigates to Basic Profile',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const MaterialApp(
          home: OnboardingFlowScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify Welcome Screen Branding & Tagline
    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text(AppConstants.appTagline), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    // Tap Get Started button
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    // Verify Screen 2 (Basic Profile) is displayed
    expect(find.text('The Essentials'), findsOneWidget);
    expect(find.text('First Name'), findsOneWidget);
    expect(find.text('Date of Birth'), findsOneWidget);
    expect(find.text('About You (Short Bio)'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    // Tapping Continue without filling required fields shows validation
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your first name'), findsOneWidget);
    expect(find.text('Please select your date of birth'), findsOneWidget);
    expect(
      find.text('Please upload a photo or choose an avatar to continue'),
      findsOneWidget,
    );
  });

  testWidgets('Step back navigation returns to previous screen',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const MaterialApp(
          home: OnboardingFlowScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Tap Get Started to go to Step 1
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('The Essentials'), findsOneWidget);

    // On Step 1, tap the back button in AppBar
    final backButton = find.byIcon(Icons.arrow_back_ios_new_rounded);
    expect(backButton, findsOneWidget);

    await tester.tap(backButton);
    await tester.pumpAndSettle();

    // Verifies returned to Welcome Screen (Step 0)
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text(AppConstants.appName), findsOneWidget);
  });

  testWidgets('All 6 onboarding steps (including The Essentials) do not expose any Skip bypass',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final screens = <Widget>[
      const BasicProfileScreen(), // Step 1: The Essentials
      const GenderIdentityScreen(), // Step 2
      const PronounsScreen(), // Step 3
      const SexualOrientationScreen(), // Step 4
      const ConnectionPreferencesScreen(), // Step 5
      const ReviewProfileScreen(), // Step 6
      const InterestsSelectionScreen(),
      const MatchingPreferencesScreen(),
    ];

    for (final screen in screens) {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp(home: screen),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Skip'), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'Selecting 3 interests from Review Profile Continue pops back to Review Profile',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const MaterialApp(
          home: ReviewProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ReviewProfileScreen)),
    );
    container.read(onboardingProvider.notifier).goToStep(6);
    await tester.pumpAndSettle();

    // Open InterestsSelectionScreen via "Add your interests (Min 3)"
    final addInterestsBtn = find.text('Add your interests (Min 3)');
    await tester.ensureVisible(addInterestsBtn);
    await tester.tap(addInterestsBtn);
    await tester.pumpAndSettle();

    expect(find.text('What do you like?'), findsOneWidget);

    // Tapping Continue before selecting 3 interests keeps user here and warns
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(
      find.text('Please select at least 3 interests to continue.'),
      findsOneWidget,
    );
    expect(find.text('What do you like?'), findsOneWidget);

    // Select 3 interests
    for (final interest in ['Coffee Roasts', 'Street Food', 'Baking']) {
      final chip = find.text(interest);
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pump();
    }
    expect(find.text('3 interests selected'), findsOneWidget);

    // Tap Continue -> should pop cleanly back to Final Review
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('What do you like?'), findsNothing);
    expect(find.text('Final Review'), findsOneWidget);
    expect(find.text('Coffee Roasts'), findsOneWidget);
    expect(find.text('Street Food'), findsOneWidget);
    expect(find.text('Baking'), findsOneWidget);
    expect(container.read(onboardingProvider).currentStep, 6);
  });

  testWidgets(
      'Back and Continue on pushed MatchingPreferencesScreen pop cleanly to Review Profile',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const MaterialApp(
          home: ReviewProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ReviewProfileScreen)),
    );
    final notifier = container.read(onboardingProvider.notifier);
    notifier.goToStep(6);
    await tester.pumpAndSettle();

    // Open InterestsSelectionScreen and test Back button pops cleanly
    await tester.ensureVisible(find.text('Add your interests (Min 3)'));
    await tester.tap(find.text('Add your interests (Min 3)'));
    await tester.pumpAndSettle();
    expect(find.text('What do you like?'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(find.text('What do you like?'), findsNothing);
    expect(find.text('Final Review'), findsOneWidget);
    expect(container.read(onboardingProvider).currentStep, 6);

    // Push MatchingPreferencesScreen via Navigator (same as Review/Discover)
    Navigator.of(tester.element(find.byType(ReviewProfileScreen))).push(
      MaterialPageRoute(builder: (_) => const MatchingPreferencesScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Matching preferences'), findsOneWidget);

    await tester.tap(find.text('Female'));
    await tester.pump();
    await tester.ensureVisible(find.text('Dating'));
    await tester.tap(find.text('Dating'));
    await tester.pump();

    await tester.tap(find.text('Update Preferences'));
    await tester.pumpAndSettle();

    expect(find.text('Matching preferences'), findsNothing);
    expect(find.text('Final Review'), findsOneWidget);
    expect(find.text('Interested in: Female'), findsOneWidget);
    expect(container.read(onboardingProvider).currentStep, 6);
  });

  testWidgets(
      'Quick Actions sheet renders ListTiles inside Material without framework assertions',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final nonNetworkErrors = <FlutterErrorDetails>[];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exception is NetworkImageLoadException) {
        return;
      }
      nonNetworkErrors.add(details);
    };

    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authGuardEnforcedProvider.overrideWithValue(false),
          ],
          child: const MaterialApp(
            home: MainNavigationScreen(initialIndex: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Chats'));
      await tester.pumpAndSettle();
      expect(find.text('Matches & Chats'), findsOneWidget);

      // Quick Actions stays available when the Chats tab is selected.
      await tester.tap(find.byIcon(Icons.view_in_ar_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Quick Actions'), findsOneWidget);
      expect(find.text('Break the Ice ("This or That")'), findsOneWidget);
      expect(find.text('AI Budget Date Planner'), findsOneWidget);
      expect(nonNetworkErrors, isEmpty);

      // Tapping the first ListTile opens ThisOrThatGameScreen cleanly
      await tester.tap(find.text('Break the Ice ("This or That")'));
      await tester.pumpAndSettle();

      expect(find.text('Quick Actions'), findsNothing);
      expect(find.text('This or That'), findsWidgets);
      expect(nonNetworkErrors, isEmpty);
    } finally {
      FlutterError.onError = previousOnError;
    }
  });

  testWidgets(
      'HelpSupportScreen FAQ ExpansionTile renders inside Material without assertion and expands on tap',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const HelpSupportScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Is my facial biometric data saved permanently?'),
        findsOneWidget);
    await tester.tap(find.text('Is my facial biometric data saved permanently?'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('strict zero-persistence privacy'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'AppTypography preserves Helvetica primary font and Noto fallback fonts for special glyphs',
      (WidgetTester tester) async {
    expect(AppTypography.primaryFontFamily, 'Helvetica');
    expect(
      AppTypography.sansFallbacks,
      containsAll(['NotoSansFallback', 'NotoSansSymbols', 'NotoSansSymbols2']),
    );
    expect(AppTheme.lightTheme.textTheme.bodyMedium?.fontFamily, 'Helvetica');
    expect(AppTheme.darkTheme.textTheme.bodyMedium?.fontFamily, 'Helvetica');

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: Text(
            'Date² • ₹500–₹5,000 ✓ ✗ ✕ ➔ ★ 🛡 🕵 🏔',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
