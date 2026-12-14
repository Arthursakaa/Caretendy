import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../assets/domain/asset_item.dart';
import '../../../assets/presentation/assets_provider.dart';
import '../../domain/maintenance_presets.dart';
import '../../domain/maintenance_schedule.dart';
import '../schedules_provider.dart';

/// Add or Edit Maintenance Schedule screen (`API_SPECIFICATION.md` §6).
class AddEditScheduleScreen extends StatefulWidget {
  const AddEditScheduleScreen({
    super.key,
    this.scheduleId,
    this.initialAssetId,
  });

  final String? scheduleId;
  final String? initialAssetId;

  bool get isEditMode => scheduleId != null;

  @override
  State<AddEditScheduleScreen> createState() => _AddEditScheduleScreenState();
}

class _AddEditScheduleScreenState extends State<AddEditScheduleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _costController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedAssetId;
  DateTime? _dueDate;
  RecurrenceType _recurrenceType = RecurrenceType.none;
  int _recurrenceInterval = 1;
  var _submittedOnce = false;
  var _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;

    final assetsProvider = context.read<AssetsProvider>();
    if (!assetsProvider.hasLoaded) {
      assetsProvider.loadAssets();
    }

    if (widget.isEditMode) {
      final existing = context.read<SchedulesProvider>().findById(
        widget.scheduleId!,
      );
      if (existing != null) {
        _selectedAssetId = existing.assetId;
        _titleController.text = existing.title;
        _dueDate = existing.dueDate;
        _recurrenceType = existing.recurrenceType;
        _recurrenceInterval = existing.recurrenceInterval;
        if (existing.estimatedCost != null) {
          _costController.text = existing.estimatedCost.toString();
        }
        _notesController.text = existing.description ?? '';
      }
    } else {
      _selectedAssetId =
          widget.initialAssetId ??
          (assetsProvider.activeAssets.isNotEmpty
              ? assetsProvider.activeAssets.first.id
              : null);
      _dueDate = DateTime.now().add(const Duration(days: 7));
    }

    _initialized = true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _costController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  int? _parseCost(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }

  Future<void> _handleSave(List<AssetItem> assets) async {
    setState(() => _submittedOnce = true);
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid || _dueDate == null) return;

    AssetItem? selectedAsset;
    for (final a in assets) {
      if (a.id == _selectedAssetId) {
        selectedAsset = a;
        break;
      }
    }
    if (selectedAsset == null) return;

    FocusScope.of(context).unfocus();

    final input = ScheduleUpsertInput(
      assetId: selectedAsset.id,
      assetName: selectedAsset.name,
      title: _titleController.text.trim(),
      dueDate: _dueDate!,
      description: _notesController.text.trim(),
      recurrenceType: _recurrenceType,
      recurrenceInterval: _recurrenceType == RecurrenceType.none
          ? 1
          : _recurrenceInterval,
      estimatedCost: _parseCost(_costController.text),
      illustration: selectedAsset.illustration,
    );

    final provider = context.read<SchedulesProvider>();
    final result = widget.isEditMode
        ? await provider.updateSchedule(widget.scheduleId!, input)
        : await provider.createSchedule(input);

    if (!mounted) return;
    if (result != null) {
      context.pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final assets = context.watch<AssetsProvider>().activeAssets;
    final schedulesProvider = context.watch<SchedulesProvider>();

    if (_selectedAssetId == null && assets.isNotEmpty) {
      _selectedAssetId = assets.first.id;
    }

    AssetItem? currentAsset;
    for (final a in assets) {
      if (a.id == _selectedAssetId) {
        currentAsset = a;
        break;
      }
    }
    final presets = !widget.isEditMode && currentAsset != null
        ? MaintenancePresets.forCategory(currentAsset.category)
        : const <MaintenancePreset>[];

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
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.isEditMode ? 'Edit Schedule' : 'Add Schedule',
              style: AppTypography.title.copyWith(color: colors.textPrimary),
            ),
            Text(
              'Set a recurring or one-time care reminder',
              style: AppTypography.caption.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: _submittedOnce
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: AppSpacing.screenAll,
                  children: [
                    // Asset Picker
                    Row(
                      children: [
                        Text(
                          'Asset',
                          style: AppTypography.labelLarge.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          '*',
                          style: AppTypography.labelLarge.copyWith(
                            color: colors.stateError,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (assets.isEmpty)
                      Container(
                        padding: AppSpacing.cardPadding,
                        decoration: BoxDecoration(
                          color: colors.surfaceElevated,
                          borderRadius: AppRadius.control,
                          border: Border.all(color: colors.border),
                        ),
                        child: Text(
                          'Add an asset first before creating a schedule.',
                          style: AppTypography.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      )
                    else
                      DropdownButtonFormField<String>(
                        key: const ValueKey<String>('schedule-asset-dropdown'),
                        initialValue: _selectedAssetId,
                        dropdownColor: colors.surface,
                        decoration: const InputDecoration(helperText: ' '),
                        items: assets
                            .map(
                              (asset) => DropdownMenuItem<String>(
                                value: asset.id,
                                child: Text(
                                  asset.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.body.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() => _selectedAssetId = value);
                        },
                        validator: (value) =>
                            value == null ? 'Select an asset.' : null,
                      ),
                    const SizedBox(height: AppSpacing.sm),

                    if (presets.isNotEmpty) ...[
                      Text(
                        'Suggested for ${currentAsset!.category.label}',
                        style: AppTypography.caption.copyWith(
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final preset in presets)
                            AppPressable(
                              key: ValueKey<String>(
                                'schedule-preset-${preset.title}',
                              ),
                              enforceMinTouchTarget: false,
                              borderRadius: AppRadius.full,
                              onPressed: () {
                                setState(() {
                                  _titleController.text = preset.title;
                                  _recurrenceType = preset.recurrenceType;
                                  _recurrenceInterval =
                                      preset.recurrenceInterval;
                                  _dueDate = DateTime.now().add(
                                    Duration(
                                      days: preset.defaultDueDaysFromNow,
                                    ),
                                  );
                                  if (preset.notes != null &&
                                      _notesController.text.trim().isEmpty) {
                                    _notesController.text = preset.notes!;
                                  }
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.surfaceWarm,
                                  borderRadius: AppRadius.full,
                                  border: Border.all(
                                    color: colors.warmAccent.withValues(
                                      alpha: 0.3,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  '${preset.title} • ${preset.intervalSummary}',
                                  style: AppTypography.caption.copyWith(
                                    color: colors.warmAccent,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    AppTextField(
                      key: const ValueKey<String>('schedule-title-field'),
                      label: 'Task title',
                      isRequired: true,
                      hintText: 'e.g. Clean cooling vents',
                      controller: _titleController,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter a maintenance task title.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),

                    DatePickerField(
                      label: 'Due date',
                      isRequired: true,
                      selectedDate: _dueDate,
                      onDateSelected: (date) => setState(() => _dueDate = date),
                      validator: (_) =>
                          _dueDate == null ? 'Select a due date.' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Recurrence selector
                    Text(
                      'Recurrence',
                      style: AppTypography.labelLarge.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: RecurrenceType.values.map((type) {
                        return AppFilterChip(
                          key: ValueKey<String>('recurrence-${type.name}'),
                          label: type.label,
                          selected: _recurrenceType == type,
                          onTap: () => setState(() => _recurrenceType = type),
                        );
                      }).toList(),
                    ),

                    if (_recurrenceType != RecurrenceType.none) ...[
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: AppRadius.control,
                          border: Border.all(color: colors.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Repeat every',
                              style: AppTypography.bodySmall.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AppPressable(
                                  semanticLabel: 'Decrease interval',
                                  borderRadius: AppRadius.full,
                                  onPressed: _recurrenceInterval > 1
                                      ? () => setState(
                                          () => _recurrenceInterval--,
                                        )
                                      : null,
                                  child: Center(
                                    child: Icon(
                                      Icons.remove_circle_outline_rounded,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                  ),
                                  child: Text(
                                    '$_recurrenceInterval',
                                    style: AppTypography.tabular(
                                      AppTypography.titleSmall.copyWith(
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                                AppPressable(
                                  semanticLabel: 'Increase interval',
                                  borderRadius: AppRadius.full,
                                  onPressed: _recurrenceInterval < 24
                                      ? () => setState(
                                          () => _recurrenceInterval++,
                                        )
                                      : null,
                                  child: Center(
                                    child: Icon(
                                      Icons.add_circle_outline_rounded,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),

                    MoneyInputField(
                      key: const ValueKey<String>('schedule-cost-field'),
                      label: 'Estimated cost',
                      hintText: '0',
                      controller: _costController,
                    ),
                    const SizedBox(height: AppSpacing.sm),

                    if (presets.isNotEmpty) ...[
                      Text(
                        'Suggested for ${currentAsset!.category.label}',
                        style: AppTypography.caption.copyWith(
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final preset in presets)
                            AppPressable(
                              key: ValueKey<String>(
                                'schedule-preset-${preset.title}',
                              ),
                              enforceMinTouchTarget: false,
                              borderRadius: AppRadius.full,
                              onPressed: () {
                                setState(() {
                                  _titleController.text = preset.title;
                                  _recurrenceType = preset.recurrenceType;
                                  _recurrenceInterval =
                                      preset.recurrenceInterval;
                                  _dueDate = DateTime.now().add(
                                    Duration(
                                      days: preset.defaultDueDaysFromNow,
                                    ),
                                  );
                                  if (preset.notes != null &&
                                      _notesController.text.trim().isEmpty) {
                                    _notesController.text = preset.notes!;
                                  }
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.surfaceWarm,
                                  borderRadius: AppRadius.full,
                                  border: Border.all(
                                    color: colors.warmAccent.withValues(
                                      alpha: 0.3,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  '${preset.title} • ${preset.intervalSummary}',
                                  style: AppTypography.caption.copyWith(
                                    color: colors.warmAccent,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    AppTextField(
                      key: const ValueKey<String>('schedule-notes-field'),
                      label: 'Notes',
                      hintText: 'Tools needed, service instructions, or parts',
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
                  key: const ValueKey<String>('save-schedule-btn'),
                  label: widget.isEditMode ? 'Save changes' : 'Save schedule',
                  isLoading: schedulesProvider.isSaving,
                  onPressed: assets.isEmpty ? null : () => _handleSave(assets),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
