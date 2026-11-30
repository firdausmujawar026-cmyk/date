import 'package:flutter/material.dart';
import 'package:inclusive_dating/core/theme/app_colors.dart';
import 'package:inclusive_dating/core/theme/app_typography.dart';
import 'package:inclusive_dating/core/widgets/feature_intro.dart';

/// Figma PDF: Dedicated Private AI Coach conversation screen.
/// Replies remain local and private to the user; "Use in chat" inserts a draft
/// directly into the active match composer.
class PrivateAiCoachScreen extends StatefulWidget {
  final String matchName;
  final List<String> sharedInterests;
  final List<Map<String, String>> initialHistory;

  const PrivateAiCoachScreen({
    super.key,
    required this.matchName,
    this.sharedInterests = const [],
    this.initialHistory = const [],
  });

  @override
  State<PrivateAiCoachScreen> createState() => _PrivateAiCoachScreenState();
}

class _PrivateAiCoachScreenState extends State<PrivateAiCoachScreen> {
  final TextEditingController _composer = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final List<Map<String, String>> _messages;

  static const List<String> _quickPrompts = [
    'Suggest a warm first message',
    'How do I ask for coffee softly?',
    'Give me a playful reply',
  ];

  @override
  void initState() {
    super.initState();
    _messages = List<Map<String, String>>.from(widget.initialHistory);
  }

  @override
  void dispose() {
    _composer.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _generateSuggestion(String prompt) {
    final topic = widget.sharedInterests.isNotEmpty
        ? widget.sharedInterests.first
        : 'good coffee';
    final lower = prompt.toLowerCase();
    if (lower.contains('first') || lower.contains('open')) {
      return 'Hey ${widget.matchName}, I saw we both enjoy $topic — any favorite neighborhood spot lately?';
    }
    if (lower.contains('coffee') || lower.contains('date')) {
      return 'Would you be up for grabbing $topic or a quick weekend walk sometime this week?';
    }
    return 'I\'m definitely intrigued — tell me your hot take on $topic before Saturday!';
  }

  void _sendPrompt(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _composer.clear();
    setState(() {
      _messages.add({
        'user': trimmed,
        'coach': _generateSuggestion(trimmed),
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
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
          'Private AI Coach',
          style: AppTypography.headlineMedium.copyWith(color: textColor),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.encreElevated
                    : AppColors.glacierLight,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark
                      ? AppColors.borderDark
                      : AppColors.glacierBorder,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 16,
                    color: AppColors.adaptiveAccent(isDark),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This conversation is only visible to you.',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  FeatureIntro(
                    title: 'Coach for ${widget.matchName}',
                    description:
                        'Brainstorm openers or replies in private, then insert your favorite into chat.',
                    icon: Icons.psychology_outlined,
                    accent: AppColors.accentTeal,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _quickPrompts.map((p) {
                      return ActionChip(
                        label: Text(p, style: const TextStyle(fontSize: 12)),
                        onPressed: () => _sendPrompt(p),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  if (_messages.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: AppColors.adaptiveBorder(isDark)),
                      ),
                      child: Text(
                        'Pick a prompt above or ask your AI Coach how to respond naturally.',
                        style: TextStyle(color: mutedColor, fontSize: 13),
                      ),
                    ),
                  for (final turn in _messages) ...[
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8, left: 40),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.surfaceElevatedDark
                              : AppColors.secondary,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          turn['user'] ?? '',
                          style: TextStyle(color: textColor, fontSize: 13),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 14, right: 24),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.adaptiveBorder(isDark),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              turn['coach'] ?? '',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 13.5,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.edit_rounded, size: 15),
                              label: const Text('Use in chat'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 36),
                                foregroundColor: isDark
                                    ? AppColors.accent
                                    : AppColors.primary,
                              ),
                              onPressed: () {
                                Navigator.of(context).pop(turn['coach']);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: BoxDecoration(
                color: surfaceColor,
                border: Border(
                  top: BorderSide(color: AppColors.adaptiveBorder(isDark)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _composer,
                      style: TextStyle(color: textColor),
                      decoration: const InputDecoration(
                        hintText: 'Ask Private AI Coach...',
                        isDense: true,
                      ),
                      onSubmitted: _sendPrompt,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(
                      Icons.send_rounded,
                      color: AppColors.adaptiveAccent(isDark),
                    ),
                    onPressed: () => _sendPrompt(_composer.text),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
