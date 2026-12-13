import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../constants/app_assets.dart';
import '../widgets/app_pressable.dart';
import '../widgets/caretendy_nav_icon.dart';
import 'theme.dart';

/// Design system verification surface for reviewing Caretendy's Light
/// (Slate & Porcelain) and Dark (Warm Slate) tokens, typography, status roles,
/// and custom vector SVG navigation icons before feature screen milestones.
class DesignSystemPreviewScreen extends StatefulWidget {
  const DesignSystemPreviewScreen({super.key});

  @override
  State<DesignSystemPreviewScreen> createState() =>
      _DesignSystemPreviewScreenState();
}

class _DesignSystemPreviewScreenState extends State<DesignSystemPreviewScreen> {
  CaretendyNavDestination _selectedDestination = CaretendyNavDestination.home;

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
            ClipRRect(
              borderRadius: AppRadius.control,
              child: Image.asset(
                AppAssets.appIconMaster,
                width: AppSpacing.xxxl,
                height: AppSpacing.xxxl,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Text(
              'Caretendy',
              style: AppTypography.title.copyWith(color: colors.textPrimary),
            ),
          ],
        ),
        actions: [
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
              'Design System',
              style: AppTypography.displayMobile.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              brightness == Brightness.dark
                  ? 'Dark Theme — Warm Slate'
                  : 'Light Theme — Slate & Porcelain',
              style: AppTypography.body.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xxl),
            _SectionCard(
              title: 'Surface Hierarchy',
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _TokenSwatch(label: 'Background', color: colors.background),
                  _TokenSwatch(label: 'Surface', color: colors.surface),
                  _TokenSwatch(
                    label: 'Elevated',
                    color: colors.surfaceElevated,
                  ),
                  _TokenSwatch(label: 'High', color: colors.surfaceHigh),
                  _TokenSwatch(label: 'Warm', color: colors.surfaceWarm),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _SectionCard(
              title: 'Typography & Tabular Numerals',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Keep What Matters in Good Shape.',
                    style: AppTypography.cardTitle.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Inter typeface with tabular figures for costs and dates.',
                    style: AppTypography.body.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total maintenance cost',
                        style: AppTypography.body.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      Text(
                        'Rp150,000',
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
            const SizedBox(height: AppSpacing.lg),
            _SectionCard(
              title: 'Semantic Status Badges',
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _StatusPill(
                    label: 'Overdue',
                    foreground: colors.statusOverdue,
                    background: colors.statusOverdueContainer,
                  ),
                  _StatusPill(
                    label: 'Due today',
                    foreground: colors.statusDueToday,
                    background: colors.statusDueTodayContainer,
                  ),
                  _StatusPill(
                    label: 'Due soon',
                    foreground: colors.statusDueSoon,
                    background: colors.statusDueSoonContainer,
                  ),
                  _StatusPill(
                    label: 'Upcoming',
                    foreground: colors.statusUpcoming,
                    background: colors.statusUpcomingContainer,
                  ),
                  _StatusPill(
                    label: 'Completed',
                    foreground: colors.statusCompleted,
                    background: colors.statusCompletedContainer,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _PreviewBottomNav(
        selected: _selectedDestination,
        onSelected: (destination) {
          setState(() => _selectedDestination = destination);
        },
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.cardTitle.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _TokenSwatch extends StatelessWidget {
  const _TokenSwatch({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppSpacing.space48,
          height: AppSpacing.space40,
          decoration: BoxDecoration(
            color: color,
            borderRadius: AppRadius.control,
            border: Border.all(color: colors.border),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          style: AppTypography.caption.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.foreground,
    required this.background,
  });

  final String label;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.control,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: foreground,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(label, style: AppTypography.label.copyWith(color: foreground)),
        ],
      ),
    );
  }
}

class _PreviewBottomNav extends StatelessWidget {
  const _PreviewBottomNav({required this.selected, required this.onSelected});

  final CaretendyNavDestination selected;
  final ValueChanged<CaretendyNavDestination> onSelected;

  static const _labels = <CaretendyNavDestination, String>{
    CaretendyNavDestination.home: 'Home',
    CaretendyNavDestination.assets: 'Assets',
    CaretendyNavDestination.schedule: 'Schedule',
    CaretendyNavDestination.insights: 'Insights',
    CaretendyNavDestination.profile: 'Profile',
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.navBackground,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: CaretendyNavDestination.values.map((destination) {
              final isSelected = destination == selected;
              final label = _labels[destination]!;
              return Expanded(
                child: AppPressable(
                  key: ValueKey<String>('nav-${destination.name}'),
                  isSelected: isSelected,
                  borderRadius: AppRadius.cardCompact,
                  onPressed: () => onSelected(destination),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colors.navActiveIndicator
                          : Colors.transparent,
                      borderRadius: AppRadius.cardCompact,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CaretendyNavIcon(
                          destination: destination,
                          isActive: isSelected,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: isSelected
                                ? colors.navActiveLabel
                                : colors.navInactiveLabel,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
