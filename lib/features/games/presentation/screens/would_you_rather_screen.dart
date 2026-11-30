import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inclusive_dating/core/theme/app_colors.dart';
import 'package:inclusive_dating/core/theme/app_typography.dart';
import 'package:inclusive_dating/core/widgets/feature_intro.dart';
import 'package:inclusive_dating/core/widgets/primary_button.dart';
import 'package:inclusive_dating/core/widgets/secondary_button.dart';
import 'package:inclusive_dating/features/chat/presentation/providers/chat_provider.dart';
import '../../domain/models/game_models.dart';

enum _WyrPhase { setup, waitingForMatch, incomingInvite, playing, complete, runItBack }

/// Interactive Game 3: Rapid-Fire Would You Rather
/// Supports Solo & Match-Invite Turn-Based Mode with simultaneous reveal,
/// scorecard breakdown, chat sharing, and rematch flow.
class WouldYouRatherScreen extends ConsumerStatefulWidget {
  final String? conversationId;
  final String? matchName;

  const WouldYouRatherScreen({
    super.key,
    this.conversationId,
    this.matchName,
  });

  @override
  ConsumerState<WouldYouRatherScreen> createState() =>
      _WouldYouRatherScreenState();
}

class _WouldYouRatherScreenState extends ConsumerState<WouldYouRatherScreen> {
  late _WyrPhase _phase;
  late bool _playWithMatch;
  int _currentIndex = 0;
  String? _pendingChoice;
  final Map<int, String> _choices = {}; // 'A' or 'B'
  final Map<int, String> _matchChoices = const {
    0: 'A',
    1: 'A',
    2: 'B',
    3: 'B',
    4: 'A',
  };
  bool _revealed = false;
  bool _lockedOverToMatch = false;
  bool _showAllAnswers = false;

  final List<WouldYouRatherQuestion> _dilemmas = const [
    WouldYouRatherQuestion(
      id: 'wyr_1',
      optionA: 'Cozy rainy day date watching movies indoors',
      optionB: 'Golden hour sunset date on a vibrant rooftop',
      percentA: 58,
      percentB: 42,
      category: 'Date Vibe',
    ),
    WouldYouRatherQuestion(
      id: 'wyr_2',
      optionA: 'Spontaneous midnight drive with our favorite playlist',
      optionB: 'Meticulously planned weekend getaway with brunch spots',
      percentA: 64,
      percentB: 36,
      category: 'Spontaneity',
    ),
    WouldYouRatherQuestion(
      id: 'wyr_3',
      optionA: 'Partner who is an extraordinary home chef',
      optionB: 'Partner who is an extraordinary conversationalist & planner',
      percentA: 47,
      percentB: 53,
      category: 'Partner Traits',
    ),
    WouldYouRatherQuestion(
      id: 'wyr_4',
      optionA: 'Never have specialty coffee again',
      optionB: 'Never have dessert or sweet pastries again',
      percentA: 31,
      percentB: 69,
      category: 'Tough Choices',
    ),
    WouldYouRatherQuestion(
      id: 'wyr_5',
      optionA: 'Browse vintage bookstores & vinyl shops for hours',
      optionB: 'Explore modern art exhibitions & artisan design markets',
      percentA: 52,
      percentB: 48,
      category: 'Weekend Activity',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _playWithMatch = widget.conversationId != null && widget.matchName != null;
    _phase = _playWithMatch ? _WyrPhase.setup : _WyrPhase.playing;
  }

  String get _matchLabel => widget.matchName ?? 'Aarya';
  String get _targetConvId => widget.conversationId ?? 'conv_1';

  WouldYouRatherQuestion get _currentDilemma => _dilemmas[_currentIndex];

  void _choose(String choice) {
    if (_revealed || _lockedOverToMatch) return;
    if (_playWithMatch) {
      setState(() {
        _pendingChoice = choice;
      });
    } else {
      setState(() {
        _choices[_currentIndex] = choice;
        _revealed = true;
      });
    }
  }

  void _lockInAnswer() {
    if (_pendingChoice == null) return;
    setState(() {
      _choices[_currentIndex] = _pendingChoice!;
      _lockedOverToMatch = true;
    });
  }

  void _revealMatchAnswer() {
    setState(() {
      _lockedOverToMatch = false;
      _revealed = true;
    });
  }

  void _next() {
    if (_currentIndex + 1 < _dilemmas.length) {
      setState(() {
        _currentIndex++;
        _pendingChoice = null;
        _revealed = false;
        _lockedOverToMatch = false;
      });
    } else {
      setState(() {
        _phase = _WyrPhase.complete;
      });
    }
  }

  void _resetGame({required bool matchMode}) {
    setState(() {
      _playWithMatch = matchMode;
      _currentIndex = 0;
      _pendingChoice = null;
      _choices.clear();
      _revealed = false;
      _lockedOverToMatch = false;
      _showAllAnswers = false;
      _phase = matchMode ? _WyrPhase.waitingForMatch : _WyrPhase.playing;
    });
  }

  int get _inSyncCount {
    int count = 0;
    for (int i = 0; i < _dilemmas.length; i++) {
      final pick = _choices[i];
      if (pick != null && pick == _matchChoices[i]) {
        count++;
      }
    }
    return count;
  }

  void _shareScorecardToChat() {
    final targetLabel = _matchLabel;
    final syncCount = _inSyncCount;
    ref.read(conversationMessagesProvider(_targetConvId).notifier).sendMessage(
          'We scored $syncCount out of ${_dilemmas.length} in sync on Would You Rather! ✨',
          gameScorecardSnippet: {
            'gameTitle': 'Would You Rather',
            'score': '$syncCount/${_dilemmas.length} In Sync',
            'badge': syncCount >= 3 ? 'In Sync ⚡' : 'Opposite Sparks ✨',
            'highlights':
                'Turn-based dilemma picks compared with $targetLabel.',
          },
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Scorecard shared in chat with $targetLabel!'),
        backgroundColor: AppColors.primary,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.background;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Would You Rather',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
      ),
      body: SafeArea(
        child: switch (_phase) {
          _WyrPhase.setup => _buildSetupView(isDark),
          _WyrPhase.waitingForMatch => _buildWaitingInviteView(isDark),
          _WyrPhase.incomingInvite => _buildIncomingInviteView(isDark),
          _WyrPhase.playing => _buildGameplayView(context, isDark),
          _WyrPhase.complete => _buildCompleteView(isDark),
          _WyrPhase.runItBack => _buildRunItBackView(isDark),
        },
      ),
    );
  }

