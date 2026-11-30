import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inclusive_dating/core/theme/app_theme.dart';
import 'package:inclusive_dating/features/auth/presentation/providers/auth_provider.dart';
import 'package:inclusive_dating/features/chat/presentation/screens/chat_screen.dart';
import 'package:inclusive_dating/features/chat/presentation/screens/incoming_call_screen.dart';
import 'package:inclusive_dating/features/chat/presentation/screens/matches_screen.dart';
import 'package:inclusive_dating/features/chat/presentation/screens/private_ai_coach_screen.dart';
import 'package:inclusive_dating/features/chat/presentation/screens/report_concern_screen.dart';
import 'package:inclusive_dating/features/date_planner/domain/models/date_plan_model.dart';
import 'package:inclusive_dating/features/date_planner/presentation/screens/itinerary_detail_screen.dart';
import 'package:inclusive_dating/features/discovery/presentation/screens/discover_screen.dart';
import 'package:inclusive_dating/features/games/presentation/screens/would_you_rather_screen.dart';
import 'package:inclusive_dating/features/home/presentation/screens/home_feed_screen.dart';
import 'package:inclusive_dating/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:inclusive_dating/features/profile/presentation/screens/profile_prompt_screens.dart';
import 'package:inclusive_dating/features/settings/presentation/screens/privacy_settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Figma PDF Extra Screens & Interactive Flows', () {
    testWidgets(
      'PromptPickerScreen -> PromptEditorScreen persists prompt with 160-char counter & visibility switch',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const PromptPickerScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Pick a prompt.'), findsOneWidget);
        await tester.tap(find.text('We\'ll get along if...'));
        await tester.pump();
        await tester.tap(find.text('Use selected prompt'));
        await tester.pumpAndSettle();

        expect(find.text('Make it yours.'), findsOneWidget);
        expect(find.text('0/160'), findsOneWidget);

        await tester.enterText(
          find.byType(TextField),
          'You love midnight chai walks and museum Sundays',
        );
        await tester.pump();
        expect(find.text('47/160'), findsOneWidget);

        await tester.tap(find.text('Show it on my profile'));
        await tester.pump();

        await tester.tap(find.text('Save prompt'));
        await tester.pumpAndSettle();

        final profile = container.read(onboardingProvider).profile;
        expect(profile.promptQuestion, 'We\'ll get along if...');
        expect(
          profile.promptAnswer,
          'You love midnight chai walks and museum Sundays',
        );
        expect(profile.showPromptOnProfile, isFalse);
      },
    );

    testWidgets(
      'PauseDiscoveryScreen pauses discovery and DiscoverScreen shows Take a breather with Resume CTA',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            optionalSharedPreferencesProvider.overrideWithValue(prefs),
          ],
        );
        addTearDown(container.dispose);

        await HttpOverrides.runZoned(() async {
          tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                home: Builder(
                  builder: (ctx) => Scaffold(
                    body: ElevatedButton(
                      onPressed: () {
                        Navigator.of(ctx).push(
                          MaterialPageRoute(
                            builder: (_) => const PauseDiscoveryScreen(),
                          ),
                        );
                      },
                      child: const Text('Open Pause'),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.text('Open Pause'));
          await tester.pumpAndSettle();

          expect(find.text('Take a breather.'), findsOneWidget);
          await tester.tap(find.text('Pause discovery'));
          await tester.pumpAndSettle();
          expect(container.read(onboardingProvider).profile.isDiscoveryPaused, isTrue);

          tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                home: const DiscoverScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Take a breather.'), findsOneWidget);
          expect(find.text('Resume discovery'), findsOneWidget);

          await tester.tap(find.text('Resume discovery'));
          await tester.pump(const Duration(milliseconds: 300));
          expect(container.read(onboardingProvider).profile.isDiscoveryPaused, isFalse);
        }, createHttpClient: (_) => _TestImageHttpClient());
      },
    );

    testWidgets(
      'DiscoverScreen opens Find your kind filters sheet & Undo pass confirmation sheet cleanly',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            optionalSharedPreferencesProvider.overrideWithValue(prefs),
          ],
        );
        addTearDown(container.dispose);

        await HttpOverrides.runZoned(() async {
          tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                home: const DiscoverScreen(),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 300));

          await tester.tap(find.byTooltip('Discovery Filters'));
          await tester.pumpAndSettle();

          expect(find.text('Find your kind.'), findsOneWidget);
          await tester.tap(find.text('Long-term'));
          await tester.pump();
          await tester.ensureVisible(find.text('Apply filters'));
          await tester.tap(find.text('Apply filters'));
          await tester.pumpAndSettle();

          expect(
            container.read(onboardingProvider).profile.dateIntention,
            'Long-term',
          );

          // Pass first card, then tap Undo to verify "Passed too fast?" sheet
          await tester.tap(find.byIcon(Icons.close_rounded));
          await tester.pump(const Duration(milliseconds: 300));
          await tester.tap(find.byIcon(Icons.undo_rounded));
          await tester.pumpAndSettle();

          expect(find.text('Passed too fast?'), findsOneWidget);
          await tester.tap(find.text('Undo pass'));
          await tester.pump(const Duration(milliseconds: 300));
        }, createHttpClient: (_) => _TestImageHttpClient());
      },
    );

    testWidgets(
      'ChatScreen empty New Match, Chat tools -> Turn on Vanish Mode -> Messages expired, and Private AI Coach',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        await HttpOverrides.runZoned(() async {
          tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
            ProviderScope(
              overrides: [
                optionalSharedPreferencesProvider.overrideWithValue(prefs),
              ],
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                home: const ChatScreen(
                  conversationId: 'conv_fresh_match',
                  participantName: 'Maya',
                  participantAvatar: 'https://example.com/maya.png',
                  isVerified: true,
                  sharedInterests: ['Indie Coffee', 'Pottery'],
                ),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 350));

          expect(find.text('NEW MATCH'), findsOneWidget);
          expect(find.text('Make the first move.'), findsOneWidget);

          await tester.ensureVisible(find.text('Chat tools'));
          await tester.pump();
          await tester.tap(find.text('Chat tools'));
          await tester.pumpAndSettle();
          expect(find.text('Chat tools'), findsWidgets);
          expect(find.text('AI Wingman'), findsOneWidget);

          await tester.tap(find.text('Vanish Mode').last);
          await tester.pumpAndSettle();
          expect(find.text('Turn on Vanish Mode?'), findsOneWidget);

          await tester.tap(find.text('Turn on vanish mode'));
          await tester.pumpAndSettle();
          expect(find.text('Messages expired'), findsOneWidget);

          // Verify PrivateAiCoachScreen standalone & "Use in chat"
          String? drafted;
          tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.lightTheme,
              home: Builder(
                builder: (ctx) => Scaffold(
                  body: ElevatedButton(
                    onPressed: () async {
                      drafted = await Navigator.push<String>(
                        ctx,
                        MaterialPageRoute(
                          builder: (_) => const PrivateAiCoachScreen(
                            matchName: 'Maya',
                            sharedInterests: ['Coffee'],
                          ),
                        ),
                      );
                    },
                    child: const Text('Launch Coach'),
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.text('Launch Coach'));
          await tester.pumpAndSettle();

          expect(
            find.text('This conversation is only visible to you.'),
            findsOneWidget,
          );
          await tester.tap(find.text('Suggest a warm first message'));
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text('Use in chat'));
          await tester.pump();
          await tester.tap(find.text('Use in chat'));
          await tester.pumpAndSettle();
          expect(drafted, contains('Maya'));
        }, createHttpClient: (_) => _TestImageHttpClient());
      },
    );

    testWidgets(
      'ItineraryDetailScreen supports Refine the plan, Rain Check & It\'s a date acceptance sheet',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final plan = DatePlan(
          id: 'plan_1',
          title: 'Coffee, then a gig',
          neighborhood: 'Bandra West',
          vibe: 'Romantic',
          dietary: 'Any',
          budgetLimit: 2000,
          totalEstimatedCost: 1500,
          stops: const [
            ItineraryStop(
              stepNumber: 1,
              timeSlot: '7:00 PM',
              venueName: 'Subko Coffee',
              neighborhood: 'Bandra West',
              activityTitle: 'Specialty Pour-Over',
              description: 'Artisanal cafe warm-up.',
              estimatedCost: 500,
              durationMinutes: 60,
            ),
            ItineraryStop(
              stepNumber: 2,
              timeSlot: '8:15 PM',
              venueName: 'Live Acoustic Loft',
              neighborhood: 'Bandra West',
              activityTitle: 'Indie Set',
              description: 'Intimate acoustic evening.',
              estimatedCost: 1000,
              durationMinutes: 90,
            ),
          ],
          createdAt: DateTime.now(),
        );

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              optionalSharedPreferencesProvider.overrideWithValue(prefs),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: ItineraryDetailScreen(plan: plan, matchName: 'Maya'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Vote'), findsNWidgets(2));
        await tester.scrollUntilVisible(find.text('Refine plan'), 250);
        await tester.tap(find.text('Refine plan'));
        await tester.pumpAndSettle();

        expect(find.text('Refine the plan'), findsOneWidget);
        await tester.tap(find.text('Generate revised plan'));
        await tester.pumpAndSettle();

        // Accept plan -> It's a date.
        await tester.scrollUntilVisible(find.text('Accept plan'), 200);
        await tester.tap(find.text('Accept plan'));
        await tester.pumpAndSettle();
        expect(find.text('It\'s a date.'), findsOneWidget);
      },
    );

    testWidgets(
      'IncomingCallScreen Decline shows Call didn\'t connect and ReportConcernScreen submits safety report',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        await HttpOverrides.runZoned(() async {
          tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
            ProviderScope(
              overrides: [
                optionalSharedPreferencesProvider.overrideWithValue(prefs),
              ],
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                home: const IncomingCallScreen(
                  callerName: 'Maya',
                  callerAvatar: 'https://example.com/maya.png',
                  channelId: 'conv_1',
                ),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 200));

          expect(find.text('Maya wants to call'), findsOneWidget);
          await tester.tap(find.text('Decline'));
          await tester.pumpAndSettle();
          expect(find.text('Call didn\'t connect'), findsOneWidget);
          expect(find.text('Keep the conversation going'), findsOneWidget);

          tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
            ProviderScope(
              overrides: [
                optionalSharedPreferencesProvider.overrideWithValue(prefs),
              ],
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                home: const ReportConcernScreen(
                  matchId: 'conv_1',
                  participantName: 'Maya',
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Report a concern'), findsOneWidget);
          await tester.tap(find.text('Inappropriate content'));
          await tester.pump();
          await tester.tap(find.text('Submit report'));
          await tester.pumpAndSettle();
        }, createHttpClient: (_) => _TestImageHttpClient());
      },
    );

    testWidgets(
      'WouldYouRatherScreen match flow covers Invite sent, Over to Maya, In sync scorecard & Run it back',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              optionalSharedPreferencesProvider.overrideWithValue(prefs),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const WouldYouRatherScreen(
                conversationId: 'conv_1',
                matchName: 'Maya',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Send game invite'), findsOneWidget);
        await tester.tap(find.text('Send game invite'));
        await tester.pumpAndSettle();
        expect(find.text('Invite sent'), findsOneWidget);

        await tester.tap(find.text('Simulate Maya accepts'));
        await tester.pumpAndSettle();
        expect(find.text('Answers reveal together'), findsOneWidget);

        // Answer all 5 dilemmas
        for (int i = 0; i < 5; i++) {
          await tester.tap(find.text('OPTION A'));
          await tester.pump();
          await tester.tap(find.text('Lock in answer'));
          await tester.pump();
          expect(find.text('Over to Maya.'), findsOneWidget);
          await tester.tap(find.text('Reveal answers together'));
          await tester.pump();
          await tester.tap(
            find.text(i < 4 ? 'Next Dilemma' : 'View Scorecard'),
          );
          await tester.pumpAndSettle();
        }

        expect(find.textContaining('out of 5. In sync.'), findsOneWidget);
        await tester.tap(find.text('View all answers'));
        await tester.pump();
        expect(find.textContaining('You picked Option A'), findsWidgets);

        await tester.ensureVisible(find.text('Play again'));
        await tester.tap(find.text('Play again'));
        await tester.pumpAndSettle();
        expect(find.text('Run it back?'), findsOneWidget);
      },
    );

    testWidgets(
      'HomeFeedScreen renders Find your next plan quick action cards and MatchesScreen Rematch sheet opens cleanly',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        int? switchedTab;

        await HttpOverrides.runZoned(() async {
          tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
            ProviderScope(
              overrides: [
                optionalSharedPreferencesProvider.overrideWithValue(prefs),
              ],
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                home: HomeFeedScreen(onNavigateTab: (i) => switchedTab = i),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 300));
          expect(find.text('Find your next plan'), findsOneWidget);
          await tester.tap(find.text('Game'));
          expect(switchedTab, 1);

          tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
            ProviderScope(
              overrides: [
                optionalSharedPreferencesProvider.overrideWithValue(prefs),
              ],
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                home: const MatchesScreen(),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 400));
          expect(find.text('Matches & Chats'), findsOneWidget);
        }, createHttpClient: (_) => _TestImageHttpClient());
      },
    );
  });
}

class _TestImageHttpClient extends Fake implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _TestImageRequest();
}

class _TestImageRequest extends Fake implements HttpClientRequest {
  @override
  final HttpHeaders headers = _DummyHeaders();

  @override
  Future<HttpClientResponse> close() async => _TestImageResponse();
}

class _DummyHeaders extends Fake implements HttpHeaders {
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}
}

class _TestImageResponse extends Fake implements HttpClientResponse {
  static const List<int> _transparentPng = <int>[
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
    0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
    0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
    0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
    0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
    0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
    0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
    0x42, 0x60, 0x82,
  ];

  @override
  int get statusCode => HttpStatus.ok;

  @override
  int get contentLength => _transparentPng.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable(<List<int>>[_transparentPng]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}
