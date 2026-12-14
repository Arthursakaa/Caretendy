import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/asset_category.dart';
import '../assets_provider.dart';

/// Caretendy Assets list screen with live search, category filters, and archive
/// visibility toggle (`assets.png` & `UX_FLOW.md` §5).
class AssetsListScreen extends StatefulWidget {
  const AssetsListScreen({super.key});

  @override
  State<AssetsListScreen> createState() => _AssetsListScreenState();
}

class _AssetsListScreenState extends State<AssetsListScreen> {
  final _searchController = TextEditingController();
  bool _isGridView = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AssetsProvider>().loadAssets();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final brightness = Theme.of(context).brightness;
    final provider = context.watch<AssetsProvider>();
    final items = provider.filteredAssets;
    final activeCount = provider.activeAssetCount;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header row: Assets + count + archive toggle + Add asset CTA
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Assets',
                              style: AppTypography.displayMobile.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$activeCount personal ${activeCount == 1 ? 'item' : 'items'}',
                              style: AppTypography.bodySmall.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppPressable(
                        key: const ValueKey<String>('assets-layout-toggle'),
                        semanticLabel: _isGridView
                            ? 'Switch to list view'
                            : 'Switch to grid view',
                        borderRadius: AppRadius.full,
                        onPressed: () =>
                            setState(() => _isGridView = !_isGridView),
                        child: Center(
                          child: Icon(
                            _isGridView
                                ? LucideIcons.list
                                : LucideIcons.layoutGrid,
                            size: 20,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      if (provider.archivedAssets.isNotEmpty) ...[
                        AppPressable(
                          key: const ValueKey<String>('assets-archive-toggle'),
                          semanticLabel: provider.showArchived
                              ? 'Hide archived assets'
                              : 'Show archived assets',
                          isSelected: provider.showArchived,
                          borderRadius: AppRadius.full,
                          onPressed: () =>
                              provider.setShowArchived(!provider.showArchived),
                          child: Center(
                            child: Icon(
                              provider.showArchived
                                  ? Icons.archive_rounded
                                  : Icons.archive_outlined,
                              color: provider.showArchived
                                  ? colors.warmAccent
                                  : colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(width: AppSpacing.xs),
                      PrimaryButton(
                        key: const ValueKey<String>('assets-add-btn'),
                        label: 'Add asset',
                        icon: Icons.add_rounded,
                        expand: false,
                        onPressed: () => context.push(AppRoutes.addAsset),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Search field
                  SearchField(
                    key: const ValueKey<String>('assets-search-field'),
                    controller: _searchController,
                    hintText: 'Search assets...',
                    onChanged: provider.setSearchQuery,
                    onClear: () => provider.setSearchQuery(''),
                  ),
                ],
              ),
            ),

            // Category filter chips
            SizedBox(
              height: AppSpacing.minTouchTarget,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                children: [
                  AppFilterChip(
                    label: 'All',
                    selected: provider.selectedCategory == null,
                    onTap: () => provider.setSelectedCategory(null),
                  ),
                  for (final category in AssetCategory.values) ...[
                    const SizedBox(width: AppSpacing.sm),
                    AppFilterChip(
                      label: category.label,
                      selected: provider.selectedCategory == category,
                      onTap: () => provider.setSelectedCategory(category),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Asset list body
            Expanded(
              child: _buildListBody(context, provider, items, brightness),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListBody(
    BuildContext context,
    AssetsProvider provider,
    List items,
    Brightness brightness,
  ) {
    final colors = context.colors;

    if (provider.isLoading && !provider.hasLoaded) {
      return const CardListSkeleton(itemCount: 5);
    }

    if (provider.errorMessage != null && !provider.hasLoaded) {
      return ErrorState(
        title: 'Unable to load assets',
        message: provider.errorMessage!,
        onRetry: () => provider.loadAssets(force: true),
      );
    }

    if (items.isEmpty) {
      final hasFilter =
          provider.searchQuery.trim().isNotEmpty ||
          provider.selectedCategory != null;
      return EmptyState(
        title: hasFilter ? 'No matching assets' : 'No assets yet',
        message: hasFilter
            ? 'Try clearing your search or choosing another category.'
            : 'Add your first personal item to track warranties and care schedules.',
        actionLabel: hasFilter ? 'Reset filters' : 'Add your first asset',
        onAction: hasFilter
            ? () {
                _searchController.clear();
                provider.setSearchQuery('');
                provider.setSelectedCategory(null);
              }
            : () => context.push(AppRoutes.addAsset),
      );
    }

    return RefreshIndicator(
      color: colors.warmAccent,
      onRefresh: () => provider.loadAssets(force: true),
      child: _isGridView
          ? GridView.builder(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                112,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                childAspectRatio: 0.84,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final asset = items[index];
                final next = asset.nextSchedule;
                final nextLabel = asset.isArchived
                    ? 'Archived'
                    : next != null
                    ? 'Due ${AppFormatters.shortDate(next.dueDate)}'
                    : 'No schedule set';

                final card = AssetGridCard(
                  key: ValueKey<String>('asset-card-${asset.id}'),
                  name: asset.name,
                  category: asset.category.label,
                  nextCareLabel: nextLabel,
                  status: asset.effectiveStatus,
                  thumbnailAssetPath: asset.illustrationPath(brightness),
                  fallbackIcon: asset.category.icon,
                  heroTag: 'asset-hero-${asset.id}',
                  onTap: () =>
                      context.push(AppRoutes.assetDetailPath(asset.id)),
                );
                if (MediaQuery.disableAnimationsOf(context)) return card;
                return card
                    .animate()
                    .fadeIn(
                      duration: AppMotion.fast,
                      delay: Duration(milliseconds: (index * 35).clamp(0, 180)),
                    )
                    .slideY(begin: 0.04, end: 0, duration: AppMotion.fast);
              },
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                112,
              ),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final asset = items[index];
                final next = asset.nextSchedule;
                final nextLabel = asset.isArchived
                    ? 'Archived'
                    : next != null
                    ? 'Next: ${next.title} • ${AppFormatters.shortDate(next.dueDate)}'
                    : 'No schedule set';

                final card = AssetCard(
                  key: ValueKey<String>('asset-card-${asset.id}'),
                  name: asset.name,
                  category: asset.category.label,
                  nextCareLabel: nextLabel,
                  status: asset.effectiveStatus,
                  thumbnailAssetPath: asset.illustrationPath(brightness),
                  fallbackIcon: asset.category.icon,
                  heroTag: 'asset-hero-${asset.id}',
                  onTap: () =>
                      context.push(AppRoutes.assetDetailPath(asset.id)),
                );
                if (MediaQuery.disableAnimationsOf(context)) return card;
                return card
                    .animate()
                    .fadeIn(
                      duration: AppMotion.fast,
                      delay: Duration(milliseconds: (index * 35).clamp(0, 180)),
                    )
                    .slideY(begin: 0.04, end: 0, duration: AppMotion.fast);
              },
            ),
    );
  }
}
