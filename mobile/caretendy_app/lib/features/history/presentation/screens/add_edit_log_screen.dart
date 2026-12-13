import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../assets/domain/asset_item.dart';
import '../../../assets/presentation/assets_provider.dart';
import '../../domain/maintenance_log.dart';
import '../history_provider.dart';

/// Add or Edit manual Maintenance Log screen (`API_SPECIFICATION.md` §7).
class AddEditLogScreen extends StatefulWidget {
  const AddEditLogScreen({super.key, this.logId, this.initialAssetId});

  final String? logId;
  final String? initialAssetId;

  bool get isEditMode => logId != null;

  @override
  State<AddEditLogScreen> createState() => _AddEditLogScreenState();
}

class _AddEditLogScreenState extends State<AddEditLogScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _costController = TextEditingController();
  final _providerController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedAssetId;
  DateTime _performedDate = DateTime.now();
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
      final existing = context.read<HistoryProvider>().findById(widget.logId!);
      if (existing != null) {
        _selectedAssetId = existing.assetId;
        _titleController.text = existing.title;
        _performedDate = existing.performedDate;
        if (existing.cost != null) {
          _costController.text = existing.cost.toString();
        }
        _providerController.text = existing.providerName ?? '';
        _notesController.text = existing.notes ?? '';
      }
    } else {
      _selectedAssetId =
          widget.initialAssetId ??
          (assetsProvider.activeAssets.isNotEmpty
              ? assetsProvider.activeAssets.first.id
              : null);
    }

    _initialized = true;
  }

  @override
  void dispose() {
    _titleController.dispose();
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

  Future<void> _handleSave(List<AssetItem> assets) async {
    setState(() => _submittedOnce = true);
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    AssetItem? selectedAsset;
    for (final a in assets) {
      if (a.id == _selectedAssetId) {
        selectedAsset = a;
        break;
      }
    }
    if (selectedAsset == null) return;

    FocusScope.of(context).unfocus();

    final input = MaintenanceLogInput(
      assetId: selectedAsset.id,
      assetName: selectedAsset.name,
      title: _titleController.text.trim(),
      performedDate: _performedDate,
      cost: _parseCost(_costController.text),
      providerName: _providerController.text.trim(),
      notes: _notesController.text.trim(),
      illustration: selectedAsset.illustration,
    );

    final provider = context.read<HistoryProvider>();
    final result = widget.isEditMode
        ? await provider.updateLog(widget.logId!, input)
        : await provider.createLog(input);

    if (!mounted) return;
    if (result != null) {
      context.pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final assets = context.watch<AssetsProvider>().activeAssets;
    final historyProvider = context.watch<HistoryProvider>();

    if (_selectedAssetId == null && assets.isNotEmpty) {
      _selectedAssetId = assets.first.id;
    }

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
              widget.isEditMode ? 'Edit Care Log' : 'Log Maintenance',
              style: AppTypography.title.copyWith(color: colors.textPrimary),
            ),
            Text(
              'Record completed care and actual cost',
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
                          'Add an asset first before recording care history.',
                          style: AppTypography.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      )
                    else
                      DropdownButtonFormField<String>(
                        key: const ValueKey<String>('log-asset-dropdown'),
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

                    AppTextField(
                      key: const ValueKey<String>('log-title-field'),
                      label: 'Maintenance title',
                      isRequired: true,
                      hintText: 'e.g. Battery replacement',
                      controller: _titleController,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter a maintenance title.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),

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
                      key: const ValueKey<String>('log-cost-field'),
                      label: 'Actual cost',
                      hintText: '0',
                      controller: _costController,
                    ),
                    const SizedBox(height: AppSpacing.sm),

                    AppTextField(
                      key: const ValueKey<String>('log-provider-field'),
                      label: 'Service provider',
                      hintText: 'e.g. Authorized Service Center or Self',
                      controller: _providerController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSpacing.sm),

                    AppTextField(
                      key: const ValueKey<String>('log-notes-field'),
                      label: 'Notes',
                      hintText:
                          'Parts replaced, receipt details, or observations',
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
                  key: const ValueKey<String>('save-log-btn'),
                  label: widget.isEditMode ? 'Save changes' : 'Save log',
                  isLoading: historyProvider.isSaving,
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