  Widget _buildSetupView(bool isDark) {
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surface;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;
    final mutedColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondary;

    Widget modeOption({
      required String title,
      required String subtitle,
      required bool selected,
      required VoidCallback onTap,
    }) {
      return Material(
        color: selected
            ? (isDark ? AppColors.encreElevated : AppColors.glacierLight)
            : surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected
                ? (isDark ? AppColors.accent : AppColors.primary)
                : AppColors.adaptiveBorder(isDark),
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(color: mutedColor, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: AppColors.adaptiveAccent(isDark),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FeatureIntro(
            title: 'Would You Rather?',
            description:
                'Choose how to play 5 dilemmas — answers reveal together in match mode.',
            icon: Icons.compare_arrows_rounded,
            accent: AppColors.plannerAccent,
          ),
          const SizedBox(height: 20),
          modeOption(
            title: 'Play with a match ($_matchLabel)',
            subtitle: 'Send an invite and lock answers to reveal together.',
            selected: _playWithMatch,
            onTap: () => setState(() => _playWithMatch = true),
          ),
          const SizedBox(height: 12),
          modeOption(
            title: 'Play solo',
            subtitle: 'Vote right away and see community consensus.',
            selected: !_playWithMatch,
            onTap: () => setState(() => _playWithMatch = false),
          ),
          const Spacer(),
          PrimaryButton(
            label: _playWithMatch ? 'Send game invite' : 'Start solo round',
            icon: _playWithMatch
                ? Icons.send_rounded
                : Icons.play_arrow_rounded,
            onPressed: () {
              setState(() {
                _phase = _playWithMatch
                    ? _WyrPhase.waitingForMatch
                    : _WyrPhase.playing;
              });
            },
          ),
          if (_playWithMatch) ...[
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: () =>
                    setState(() => _phase = _WyrPhase.incomingInvite),
                child: Text(
                  'Preview $_matchLabel\'s game invite',
                  style: TextStyle(color: mutedColor, fontSize: 12.5),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWaitingInviteView(bool isDark) {
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;
    final mutedColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.gameAccent.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.mark_chat_unread_outlined,
              color: AppColors.primary,
              size: 34,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Invite sent',
            style: AppTypography.headlineLarge.copyWith(color: textColor),
          ),
          const SizedBox(height: 8),
          Text(
            'Waiting for $_matchLabel to join Would You Rather.',
            textAlign: TextAlign.center,
            style: TextStyle(color: mutedColor, fontSize: 14),
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            label: 'Simulate $_matchLabel accepts',
            icon: Icons.play_arrow_rounded,
            onPressed: () => setState(() => _phase = _WyrPhase.playing),
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            label: 'Open chat',
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => setState(() => _phase = _WyrPhase.setup),
            child: const Text('Cancel invite'),
          ),
        ],
      ),
    );
  }

  Widget _buildIncomingInviteView(bool isDark) {
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;
    final mutedColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.matchAccent.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.sports_esports_rounded,
              color: AppColors.primary,
              size: 34,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '$_matchLabel\'s game invite',
            style: AppTypography.headlineLarge.copyWith(color: textColor),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            '$_matchLabel challenged you to 5 rapid-fire Would You Rather dilemmas.',
            textAlign: TextAlign.center,
            style: TextStyle(color: mutedColor, fontSize: 14),
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            label: 'Accept invite',
            icon: Icons.check_rounded,
            onPressed: () => setState(() => _phase = _WyrPhase.playing),
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            label: 'Decline',
            onPressed: () => setState(() => _phase = _WyrPhase.setup),
          ),
        ],
      ),
    );
  }

  Widget _buildGameplayView(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    final d = _currentDilemma;
    final userChoice = _playWithMatch ? (_choices[_currentIndex] ?? _pendingChoice) : _choices[_currentIndex];
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;
    final mutedColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondary;

    if (_lockedOverToMatch) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_clock_rounded,
                color: AppColors.gameAccent, size: 54),
            const SizedBox(height: 16),
            Text(
              'Over to $_matchLabel.',
              style: AppTypography.headlineLarge.copyWith(color: textColor),
            ),
            const SizedBox(height: 8),
            Text(
              'Your pick is locked! Once $_matchLabel finishes Question ${_currentIndex + 1}, answers reveal together.',
              textAlign: TextAlign.center,
              style: TextStyle(color: mutedColor, fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Reveal answers together',
              icon: Icons.visibility_rounded,
              onPressed: _revealMatchAnswer,
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _playWithMatch
                      ? 'WOULD YOU RATHER? • ${_currentIndex + 1}/${_dilemmas.length}'
                      : 'DILEMMA ${_currentIndex + 1} OF ${_dilemmas.length}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: isDark
                        ? AppColors.textTertiaryDark
                        : AppColors.textTertiary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceDark
                      : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _playWithMatch ? 'Answers reveal together' : d.category,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.glanceableCyanDeep,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (_currentIndex + 1) / _dilemmas.length,
              minHeight: 6,
              backgroundColor: isDark ? AppColors.surfaceDark : AppColors.border,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.glanceableCyan,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Would You Rather...',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: _buildChoiceCard(
                    context,
                    choiceKey: 'A',
                    text: d.optionA,
                    percentage: d.percentA,
                    isSelected: userChoice == 'A',
                    isRevealed: _revealed,
                    isDark: isDark,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color:
                              isDark ? AppColors.borderDark : AppColors.border,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.surfaceVariantDark
                              : AppColors.surfaceVariant,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          'OR',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: mutedColor,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color:
                              isDark ? AppColors.borderDark : AppColors.border,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _buildChoiceCard(
                    context,
                    choiceKey: 'B',
                    text: d.optionB,
                    percentage: d.percentB,
                    isSelected: userChoice == 'B',
                    isRevealed: _revealed,
                    isDark: isDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_revealed) ...[
            if (_playWithMatch)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  _choices[_currentIndex] == _matchChoices[_currentIndex]
                      ? 'You and $_matchLabel picked the same Option ${_matchChoices[_currentIndex]}!'
                      : 'You picked ${_choices[_currentIndex]}, $_matchLabel picked ${_matchChoices[_currentIndex]}.',
                  style: TextStyle(
                    color: AppColors.adaptiveAccent(isDark),
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.glanceableCyan,
                  foregroundColor: AppColors.encreDeep,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _next,
                child: Text(
                  _currentIndex + 1 < _dilemmas.length
                      ? 'Next Dilemma'
                      : 'View Scorecard',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 16),
                ),
              ),
            ),
          ] else if (_playWithMatch && _pendingChoice != null) ...[
            PrimaryButton(
              label: 'Lock in answer',
              icon: Icons.lock_outline_rounded,
              onPressed: _lockInAnswer,
            ),
          ] else ...[
            Center(
              child: Text(
                _playWithMatch
                    ? 'Select Option A or B, then lock in your answer'
                    : 'Tap Option A or B to vote & reveal community percentages',
                style: theme.textTheme.bodySmall?.copyWith(color: mutedColor),
                textAlign: TextAlign.center,
              ),
            ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildCompleteView(bool isDark) {
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;
    final mutedColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondary;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surface;
    final syncCount = _inSyncCount;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FeatureIntro(
            title: '$syncCount out of ${_dilemmas.length}. In sync.',
            description: _playWithMatch
                ? 'You and $_matchLabel matched on $syncCount dilemmas — ready to talk about the rest?'
                : 'Your 5 dilemma picks are ready to share with a match!',
            icon: Icons.compare_arrows_rounded,
            accent: AppColors.gameAccent,
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: Icon(_showAllAnswers
                ? Icons.expand_less_rounded
                : Icons.expand_more_rounded),
            label: Text(_showAllAnswers ? 'Hide all answers' : 'View all answers'),
            onPressed: () =>
                setState(() => _showAllAnswers = !_showAllAnswers),
          ),
          if (_showAllAnswers) ...[
            const SizedBox(height: 12),
            for (int i = 0; i < _dilemmas.length; i++) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.adaptiveBorder(isDark)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Q${i + 1}: ${_dilemmas[i].category}',
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'You picked Option ${_choices[i] ?? '-'}'
                      '${_playWithMatch ? ' • $_matchLabel picked Option ${_matchChoices[i]}' : ''}',
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Open scorecard in chat',
            icon: Icons.send_rounded,
            onPressed: _shareScorecardToChat,
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'Play again',
            onPressed: () => setState(() => _phase = _WyrPhase.runItBack),
          ),
        ],
      ),
    );
  }

  Widget _buildRunItBackView(bool isDark) {
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;
    final mutedColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.replay_circle_filled_rounded,
              color: AppColors.gameAccent, size: 64),
          const SizedBox(height: 16),
          Text(
            'Run it back?',
            style: AppTypography.headlineLarge.copyWith(color: textColor),
          ),
          const SizedBox(height: 6),
          Text(
            'New questions. Keep the banter going with $_matchLabel or try another icebreaker.',
            textAlign: TextAlign.center,
            style: TextStyle(color: mutedColor, fontSize: 14),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Invite $_matchLabel again',
            icon: Icons.send_rounded,
            onPressed: () => _resetGame(matchMode: true),
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'Choose another game',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildChoiceCard(
    BuildContext context, {
    required String choiceKey,
    required String text,
    required int percentage,
    required bool isSelected,
    required bool isRevealed,
    required bool isDark,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: isSelected
            ? (isDark
                ? AppColors.glanceableCyan.withValues(alpha: 0.16)
                : AppColors.glacierLight)
            : (isDark ? AppColors.surfaceDark : AppColors.surface),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected
              ? AppColors.glanceableCyan
              : (isDark ? AppColors.borderDark : AppColors.border),
          width: isSelected ? 2.0 : 1.0,
        ),
        boxShadow: [
          if (isSelected)
            BoxShadow(
              color: AppColors.glanceableCyan.withValues(alpha: 0.25),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _choose(choiceKey),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.glanceableCyan
                            : (isDark
                                ? AppColors.surfaceVariantDark
                                : AppColors.surfaceVariant),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'OPTION $choiceKey',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: isSelected
                              ? AppColors.encreDeep
                              : (isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondary),
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (isRevealed)
                      Text(
                        '$percentage%',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: isSelected
                              ? AppColors.glanceableCyanDeep
                              : (isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondary),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimary,
                    height: 1.35,
                  ),
                ),
                if (isRevealed) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: percentage / 100,
                      minHeight: 8,
                      backgroundColor: isDark
                          ? AppColors.surfaceVariantDark
                          : AppColors.border,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isSelected
                            ? AppColors.glanceableCyan
                            : (isDark
                                ? AppColors.textTertiaryDark
                                : Colors.grey[400]!),
                      ),
                    ),
                  ),
                ],
              ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
