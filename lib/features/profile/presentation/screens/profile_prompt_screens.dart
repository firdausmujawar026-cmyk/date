import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inclusive_dating/core/theme/app_colors.dart';
import 'package:inclusive_dating/core/theme/app_typography.dart';
import 'package:inclusive_dating/core/widgets/feature_intro.dart';
import 'package:inclusive_dating/core/widgets/primary_button.dart';
import 'package:inclusive_dating/features/onboarding/presentation/providers/onboarding_provider.dart';

/// Curated profile prompt options matching Date² Figma Profile Prompt flows.
const List<String> kProfilePromptOptions = [
  'My perfect free Sunday',
  'A topic I won\'t shut up about',
  'We\'ll get along if...',
  'Two truths and a green flag',
  'Best coffee or chai spot I know',
];

/// Screen 1: "Pick a prompt." — select a conversation-starting prompt question.
class PromptPickerScreen extends ConsumerStatefulWidget {
  const PromptPickerScreen({super.key});

  @override
  ConsumerState<PromptPickerScreen> createState() => _PromptPickerScreenState();
}

class _PromptPickerScreenState extends ConsumerState<PromptPickerScreen> {
  late String _selectedPrompt;

  @override
  void initState() {
    super.initState();
    final saved = ref.read(onboardingProvider).profile.promptQuestion;
    _selectedPrompt = (saved != null && kProfilePromptOptions.contains(saved))
        ? saved
        : kProfilePromptOptions.first;
  }

  Future<void> _openEditor() async {
    final profile = ref.read(onboardingProvider).profile;
    final initialAnswer =
        profile.promptQuestion == _selectedPrompt ? profile.promptAnswer : '';
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PromptEditorScreen(
          promptQuestion: _selectedPrompt,
          initialAnswer: initialAnswer,
          initialShowOnProfile: profile.showPromptOnProfile,
        ),
      ),
    );
    if (saved == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.background;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surface;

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
          'Profile Prompts',
          style: AppTypography.headlineMedium.copyWith(color: textColor),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FeatureIntro(
                title: 'Pick a prompt.',
                description:
                    'Choose one conversation starter to spotlight on your profile.',
                icon: Icons.edit_note_rounded,
                accent: AppColors.matchAccent,
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.separated(
                  itemCount: kProfilePromptOptions.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final prompt = kProfilePromptOptions[index];
                    final isSelected = prompt == _selectedPrompt;
                    return Material(
                      color: isSelected
                          ? (isDark
                              ? AppColors.encreElevated
                              : AppColors.glacierLight)
                          : surfaceColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isSelected
                              ? (isDark
                                  ? AppColors.accent
                                  : AppColors.primary)
                              : AppColors.adaptiveBorder(isDark),
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => setState(() => _selectedPrompt = prompt),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  prompt,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: textColor,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Icon(
                                isSelected
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: isSelected
                                    ? AppColors.adaptiveAccent(isDark)
                                    : (isDark
                                        ? AppColors.textTertiaryDark
                                        : AppColors.textTertiary),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Use selected prompt',
                icon: Icons.arrow_forward_rounded,
                onPressed: _openEditor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Screen 2: "Make it yours." — edit prompt answer with 160-char counter & visibility switch.
class PromptEditorScreen extends ConsumerStatefulWidget {
  final String promptQuestion;
  final String initialAnswer;
  final bool initialShowOnProfile;

  const PromptEditorScreen({
    super.key,
    required this.promptQuestion,
    this.initialAnswer = '',
    this.initialShowOnProfile = true,
  });

  @override
  ConsumerState<PromptEditorScreen> createState() => _PromptEditorScreenState();
}

class _PromptEditorScreenState extends ConsumerState<PromptEditorScreen> {
  static const int _maxCharacters = 160;
  late final TextEditingController _answerController;
  late bool _showOnProfile;

  @override
  void initState() {
    super.initState();
    _answerController = TextEditingController(text: widget.initialAnswer);
    _showOnProfile = widget.initialShowOnProfile;
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  void _savePrompt() {
    final trimmed = _answerController.text.trim();
    if (trimmed.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Write a short answer before saving your prompt.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    ref.read(onboardingProvider.notifier).updatePrompt(
          question: widget.promptQuestion,
          answer: trimmed,
          showOnProfile: _showOnProfile,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile prompt saved!'),
        backgroundColor: AppColors.primary,
      ),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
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
          'Edit Prompt',
          style: AppTypography.headlineMedium.copyWith(color: textColor),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FeatureIntro(
                title: 'Make it yours.',
                description:
                    'A specific detail gives matches an easy opening line.',
                icon: Icons.auto_awesome_rounded,
                accent: AppColors.matchAccent,
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.encreElevated
                      : AppColors.glacierLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? AppColors.borderDark
                        : AppColors.glacierBorder,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SELECTED PROMPT',
                      style: AppTypography.labelSmall.copyWith(
                        color: mutedColor,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.promptQuestion,
                      style: AppTypography.headlineSmall.copyWith(
                        color: textColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _answerController,
                maxLines: 4,
                maxLength: _maxCharacters,
                onChanged: (_) => setState(() {}),
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: 'Share your take in a sentence or two...',
                  counterText: '${_answerController.text.length}/$_maxCharacters',
                ),
              ),
              const SizedBox(height: 12),
              Material(
                color: surfaceColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: AppColors.adaptiveBorder(isDark)),
                ),
                clipBehavior: Clip.antiAlias,
                child: SwitchListTile.adaptive(
                  value: _showOnProfile,
                  title: Text(
                    'Show it on my profile',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    'Control whether matches see this prompt card.',
                    style: TextStyle(color: mutedColor, fontSize: 12),
                  ),
                  activeColor: isDark ? AppColors.accent : AppColors.primary,
                  onChanged: (val) => setState(() => _showOnProfile = val),
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Save prompt',
                icon: Icons.check_rounded,
                onPressed: _savePrompt,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
