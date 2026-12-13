import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../constants/app_assets.dart';
import '../widgets/widgets.dart';
import 'theme.dart';

/// Interactive Design System & Reusable Component Gallery for Caretendy v2.0
/// ("Tactile Logbook": Warm Stone & Terracotta, Bricolage Grotesque + Onest).
class DesignSystemPreviewScreen extends StatefulWidget {
  const DesignSystemPreviewScreen({super.key});

  @override
  State<DesignSystemPreviewScreen> createState() =>
      _DesignSystemPreviewScreenState();
}

class _DesignSystemPreviewScreenState extends State<DesignSystemPreviewScreen> {
  CaretendyNavDestination _selectedDestination = CaretendyNavDestination.home;
  int _selectedFilterIndex = 0;
  int _selectedCategoryIndex = 0;
  bool _taskCompleted = false;

  final _searchController = TextEditingController();
  final _costController = TextEditingController(text: '150000');

  static const _filters = <String>['All', 'Electronics', 'Home', 'Vehicles'];
  static const _categories = <(String, IconData)>[
    ('Electronics', Icons.laptop_mac_outlined),
    ('Home', Icons.home_outlined),
    ('Vehicles', Icons.pedal_bike_outlined),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _costController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final brightness = Theme.of(context).brightness;
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Row(
          children: [
            SvgPicture.asset(
              AppAssets.brandMarkSvg(brightness),
              width: AppSpacing.xxxl,
              height: AppSpacing.xxxl,
              excludeFromSemantics: true,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Caretendy',
              style: AppTypography.title.copyWith(color: colors.textPrimary),
            ),
          ],
        ),
        actions: [
          AppPressable(
            key: const ValueKey<String>('splash-preview-button'),
            semanticLabel: 'Preview splash screen',
            borderRadius: AppRadius.full,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const _BrandedSplashPreview(),
                ),
              );
            },
            child: Center(
              child: Icon(
                Icons.auto_awesome_outlined,
                color: colors.textSecondary,
                size: 20,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: AppPressable(
              key: const ValueKey<String>('theme-toggle-button'),
              semanticLabel: brightness == Brightness.dark
                  ? 'Switch to light theme'
                  : 'Switch to dark theme',
              borderRadius: AppRadius.full,
              onPressed: () => themeProvider.toggleLightDark(brightness),
              child: Center(
                child: Icon(
                  brightness == Brightness.dark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenAll,
          children: [
            Text(
              'Tactile Logbook',
              style: AppTypography.displayMobile.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              brightness == Brightness.dark
                  ? 'Dark — Warm Espresso Obsidian & Terracotta'
                  : 'Light — Warm Alabaster & Terracotta',
              style: AppTypography.body.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Featured Tactile Highlight Card
            Container(
              padding: AppSpacing.cardPadding,
              decoration: BoxDecoration(
                color: colors.surfaceWarm,
                borderRadius: AppRadius.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'NEXT CARE ACTION',
                        style: AppTypography.caption.copyWith(
                          color: colors.warmAccent,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        ),
                      ),
                      StatusBadge(
                        status: CareStatus.dueSoon,
                        backgroundColor: colors.surface,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Clean fan and ventilation',
                    style: AppTypography.title.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'ASUS Vivobook Laptop • Due Dec 18, 2026',
                    style: AppTypography.body.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: PrimaryButton(
                          key: const ValueKey<String>('preview-primary-btn'),
                          label: 'Record care',
                          onPressed: () async {
                            await ConfirmDialog.show(
                              context,
                              title: 'Record maintenance?',
                              message: 'Mark "Clean fan and ventilation" as completed for today.',
                              confirmLabel: 'Mark done',
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: SecondaryButton(
                          key: const ValueKey<String>('preview-secondary-btn'),
                          label: 'Details',
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Filter Chips + Asset Card
            SectionHeader(
              title: 'Assets & Filters',
              trailingLabel: 'See all',
              onTrailingPressed: () {},
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: AppSpacing.minTouchTarget,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, index) => AppFilterChip(
                  label: _filters[index],
                  selected: _selectedFilterIndex == index,
                  onTap: () => setState(() => _selectedFilterIndex = index),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AssetCard(
              name: 'ASUS Vivobook Laptop',
              category: 'Electronics',
              nextCareLabel: 'Next: Clean fan • Dec 18',
              status: CareStatus.dueSoon,
              thumbnailAssetPath: AppAssets.assetLaptop(brightness),
              onTap: () {},
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Schedule List Tile
            SectionHeader(
              title: 'Schedule Tiles',
              leadingDotColor: colors.statusDueToday,
              trailingLabel: '2 tasks',
            ),
            const SizedBox(height: AppSpacing.sm),
            ScheduleListTile(
              title: 'Clean AC filter',
              assetName: 'Living Room AC',
              dueLabel: 'Due today',
              status: CareStatus.dueToday,
              isHighlighted: !_taskCompleted,
              isCompleted: _taskCompleted,
              thumbnailAssetPath: AppAssets.assetAirConditioner(brightness),
              onToggleComplete: (value) {
                setState(() => _taskCompleted = value);
              },
              onTap: () {},
            ),
            const SizedBox(height: AppSpacing.sm),
            ScheduleListTile(
              title: 'Check tire pressure & chain',
              assetName: 'Polygon Road Bike',
              dueLabel: 'Overdue by 2 days',
              status: CareStatus.overdue,
              thumbnailAssetPath: AppAssets.assetBicycle(brightness),
              onTap: () {},
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Category Selector Grid
            const SectionHeader(title: 'Category Selector'),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: List.generate(_categories.length, (index) {
                final (label, icon) = _categories[index];
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index < _categories.length - 1 ? AppSpacing.sm : 0,
                    ),
                    child: CategoryTile(
                      label: label,
                      icon: icon,
                      selected: _selectedCategoryIndex == index,
                      onTap: () {
                        setState(() => _selectedCategoryIndex = index);
                      },
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Form Inputs
            _SectionBlock(
              title: 'Form Inputs',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SearchField(
                    controller: _searchController,
                    hintText: 'Search assets or schedules',
                    onClear: () => setState(() {}),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  MoneyInputField(
                    label: 'Maintenance cost',
                    controller: _costController,
                    helperText: 'Logged in IDR with tabular numerals.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Semantic Statuses
            const _SectionBlock(
              title: 'Semantic Statuses',
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  StatusBadge(status: CareStatus.overdue),
                  StatusBadge(status: CareStatus.dueToday),
                  StatusBadge(status: CareStatus.dueSoon),
                  StatusBadge(status: CareStatus.upcoming),
                  StatusBadge(status: CareStatus.completed),
                  StatusBadge(status: CareStatus.inactive),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Empty State Preview
            _SectionBlock(
              title: 'Empty State',
              child: EmptyState(
                title: 'No assets yet',
                message: 'Add your first personal asset to start tracking care schedules.',
                actionLabel: 'Add asset',
                onAction: () {},
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CaretendyBottomNav(
        selected: _selectedDestination,
        onSelected: (destination) {
          setState(() => _selectedDestination = destination);
        },
      ),
    );
  }
}

class _BrandedSplashPreview extends StatelessWidget {
  const _BrandedSplashPreview();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final brightness = Theme.of(context).brightness;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Splash Preview',
          style: AppTypography.cardTitle.copyWith(color: colors.textSecondary),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: AppSpacing.screenAll,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  AppAssets.brandMarkSvg(brightness),
                  width: 88,
                  height: 88,
                  semanticsLabel: 'Caretendy logo',
                ),
                const SizedBox(height: AppSpacing.xxl),
                Text(
                  'Caretendy',
                  style: AppTypography.display.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Keep What Matters in Good Shape.',
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionBlock extends StatelessWidget {
  const _SectionBlock({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.cardTitle.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          width: double.infinity,
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadius.card,
            border: Border.all(color: colors.border),
          ),
          child: child,
        ),
      ],
    );
  }
}
