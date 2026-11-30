import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inclusive_dating/core/theme/app_colors.dart';
import 'package:inclusive_dating/core/theme/app_typography.dart';
import 'package:inclusive_dating/core/widgets/feature_intro.dart';
import 'package:inclusive_dating/core/widgets/primary_button.dart';
import 'package:inclusive_dating/core/widgets/secondary_button.dart';
import '../providers/chat_provider.dart';

/// Figma PDF: "Report a concern" screen (Harassment / Inappropriate content / Other).
class ReportConcernScreen extends ConsumerStatefulWidget {
  final String matchId;
  final String participantName;

  const ReportConcernScreen({
    super.key,
    required this.matchId,
    required this.participantName,
  });

  @override
  ConsumerState<ReportConcernScreen> createState() =>
      _ReportConcernScreenState();
}

class _ReportConcernScreenState extends ConsumerState<ReportConcernScreen> {
  static const List<String> _categories = [
    'Harassment',
    'Inappropriate content',
    'Fake or misleading profile',
    'Other',
  ];

  String _selectedCategory = _categories.first;
  final TextEditingController _detailsController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    setState(() => _isSubmitting = true);
    final details = _detailsController.text.trim();
    final reason = details.isEmpty
        ? _selectedCategory
        : '$_selectedCategory: $details';

    await ref.read(chatServiceProvider).reportIncident(
          matchId: widget.matchId,
          reason: reason,
          confidence: '1.0',
        );

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Safety report submitted. Our team will review it.'),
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
          'Safety Report',
          style: AppTypography.headlineMedium.copyWith(color: textColor),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FeatureIntro(
                title: 'Report a concern',
                description:
                    'Let us know what happened with ${widget.participantName}. Reports are confidential.',
                icon: Icons.report_outlined,
                accent: AppColors.error,
              ),
              const SizedBox(height: 18),
              for (final cat in _categories) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: _selectedCategory == cat
                        ? (isDark
                            ? AppColors.encreElevated
                            : AppColors.glacierLight)
                        : surfaceColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: _selectedCategory == cat
                            ? (isDark ? AppColors.accent : AppColors.primary)
                            : AppColors.adaptiveBorder(isDark),
                        width: _selectedCategory == cat ? 1.5 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: RadioListTile<String>(
                      value: cat,
                      groupValue: _selectedCategory,
                      activeColor:
                          isDark ? AppColors.accent : AppColors.primary,
                      title: Text(
                        cat,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedCategory = val);
                        }
                      },
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              TextField(
                controller: _detailsController,
                maxLines: 3,
                style: TextStyle(color: textColor),
                decoration: const InputDecoration(
                  hintText: 'Optional details to help our safety team...',
                ),
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                label: 'Submit report',
                isLoading: _isSubmitting,
                onPressed: _isSubmitting ? null : _submitReport,
              ),
              const SizedBox(height: 10),
              SecondaryButton(
                label: 'Cancel',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
