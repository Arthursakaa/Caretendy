import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/app_routes.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/auth_provider.dart';

/// Interactive visual walkthrough shown once after registration and replayable
/// anytime from Profile -> App guide & walkthrough.
class AppGuideScreen extends StatefulWidget {
  const AppGuideScreen({super.key});

  @override
  State<AppGuideScreen> createState() => _AppGuideScreenState();
}

class _AppGuideScreenState extends State<AppGuideScreen> {
  final _pageController = PageController();
  int _currentIndex = 0;

  static const _slides = <({String title, String description})>[
    (
      title: 'Track every asset & warranty',
      description:
          'Save purchase details once and watch warranty countdowns alert you before coverage expires.',
    ),
    (
      title: 'See what needs care next',
      description:
          'Your week strip and priority card surface urgent maintenance so nothing slips through the cracks.',
    ),
    (
      title: 'Complete or snooze in one tap',
      description:
          'Swipe right on any schedule to log a service, or swipe left to push it back by 3 or 7 days.',
    ),
    (
      title: 'Stay ahead of costs & reminders',
      description:
          'Explore 6-month, yearly, or all-time spending and get 9:00 AM alerts before tasks are due.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finishGuide() {
    context.read<AuthProvider>().completeOnboardingGuide();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  void _nextSlide() {
    if (_currentIndex >= _slides.length - 1) {
      _finishGuide();
      return;
    }
    final duration = AppMotion.effective(context, AppMotion.normal);
    if (duration == Duration.zero) {
      _pageController.jumpToPage(_currentIndex + 1);
    } else {
      _pageController.nextPage(duration: duration, curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final brightness = Theme.of(context).brightness;
    final isLast = _currentIndex == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.screenAll,
          child: Column(
            children: [
              // Top bar: step counter + always-visible Skip button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceWarm,
                      borderRadius: AppRadius.full,
                    ),
                    child: Text(
                      '${_currentIndex + 1} of ${_slides.length}',
                      style: AppTypography.tabular(
                        AppTypography.caption.copyWith(
                          color: colors.warmAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  AppPressable(
                    key: const ValueKey<String>('guide-skip-btn'),
                    borderRadius: AppRadius.full,
                    onPressed: _finishGuide,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: Text(
                        'Skip',
                        style: AppTypography.labelLarge.copyWith(
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Visual simulations PageView
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) =>
                      setState(() => _currentIndex = index),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _buildSimulation(index, brightness),
                                const SizedBox(height: AppSpacing.xxl),
                                Text(
                                  slide.title,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.title.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                  ),
                                  child: Text(
                                    slide.description,
                                    textAlign: TextAlign.center,
                                    style: AppTypography.body.copyWith(
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Progress dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  final active = i == _currentIndex;
                  return AnimatedContainer(
                    duration: AppMotion.effective(context, AppMotion.fast),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? colors.warmAccent : colors.border,
                      borderRadius: AppRadius.full,
                    ),
                  );
                }),
              ),
              const SizedBox(height: AppSpacing.xl),

              PrimaryButton(
                key: const ValueKey<String>('guide-next-btn'),
                label: isLast ? 'Start using Caretendy' : 'Next',
                icon: isLast ? Icons.check_rounded : Icons.arrow_forward_rounded,
                onPressed: _nextSlide,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSimulation(int index, Brightness brightness) {
    return switch (index) {
      0 => _WarrantySimulationCard(brightness: brightness),
      1 => _WeekAndPrioritySimulation(brightness: brightness),
      2 => const _InteractiveScheduleSimulation(),
      _ => const _InsightsAndReminderSimulation(),
    };
  }
}

class _WarrantySimulationCard extends StatefulWidget {
  const _WarrantySimulationCard({required this.brightness});

  final Brightness brightness;

  @override
  State<_WarrantySimulationCard> createState() =>
      _WarrantySimulationCardState();
}

class _WarrantySimulationCardState extends State<_WarrantySimulationCard> {
  bool _showExpiringSoon = true;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final badgeColor = _showExpiringSoon
        ? colors.statusDueToday
        : colors.statusCompleted;
    final progress = _showExpiringSoon ? 0.16 : 0.78;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: colors.surfaceWarm,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Container(
            padding: AppSpacing.cardPadding,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: AppRadius.card,
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: colors.surfaceElevated,
                    borderRadius: AppRadius.cardCompact,
                  ),
                  child: Image.asset(
                    AppAssets.assetLaptop(widget.brightness),
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => Icon(
                      LucideIcons.laptop,
                      color: colors.warmAccent,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ASUS Vivobook Pro 15',
                        style: AppTypography.cardTitle.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        'Electronics • Rp14,500,000',
                        style: AppTypography.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: AppSpacing.cardPadding,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: AppRadius.card,
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Warranty Coverage',
                        style: AppTypography.labelLarge.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.14),
                        borderRadius: AppRadius.full,
                      ),
                      child: Text(
                        _showExpiringSoon ? 'Expiring in 22 days' : 'Active • 185 days',
                        style: AppTypography.caption.copyWith(
                          color: badgeColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: AppRadius.full,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progress),
                    duration: AppMotion.effective(context, AppMotion.normal),
                    builder: (_, val, _) => LinearProgressIndicator(
                      value: val,
                      minHeight: 8,
                      backgroundColor: colors.surfaceElevated,
                      valueColor: AlwaysStoppedAnimation<Color>(badgeColor),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppPressable(
            onPressed: () =>
                setState(() => _showExpiringSoon = !_showExpiringSoon),
            borderRadius: AppRadius.full,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadius.full,
                border: Border.all(color: colors.border),
              ),
              child: Text(
                'Tap to preview warranty states',
                style: AppTypography.caption.copyWith(
                  color: colors.warmAccent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekAndPrioritySimulation extends StatefulWidget {
  const _WeekAndPrioritySimulation({required this.brightness});

  final Brightness brightness;

  @override
  State<_WeekAndPrioritySimulation> createState() =>
      _WeekAndPrioritySimulationState();
}

class _WeekAndPrioritySimulationState
    extends State<_WeekAndPrioritySimulation> {
  int _selectedDay = 0;

  static const _samples = [
    (day: 'Now', date: '15', task: 'Wash AC filter & drain', asset: 'Living Room AC', badge: 'Due today'),
    (day: 'Thu', date: '17', task: 'Backup SSD & firmware', asset: 'ASUS Vivobook', badge: 'Due soon'),
    (day: 'Sat', date: '19', task: 'Check tire PSI & chain', asset: 'Polygon Bike', badge: 'Upcoming'),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sample = _samples[_selectedDay];

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: colors.surfaceWarm,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Row(
            children: List.generate(_samples.length, (i) {
              final item = _samples[i];
              final selected = i == _selectedDay;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
                  child: AppPressable(
                    onPressed: () => setState(() => _selectedDay = i),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? colors.brandPrimary : colors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: selected ? null : Border.all(color: colors.border),
                      ),
                      child: Column(
                        children: [
                          Text(
                            item.day,
                            style: AppTypography.caption.copyWith(
                              color: selected
                                  ? colors.onActionPrimary.withValues(alpha: 0.8)
                                  : colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.date,
                            style: AppTypography.cardTitle.copyWith(
                              color: selected
                                  ? colors.onActionPrimary
                                  : colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: AppSpacing.cardPadding,
            decoration: BoxDecoration(
              color: AppBrandColors.terracottaClay,
              borderRadius: AppRadius.card,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppBrandColors.deepPineCharcoal,
                          borderRadius: AppRadius.full,
                        ),
                        child: Text(
                          sample.badge,
                          style: AppTypography.caption.copyWith(
                            color: AppBrandColors.pureWhite,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        sample.task,
                        style: AppTypography.cardTitle.copyWith(
                          color: AppBrandColors.pureWhite,
                        ),
                      ),
                      Text(
                        sample.asset,
                        style: AppTypography.caption.copyWith(
                          color: AppBrandColors.pureWhite.withValues(alpha: 0.84),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  width: 52,
                  height: 52,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: AppRadius.cardCompact,
                  ),
                  child: Image.asset(
                    AppAssets.assetAirConditioner(widget.brightness),
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => Icon(
                      LucideIcons.fan,
                      color: colors.warmAccent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InteractiveScheduleSimulation extends StatefulWidget {
  const _InteractiveScheduleSimulation();

  @override
  State<_InteractiveScheduleSimulation> createState() =>
      _InteractiveScheduleSimulationState();
}

class _InteractiveScheduleSimulationState
    extends State<_InteractiveScheduleSimulation> {
  bool _completed = false;
  int _snoozeDays = 0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dueText = _completed
        ? 'Logged to Care History'
        : _snoozeDays == 0
        ? 'Due Dec 15, 2026'
        : 'Snoozed to Dec ${15 + _snoozeDays}, 2026';

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: colors.surfaceWarm,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          ScheduleListTile(
            title: 'Clean cooling fans & vents',
            assetName: 'ASUS Vivobook Pro 15',
            dueLabel: dueText,
            status: _completed
                ? CareStatus.completed
                : _snoozeDays > 0
                ? CareStatus.upcoming
                : CareStatus.dueToday,
            isCompleted: _completed,
            isHighlighted: !_completed && _snoozeDays == 0,
            onToggleComplete: (v) => setState(() => _completed = v),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppPressable(
                  key: const ValueKey<String>('guide-try-done'),
                  onPressed: () => setState(() {
                    _completed = !_completed;
                    if (_completed) _snoozeDays = 0;
                  }),
                  borderRadius: AppRadius.full,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: colors.statusCompleted,
                      borderRadius: AppRadius.full,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _completed ? 'Undo Done' : 'Try Done',
                      style: AppTypography.caption.copyWith(
                        color: AppBrandColors.pureWhite,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppPressable(
                  key: const ValueKey<String>('guide-try-snooze'),
                  onPressed: () => setState(() {
                    _completed = false;
                    _snoozeDays = _snoozeDays == 3 ? 0 : 3;
                  }),
                  borderRadius: AppRadius.full,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: AppRadius.full,
                      border: Border.all(color: colors.border),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _snoozeDays == 3 ? 'Reset Date' : 'Try +3d Snooze',
                      style: AppTypography.caption.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InsightsAndReminderSimulation extends StatefulWidget {
  const _InsightsAndReminderSimulation();

  @override
  State<_InsightsAndReminderSimulation> createState() =>
      _InsightsAndReminderSimulationState();
}

class _InsightsAndReminderSimulationState
    extends State<_InsightsAndReminderSimulation> {
  bool _yearly = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bars = _yearly
        ? const [('2024', 0.45), ('2025', 0.72), ('2026', 0.92)]
        : const [('Jul', 0.55), ('Aug', 0.70), ('Sep', 0.60), ('Oct', 0.75), ('Nov', 0.45), ('Dec', 0.65)];

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: colors.surfaceWarm,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Container(
            padding: AppSpacing.cardPadding,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: AppRadius.card,
              border: Border.all(color: colors.border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _yearly ? 'Yearly Spending' : '6-Month Spending',
                        style: AppTypography.labelLarge.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    AppPressable(
                      onPressed: () => setState(() => _yearly = !_yearly),
                      borderRadius: AppRadius.full,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceWarm,
                          borderRadius: AppRadius.full,
                        ),
                        child: Text(
                          _yearly ? 'Switch 6M' : 'Switch All',
                          style: AppTypography.caption.copyWith(
                            color: colors.warmAccent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 78,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      for (var i = 0; i < bars.length; i++)
                        Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            AnimatedContainer(
                              duration: AppMotion.effective(
                                context,
                                AppMotion.normal,
                              ),
                              width: _yearly ? 34 : 18,
                              height: 52 * bars[i].$2,
                              decoration: BoxDecoration(
                                color: i == bars.length - 1
                                    ? colors.warmAccent
                                    : colors.warmAccent.withValues(alpha: 0.35),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              bars[i].$1,
                              style: AppTypography.caption.copyWith(
                                fontSize: 10,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: AppRadius.card,
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.notifications_active_outlined,
                  size: 18,
                  color: colors.warmAccent,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    '9:00 AM reminders: 3d before • 1d before • Due day',
                    style: AppTypography.caption.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
