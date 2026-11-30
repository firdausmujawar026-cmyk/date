import 'package:flutter/material.dart';
import 'package:inclusive_dating/features/auth/domain/models/auth_state.dart';
import 'package:inclusive_dating/features/chat/presentation/screens/matches_screen.dart';
import 'package:inclusive_dating/features/companions/presentation/widgets/safety_hud_widget.dart';
import 'package:inclusive_dating/features/date_planner/presentation/screens/date_planner_screen.dart';
import 'package:inclusive_dating/features/discovery/presentation/screens/discover_screen.dart';
import 'package:inclusive_dating/features/games/presentation/screens/games_lobby_screen.dart';
import 'package:inclusive_dating/features/games/presentation/screens/this_or_that_game_screen.dart';
import 'package:inclusive_dating/features/home/presentation/screens/home_feed_screen.dart';
import 'package:inclusive_dating/features/profile/presentation/screens/profile_screen.dart';

import '../routing/app_router.dart';
import '../theme/app_colors.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex = widget.initialIndex;

  void _onTabSelected(int index) {
    setState(() => _currentIndex = index);
  }

  Future<void> _showCenterActionMenu() async {
    final action = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);

        Widget actionTile({
          required int value,
          required IconData icon,
          required Color color,
          required String title,
          required String subtitle,
        }) {
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: color,
              foregroundColor: AppColors.primary,
              child: Icon(icon),
            ),
            title: Text(title),
            subtitle: Text(subtitle),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.pop(sheetContext, value),
          );
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Quick Actions', style: theme.textTheme.headlineLarge),
                const SizedBox(height: 12),
                actionTile(
                  value: 0,
                  icon: Icons.flare_rounded,
                  color: AppColors.gameAccent,
                  title: 'Break the Ice ("This or That")',
                  subtitle: 'Play a quick round together',
                ),
                const Divider(height: 16),
                actionTile(
                  value: 1,
                  icon: Icons.calendar_month_rounded,
                  color: AppColors.plannerAccent,
                  title: 'AI Budget Date Planner',
                  subtitle: 'Build an itinerary within your budget',
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => action == 0
            ? const ThisOrThatGameScreen()
            : const DatePlannerScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final screens = [
      HomeFeedScreen(onNavigateTab: _onTabSelected),
      const GamesLobbyScreen(),
      const DiscoverScreen(),
      MatchesScreen(onExploreProfiles: () => _onTabSelected(2)),
      const ProfileScreen(),
    ];
    final index = _currentIndex.clamp(0, screens.length - 1);

    return VerificationRouteGuard(
      requiredStep: AuthFlowStep.completed,
      child: Scaffold(
        body: Column(
          children: [
            const SafeArea(bottom: false, child: SafetyHudWidget()),
            Expanded(
              child: IndexedStack(index: index, children: screens),
            ),
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.surface,
            border: Border(
              top: BorderSide(color: AppColors.adaptiveBorder(isDark)),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: NavigationBar(
                    height: 64,
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    indicatorColor: isDark
                        ? AppColors.encreElevated
                        : AppColors.secondary,
                    selectedIndex: index,
                    onDestinationSelected: _onTabSelected,
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home_rounded),
                        label: 'Home',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.sports_esports_outlined),
                        selectedIcon: Icon(Icons.sports_esports_rounded),
                        label: 'Games',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.explore_outlined),
                        selectedIcon: Icon(Icons.explore_rounded),
                        label: 'Explore',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.chat_bubble_outline_rounded),
                        selectedIcon: Icon(Icons.chat_bubble_rounded),
                        label: 'Chats',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.person_outline_rounded),
                        selectedIcon: Icon(Icons.person_rounded),
                        label: 'Profile',
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: IconButton(
                    tooltip: 'Quick Actions',
                    onPressed: _showCenterActionMenu,
                    icon: const Icon(Icons.view_in_ar_rounded),
                    color: AppColors.adaptiveOnAccent(isDark),
                    style: IconButton.styleFrom(
                      minimumSize: const Size.square(48),
                      backgroundColor: AppColors.adaptiveAccent(isDark),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
