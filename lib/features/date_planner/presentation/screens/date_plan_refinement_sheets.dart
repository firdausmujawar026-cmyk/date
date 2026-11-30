import 'package:flutter/material.dart';
import 'package:inclusive_dating/core/theme/app_colors.dart';
import 'package:inclusive_dating/core/theme/app_typography.dart';
import 'package:inclusive_dating/core/widgets/feature_intro.dart';
import 'package:inclusive_dating/core/widgets/primary_button.dart';
import 'package:inclusive_dating/core/widgets/secondary_button.dart';
import '../../domain/models/date_plan_model.dart';

/// Figma PDF: "Refine the plan" — lets the user request quick plan adjustments.
class RefinePlanSheet extends StatefulWidget {
  final DatePlan plan;

  const RefinePlanSheet({super.key, required this.plan});

  static Future<DatePlan?> show(BuildContext context, DatePlan plan) {
    return showModalBottomSheet<DatePlan>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RefinePlanSheet(plan: plan),
    );
  }

  @override
  State<RefinePlanSheet> createState() => _RefinePlanSheetState();
}

class _RefinePlanSheetState extends State<RefinePlanSheet> {
  static const List<String> _adjustmentOptions = [
    'Lower budget',
    'Earlier start',
    'Less travel',
    'Quieter spot',
  ];

  final Set<String> _selectedAdjustments = {'Lower budget'};
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  DatePlan _buildRevisedPlan() {
    final lowerBudget = _selectedAdjustments.contains('Lower budget');
    final earlierStart = _selectedAdjustments.contains('Earlier start');
    final lessTravel = _selectedAdjustments.contains('Less travel');

    final factor = lowerBudget ? 0.8 : 1.0;
    final revisedStops = widget.plan.stops.map((stop) {
      final adjustedCost = (stop.estimatedCost * factor).roundToDouble();
      final adjustedSlot =
          earlierStart ? '5:00 PM' : stop.timeSlot;
      final adjustedNeighborhood =
          lessTravel ? widget.plan.neighborhood : stop.neighborhood;
      return ItineraryStop(
        stepNumber: stop.stepNumber,
        timeSlot: adjustedSlot,
        venueName: stop.venueName,
        neighborhood: adjustedNeighborhood,
        activityTitle: stop.activityTitle,
        description: _noteController.text.trim().isNotEmpty &&
                stop.stepNumber == widget.plan.stops.length
            ? '${stop.description} (Note: ${_noteController.text.trim()})'
            : stop.description,
        estimatedCost: adjustedCost,
        durationMinutes: lessTravel
            ? (stop.durationMinutes - 15).clamp(30, 180)
            : stop.durationMinutes,
        isQueerFriendlyPartner: stop.isQueerFriendlyPartner,
        partnerDiscountDetails: stop.partnerDiscountDetails,
        imageUrl: stop.imageUrl,
      );
    }).toList();

    final newTotal = revisedStops.fold<double>(
      0,
      (sum, s) => sum + s.estimatedCost,
    );

    return widget.plan.copyWith(
      budgetLimit: lowerBudget
          ? (widget.plan.budgetLimit * 0.85).roundToDouble()
          : widget.plan.budgetLimit,
      totalEstimatedCost:
          newTotal > 0 ? newTotal : (widget.plan.totalEstimatedCost * factor),
      stops: revisedStops,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? AppColors.surfaceDark : AppColors.background;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;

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
              title: 'Refine the plan',
              description:
                  'Tell Date² what to tweak and get an updated itinerary immediately.',
              icon: Icons.tune_rounded,
              accent: AppColors.plannerAccent,
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _adjustmentOptions.map((option) {
                final selected = _selectedAdjustments.contains(option);
                return FilterChip(
                  label: Text(option),
                  selected: selected,
                  selectedColor:
                      isDark ? AppColors.encreElevated : AppColors.secondary,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedAdjustments.add(option);
                      } else {
                        _selectedAdjustments.remove(option);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _noteController,
              maxLines: 3,
              style: TextStyle(color: textColor),
              decoration: const InputDecoration(
                hintText: 'Add a note (e.g., prefer outdoor seating)...',
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Generate revised plan',
              icon: Icons.auto_awesome_rounded,
              onPressed: () {
                Navigator.of(context).pop(_buildRevisedPlan());
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Figma PDF: "Need a rain check?" — reschedule time picker & message request.
class RainCheckSheet extends StatefulWidget {
  final String matchName;

  const RainCheckSheet({super.key, required this.matchName});

  static Future<String?> show(BuildContext context, {required String matchName}) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RainCheckSheet(matchName: matchName),
    );
  }

  @override
  State<RainCheckSheet> createState() => _RainCheckSheetState();
}

class _RainCheckSheetState extends State<RainCheckSheet> {
  static const List<String> _slots = [
    'Tomorrow evening',
    'This Saturday afternoon',
    'Sunday brunch',
    'Next week',
  ];

  String _selectedSlot = _slots.first;
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? AppColors.surfaceDark : AppColors.background;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;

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
            FeatureIntro(
              title: 'Need a rain check?',
              description:
                  'Propose a new time to ${widget.matchName} without losing your itinerary.',
              icon: Icons.schedule_rounded,
              accent: AppColors.plannerAccent,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _slots.map((slot) {
                return ChoiceChip(
                  label: Text(slot),
                  selected: _selectedSlot == slot,
                  onSelected: (_) => setState(() => _selectedSlot = slot),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _noteController,
              maxLines: 2,
              style: TextStyle(color: textColor),
              decoration: const InputDecoration(
                hintText: 'Optional note (e.g., caught in traffic)...',
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Send change request',
              icon: Icons.send_rounded,
              onPressed: () {
                final extra = _noteController.text.trim();
                final message = extra.isEmpty
                    ? 'Hey ${widget.matchName}, can we rain-check our date plan to $_selectedSlot?'
                    : 'Hey ${widget.matchName}, can we rain-check to $_selectedSlot? $extra';
                Navigator.of(context).pop(message);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Figma PDF: "It's a date." — Mutual acceptance summary sheet.
class DateAcceptedSheet extends StatelessWidget {
  final String title;
  final String summary;

  const DateAcceptedSheet({
    super.key,
    required this.title,
    required this.summary,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String summary,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DateAcceptedSheet(title: title, summary: summary),
    );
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
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.plannerAccent.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.celebration_rounded,
              color: AppColors.plannerAccent,
              size: 34,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'It\'s a date.',
            style: AppTypography.headlineLarge.copyWith(color: textColor),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            summary,
            style: TextStyle(color: mutedColor, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          SecondaryButton(
            label: 'Back to chat',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    ),
    );
  }
}
