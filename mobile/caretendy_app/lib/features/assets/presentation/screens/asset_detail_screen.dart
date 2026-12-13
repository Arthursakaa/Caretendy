import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/asset_item.dart';
import '../assets_provider.dart';

enum _AssetMenuAction { edit, toggleArchive, delete }

/// Asset Detail screen (`asset_detail.png` & `UX_FLOW.md` §5).
class AssetDetailScreen extends StatelessWidget {
  const AssetDetailScreen({super.key, required this.assetId});

  final String assetId;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final brightness = Theme.of(context).brightness;
    final provider = context.watch<AssetsProvider>();
    final asset = provider.findById(assetId);

    if (asset == null) {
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
            'Asset Detail',
            style: AppTypography.title.copyWith(color: colors.textPrimary),
          ),
        ),
        body: EmptyState(
          title: 'Asset not found',
          message: 'This item may have been removed from your logbook.',
          icon: Icons.inventory_2_outlined,
          actionLabel: 'Back to Assets',
          onAction: () => context.go(AppRoutes.assets),
        ),
      );
    }

    final thumbPath = asset.illustrationPath(brightness);
    final nextSchedule = asset.nextSchedule;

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
          'Asset Detail',
          style: AppTypography.title.copyWith(color: colors.textPrimary),
        ),
        actions: [
          PopupMenuButton<_AssetMenuAction>(
            key: const ValueKey<String>('asset-detail-overflow'),
            tooltip: 'More options',
            icon: Icon(Icons.more_vert_rounded, color: colors.textPrimary),
            color: colors.surface,
            onSelected: (action) => _handleMenuAction(context, asset, action),
            itemBuilder: (_) => [
              const PopupMenuItem<_AssetMenuAction>(
                value: _AssetMenuAction.edit,
                child: Text('Edit asset'),
              ),
              PopupMenuItem<_AssetMenuAction>(
                value: _AssetMenuAction.toggleArchive,
                child: Text(
                  asset.isArchived ? 'Restore asset' : 'Archive asset',
                ),
              ),
              PopupMenuItem<_AssetMenuAction>(
                value: _AssetMenuAction.delete,
                child: Text(
                  'Delete permanently',
                  style: TextStyle(color: colors.stateError),
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenAll,
          children: [
            // Hero Identity Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.xxl,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceWarm,
                borderRadius: AppRadius.card,
              ),
              child: Column(
                children: [
                  Container(
                    width: 112,
                    height: 112,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: AppRadius.card,
                    ),
                    alignment: Alignment.center,
                    child: thumbPath != null
                        ? Image.asset(
                            thumbPath,
                            fit: BoxFit.contain,
                            excludeFromSemantics: true,
                          )
                        : Icon(
                            asset.category.icon,
                            size: 48,
                            color: colors.warmAccent,
                          ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    asset.category.label,
                    style: AppTypography.caption.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    asset.name,
                    textAlign: TextAlign.center,
                    style: AppTypography.title.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  if (asset.effectiveStatus != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    StatusBadge(
                      status: asset.effectiveStatus!,
                      backgroundColor: colors.surface,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Asset Details Card
            _DetailCard(
              title: 'Asset Details',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (asset.brand != null)
                    _DetailKeyValueRow(label: 'Brand', value: asset.brand!),
                  if (asset.model != null)
                    _DetailKeyValueRow(label: 'Model', value: asset.model!),
                  if (asset.purchaseDate != null)
                    _DetailKeyValueRow(
                      label: 'Purchase date',
                      value: AppFormatters.longDate(asset.purchaseDate!),
                    ),
                  if (asset.purchasePrice != null)
                    _DetailKeyValueRow(
                      label: 'Purchase price',
                      value: AppFormatters.idr(asset.purchasePrice!),
                      isTabular: true,
                    ),
                  if (asset.warrantyExpiryDate != null)
                    _DetailKeyValueRow(
                      label: 'Warranty expiry',
                      value: AppFormatters.longDate(asset.warrantyExpiryDate!),
                    ),
                  if (asset.notes != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Notes',
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      asset.notes!,
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                  if (asset.brand == null &&
                      asset.model == null &&
                      asset.purchaseDate == null &&
                      asset.purchasePrice == null &&
                      asset.notes == null)
                    Text(
                      'No additional details added yet. Tap the menu above to edit this asset.',
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Next Maintenance Card
            _DetailCard(
              title: 'Next Maintenance',
              trailing: nextSchedule != null
                  ? StatusBadge(status: nextSchedule.status)
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (nextSchedule != null) ...[
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: colors.surfaceElevated,
                        borderRadius: AppRadius.cardCompact,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            padding: const EdgeInsets.all(AppSpacing.xs),
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: AppRadius.control,
                            ),
                            child: Image.asset(
                              AppAssets.maintenanceTools(brightness),
                              fit: BoxFit.contain,
                              excludeFromSemantics: true,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nextSchedule.title,
                                  style: AppTypography.cardTitle.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Due ${AppFormatters.longDate(nextSchedule.dueDate)}',
                                  style: AppTypography.caption.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                                Text(
                                  nextSchedule.recurrenceLabel,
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
                  ] else ...[
                    Text(
                      'No upcoming schedule yet. Add a recurring or one-time maintenance reminder.',
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  PrimaryButton(
                    label: 'Record maintenance',
                    icon: Icons.check_circle_outline_rounded,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Maintenance logging will be wired in Milestone 7–8.',
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SecondaryButton(
                    label: 'Add schedule',
                    icon: Icons.add_rounded,
                    onPressed: () => context.push(
                      AppRoutes.addScheduleForAssetPath(asset.id),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Recent Maintenance History Card
            _DetailCard(
              title: 'Recent Maintenance History',
              trailing: asset.recentLogs.isNotEmpty
                  ? AppTextButton(
                      label: 'View all',
                      onPressed: () => context.go(AppRoutes.insights),
                    )
                  : null,
              child: asset.recentLogs.isEmpty
                  ? Text(
                      'No maintenance logs recorded yet.',
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    )
                  : Column(
                      children: [
                        for (final log in asset.recentLogs) ...[
                          Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: colors.surfaceElevated,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.build_outlined,
                                  size: 16,
                                  color: colors.warmAccent,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      log.title,
                                      style: AppTypography.bodySmall.copyWith(
                                        color: colors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      AppFormatters.longDate(log.performedDate),
                                      style: AppTypography.caption.copyWith(
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                AppFormatters.idr(log.cost),
                                style: AppTypography.tabular(
                                  AppTypography.bodySmall.copyWith(
                                    color: colors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        Divider(height: 1, color: colors.divider),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total maintenance cost',
                              style: AppTypography.bodySmall.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                            Text(
                              AppFormatters.idr(asset.totalMaintenanceCost),
                              style: AppTypography.tabular(
                                AppTypography.titleSmall.copyWith(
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
        ),
      ),
    );
  }

  Future<void> _handleMenuAction(
    BuildContext context,
    AssetItem asset,
    _AssetMenuAction action,
  ) async {
    final provider = context.read<AssetsProvider>();

    switch (action) {
      case _AssetMenuAction.edit:
        context.push(AppRoutes.editAssetPath(asset.id));
      case _AssetMenuAction.toggleArchive:
        final nextArchived = !asset.isArchived;
        final confirmed = await ConfirmDialog.show(
          context,
          title: nextArchived ? 'Archive asset?' : 'Restore asset?',
          message: nextArchived
              ? 'Archiving hides "${asset.name}" from active lists while preserving its maintenance history.'
              : 'Restore "${asset.name}" to your active assets list.',
          confirmLabel: nextArchived ? 'Archive' : 'Restore',
        );
        if (!confirmed || !context.mounted) return;
        await provider.setArchived(asset.id, archived: nextArchived);
      case _AssetMenuAction.delete:
        final confirmed = await ConfirmDialog.show(
          context,
          title: 'Delete permanently?',
          message:
              'Deleting "${asset.name}" permanently removes this item and cannot be undone. Consider archiving instead.',
          confirmLabel: 'Delete',
          isDestructive: true,
        );
        if (!confirmed || !context.mounted) return;
        final deleted = await provider.deleteAsset(asset.id);
        if (deleted && context.mounted) {
          context.go(AppRoutes.assets);
        }
    }
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: double.infinity,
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.cardTitle.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _DetailKeyValueRow extends StatelessWidget {
  const _DetailKeyValueRow({
    required this.label,
    required this.value,
    this.isTabular = false,
  });

  final String label;
  final String value;
  final bool isTabular;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final valueStyle = AppTypography.bodySmall.copyWith(
      color: colors.textPrimary,
      fontWeight: FontWeight.w600,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: isTabular ? AppTypography.tabular(valueStyle) : valueStyle,
            ),
          ),
        ],
      ),
    );
  }
}
