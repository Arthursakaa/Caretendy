import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/asset_category.dart';
import '../../domain/asset_item.dart';
import '../assets_provider.dart';

/// Add or Edit Asset screen (`add_asset.png` & `UX_FLOW.md` §5).
class AddEditAssetScreen extends StatefulWidget {
  const AddEditAssetScreen({super.key, this.assetId});

  /// When non-null, edits the existing asset with this ID.
  final String? assetId;

  bool get isEditMode => assetId != null;

  @override
  State<AddEditAssetScreen> createState() => _AddEditAssetScreenState();
}

class _AddEditAssetScreenState extends State<AddEditAssetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _priceController = TextEditingController();
  final _notesController = TextEditingController();

  AssetCategory _selectedCategory = AssetCategory.electronics;
  DateTime? _purchaseDate;
  DateTime? _warrantyExpiryDate;
  var _submittedOnce = false;
  var _didPopulateEdit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didPopulateEdit && widget.isEditMode) {
      final existing = context.read<AssetsProvider>().findById(widget.assetId!);
      if (existing != null) {
        _nameController.text = existing.name;
        _selectedCategory = existing.category;
        _brandController.text = existing.brand ?? '';
        _modelController.text = existing.model ?? '';
        if (existing.purchasePrice != null) {
          _priceController.text = existing.purchasePrice.toString();
        }
        _purchaseDate = existing.purchaseDate;
        _warrantyExpiryDate = existing.warrantyExpiryDate;
        _notesController.text = existing.notes ?? '';
      }
      _didPopulateEdit = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _priceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  int? _parsePrice(String raw) {
    final digitsOnly = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return null;
    return int.tryParse(digitsOnly);
  }

  Future<void> _handleSave() async {
    setState(() => _submittedOnce = true);
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    FocusScope.of(context).unfocus();

    final input = AssetUpsertInput(
      name: _nameController.text.trim(),
      category: _selectedCategory,
      brand: _brandController.text.trim(),
      model: _modelController.text.trim(),
      purchaseDate: _purchaseDate,
      purchasePrice: _parsePrice(_priceController.text),
      warrantyExpiryDate: _warrantyExpiryDate,
      notes: _notesController.text.trim(),
    );

    final provider = context.read<AssetsProvider>();
    final result = widget.isEditMode
        ? await provider.updateAsset(widget.assetId!, input)
        : await provider.createAsset(input);

    if (!mounted) return;
    if (result != null) {
      context.pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final provider = context.watch<AssetsProvider>();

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
              widget.isEditMode ? 'Edit Asset' : 'Add Asset',
              style: AppTypography.title.copyWith(color: colors.textPrimary),
            ),
            Text(
              widget.isEditMode
                  ? 'Update item details and notes'
                  : 'Register a personal item to track its care',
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
                    // Section 1: Asset Information
                    const SectionHeader(
                      title: 'Asset Information',
                      trailingLabel: '* Required',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      key: const ValueKey<String>('asset-name-field'),
                      label: 'Asset name',
                      isRequired: true,
                      hintText: 'e.g. ASUS Vivobook Laptop',
                      helperText: 'Use a clear name you will recognize later',
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter an asset name.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Category 3x2 Selector Grid
                    Row(
                      children: [
                        Text(
                          'Category',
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
                    GridView.count(
                      crossAxisCount: 3,
                      crossAxisSpacing: AppSpacing.sm,
                      mainAxisSpacing: AppSpacing.sm,
                      childAspectRatio: 1.02,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: AssetCategory.values.map((category) {
                        return CategoryTile(
                          key: ValueKey<String>('cat-tile-${category.name}'),
                          label: category.label,
                          icon: category.icon,
                          selected: _selectedCategory == category,
                          onTap: () {
                            setState(() => _selectedCategory = category);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    // Section 2: Additional Details
                    const SectionHeader(
                      title: 'Additional Details',
                      trailingLabel: 'Optional',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppTextField(
                            key: const ValueKey<String>('asset-brand-field'),
                            label: 'Brand',
                            hintText: 'e.g. ASUS',
                            controller: _brandController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: AppTextField(
                            key: const ValueKey<String>('asset-model-field'),
                            label: 'Model',
                            hintText: 'e.g. X1404ZA',
                            controller: _modelController,
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    DatePickerField(
                      label: 'Purchase date',
                      hintText: 'Select purchase date',
                      selectedDate: _purchaseDate,
                      lastDate: DateTime.now().add(const Duration(days: 1)),
                      onDateSelected: (date) {
                        setState(() => _purchaseDate = date);
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    MoneyInputField(
                      key: const ValueKey<String>('asset-price-field'),
                      label: 'Purchase price',
                      hintText: '0',
                      controller: _priceController,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    DatePickerField(
                      label: 'Warranty expiry',
                      hintText: 'Select warranty expiry date',
                      selectedDate: _warrantyExpiryDate,
                      onDateSelected: (date) {
                        setState(() => _warrantyExpiryDate = date);
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      key: const ValueKey<String>('asset-notes-field'),
                      label: 'Notes',
                      hintText:
                          'Warranty info, serial number, or service notes',
                      controller: _notesController,
                      maxLines: 3,
                      textInputAction: TextInputAction.newline,
                    ),
                  ],
                ),
              ),

              // Sticky Bottom Save Bar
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
                  key: const ValueKey<String>('save-asset-btn'),
                  label: widget.isEditMode ? 'Save changes' : 'Save asset',
                  isLoading: provider.isSaving,
                  onPressed: _handleSave,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
