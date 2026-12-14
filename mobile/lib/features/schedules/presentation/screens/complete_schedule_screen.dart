import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../history/presentation/history_provider.dart';
import '../../domain/maintenance_schedule.dart';
import '../schedules_provider.dart';

/// Schedule Completion screen (`UX_FLOW.md` §6 & `API_SPECIFICATION.md` §6).
///
/// Clearly explains that completing a schedule creates a linked maintenance
/// record and advances recurring schedules (or marks one-time schedules
/// inactive).
class CompleteScheduleScreen extends StatefulWidget {
  const CompleteScheduleScreen({super.key, required this.scheduleId});

  final String scheduleId;

  @override
  State<CompleteScheduleScreen> createState() => _CompleteScheduleScreenState();
}

class _CompleteScheduleScreenState extends State<CompleteScheduleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _costController = TextEditingController();
  final _providerController = TextEditingController();
  final _notesController = TextEditingController();
  late final ConfettiController _confettiController;

  DateTime _performedDate = DateTime.now();
  var _initialized = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(milliseconds: 550),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final schedule = context.read<SchedulesProvider>().findById(
      widget.scheduleId,
    );
    if (schedule?.estimatedCost != null) {
      _costController.text = schedule!.estimatedCost.toString();
    }
    _initialized = true;
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _costController.dispose();
    _providerController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  int? _parseCost(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }

  Future<void> _handleComplete(MaintenanceSchedule schedule) async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    FocusScope.of(context).unfocus();

    final result = await context.read<SchedulesProvider>().completeSchedule(
      schedule.id,
      ScheduleCompletionInput(
        performedDate: _performedDate,
        actualCost: _parseCost(_costController.text),
        providerName: _providerController.text.trim(),
        notes: _notesController.text.trim(),
      ),
    );

    if (!mounted) return;
    if (result != null) {
      await context.read<HistoryProvider>().recordFromScheduleCompletion(
        result.createdLog,
        illustration: schedule.illustration,
      );
      if (!mounted) return;
      final reduceMotion = MediaQuery.disableAnimationsOf(context);
      HapticFeedback.mediumImpact();
      if (!reduceMotion) {
        _confettiController.play();
        await Future<void>.delayed(const Duration(milliseconds: 650));
      }
      if (!mounted) return;
      final msg = schedule.isRecurring
          ? 'Maintenance logged. Next due date updated to ${AppFormatters.shortDate(result.updatedSchedule.dueDate)}.'
          : 'Maintenance logged and one-time schedule marked inactive.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      context.go(AppRoutes.schedule);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final provider = context.watch<SchedulesProvider>();
    final schedule = provider.findById(widget.scheduleId);

    if (schedule == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Complete Maintenance')),
        body: EmptyState(
          title: 'Schedule not found',
          message: 'This schedule is no longer available.',
          icon: Icons.event_busy_outlined,
          actionLabel: 'Back to Schedule',
          onAction: () => context.go(AppRoutes.schedule),
        ),
      );
    }

    final nextDue = schedule.computeNextDueDate();

    return Scaffold(
      appBar: AppBar(
        leading: AppPressable(
          semanticLabel: 'Back',
          borderRadius: AppRadius.full,
          onPressed: () => context.pop(),
          child: Center(
            child: Icon(Icons.arrow_back_rounded, color: colors.textPrimary),
          ),
        ),
        title: Text(
          'Complete Maintenance',
          style: AppTypography.title.copyWith(color: colors.textPrimary),
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: AppSpacing.screenAll,
                  children: [
                    // Clear explanation banner (`UX_FLOW.md` §10)
                    Container(
                      padding: AppSpacing.cardPadding,
                      decoration: BoxDecoration(
                        color: colors.surfaceWarm,
                        borderRadius: AppRadius.card,
                        border: Border.all(
                          color: colors.warmAccent.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            schedule.title,
                            style: AppTypography.titleSmall.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            schedule.assetName,
                            style: AppTypography.bodySmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 18,
                                color: colors.warmAccent,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  schedule.isRecurring && nextDue != null
                                      ? 'Completing this task creates a maintenance log in your Care History and moves the next due date to ${AppFormatters.longDate(nextDue)}.'
                                      : 'Completing this one-time task creates a maintenance log in your Care History and marks this schedule inactive.',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    DatePickerField(
                      label: 'Performed date',
                      isRequired: true,
                      selectedDate: _performedDate,
                      lastDate: DateTime.now().add(const Duration(days: 1)),
                      onDateSelected: (date) {
                        setState(() => _performedDate = date);
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),

                    MoneyInputField(
                      key: const ValueKey<String>('complete-cost-field'),
                      label: 'Actual cost',
                      hintText: '0',
                      helperText: 'Leave blank or 0 if performed yourself.',
                      controller: _costController,
                    ),
                    const SizedBox(height: AppSpacing.sm),

                    AppTextField(
                      key: const ValueKey<String>('complete-provider-field'),
                      label: 'Service provider',
                      hintText: 'e.g. Authorized Service Center or Self',
                      controller: _providerController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSpacing.sm),

                    AppTextField(
                      key: const ValueKey<String>('complete-notes-field'),
                      label: 'Notes',
                      hintText: 'Parts replaced, observations, or follow-ups',
                      controller: _notesController,
                      maxLines: 3,
                      textInputAction: TextInputAction.newline,
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border(top: BorderSide(color: colors.border)),
                ),
                child: PrimaryButton(
                  key: const ValueKey<String>('confirm-complete-schedule-btn'),
                  label: 'Complete & log care',
                  icon: Icons.check_rounded,
                  isLoading: provider.isSaving,
                  onPressed: () => _handleComplete(schedule),
                ),
              ),
            ],
          ),
        ),
      ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: pi / 2,
              emissionFrequency: 0.08,
              numberOfParticles: 18,
              maxBlastForce: 18,
              minBlastForce: 8,
              gravity: 0.3,
              colors: [
                colors.warmAccent,
                colors.statusCompleted,
                AppBrandColors.warmTerracotta,
                AppBrandColors.warmOffWhite,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
