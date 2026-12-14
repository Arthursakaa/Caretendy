import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../assets/domain/asset_item.dart';
import '../../domain/maintenance_log.dart';
import '../history_provider.dart';

/// Caretendy Insights & Maintenance History tab (`UX_FLOW.md` §7).
class InsightsHistoryScreen extends StatefulWidget {
  const InsightsHistoryScreen({super.key});

  @override
  State<InsightsHistoryScreen> createState() => _InsightsHistoryScreenState();
}

class _InsightsHistoryScreenState extends State<InsightsHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<HistoryProvider>().loadLogs();
    });
  }

  String? _resolveThumb(
    AssetIllustrationType illustration,
    Brightness brightness,
  ) {
    return switch (illustration) {
      AssetIllustrationType.laptop => AppAssets.assetLaptop(brightness),
      AssetIllustrationType.bicycle => AppAssets.assetBicycle(brightness),
      AssetIllustrationType.airConditioner => AppAssets.assetAirConditioner(
        brightness,
      ),
      AssetIllustrationType.camera => AppAssets.assetCamera(brightness),
      AssetIllustrationType.none => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final provider = context.watch<HistoryProvider>();

    return Scaffold(
      body: SafeArea(child: _buildBody(context, provider, brightness)),
    );
  }

  Widget _buildBody(
    BuildContext context,
    HistoryProvider provider,
    Brightness brightness,
  ) {
    final colors = context.colors;

    if (provider.isLoading && !provider.hasLoaded) {
      return const CardListSkeleton(showHeroSummary: true, itemCount: 4);
    }

    if (provider.errorMessage != null && !provider.hasLoaded) {
      return ErrorState(
        title: 'Unable to load history',
        message: provider.errorMessage!,
        onRetry: () => provider.loadLogs(force: true),
      );
    }

    final logs = provider.filteredLogs;
    final filterableAssets = provider.filterableAssets;

    return RefreshIndicator(
      color: colors.warmAccent,
      onRefresh: () => provider.loadLogs(force: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          112,
        ),
        children: [
          // Header + Log care CTA
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Insights',
                  style: AppTypography.displayMobile.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              PrimaryButton(
                key: const ValueKey<String>('history-add-log-btn'),
                label: 'Log care',
                icon: Icons.add_rounded,
                expand: false,
                onPressed: () => context.push(AppRoutes.addLog),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Spending Summary Card
          _SpendingSummaryCard(
            totalSpending: provider.totalSpending,
            currentMonthSpending: provider.currentMonthSpending,
            logCount: provider.logCount,
            isFiltered: provider.selectedAssetId != null,
          ),

          // Spending Trend Bar Chart (6M / 1Y / All)
          if (provider.totalSpending > 0) ...[
            const SizedBox(height: AppSpacing.lg),
            _MonthlySpendingChartCard(
              points: provider.spendingSeries,
              selectedRange: provider.spendingRange,
              onRangeChanged: provider.setSpendingRange,
            ),
          ],

          // Asset Spending Breakdown
          if (provider.spendingByAsset.length > 1 &&
              provider.selectedAssetId == null) ...[
            const SizedBox(height: AppSpacing.lg),
            _SpendingBreakdownCard(items: provider.spendingByAsset),
          ],

          // Asset Filter Chips
          if (filterableAssets.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: AppSpacing.minTouchTarget,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  AppFilterChip(
                    key: const ValueKey<String>('history-filter-all'),
                    label: 'All assets',
                    selected: provider.selectedAssetId == null,
                    onTap: () => provider.setSelectedAssetId(null),
                  ),
                  for (final (assetId, assetName) in filterableAssets) ...[
                    const SizedBox(width: AppSpacing.sm),
                    AppFilterChip(
                      key: ValueKey<String>('history-filter-$assetId'),
                      label: assetName,
                      selected: provider.selectedAssetId == assetId,
                      onTap: () => provider.setSelectedAssetId(assetId),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),

          // Care History List
          SectionHeader(
            title: 'Care History',
            trailingLabel:
                '${logs.length} ${logs.length == 1 ? 'log' : 'logs'}',
          ),
          const SizedBox(height: AppSpacing.md),

          if (logs.isEmpty)
            EmptyState(
              title: 'No care history yet',
              message: 'Record a completed service or complete a schedule to track your maintenance logbook.',
              icon: Icons.receipt_long_outlined,
              actionLabel: 'Log care',
              onAction: () => context.push(AppRoutes.addLog),
            )
          else
            for (var i = 0; i < logs.length; i++) ...[
              _MaintenanceLogCard(
                log: logs[i],
                thumbnailPath: _resolveThumb(logs[i].illustration, brightness),
                onTap: () => context.push(AppRoutes.logDetailPath(logs[i].id)),
              ),
              if (i < logs.length - 1) const SizedBox(height: AppSpacing.md),
            ],
        ],
      ),
    );
  }
}

class _SpendingSummaryCard extends StatelessWidget {
  const _SpendingSummaryCard({
    required this.totalSpending,
    required this.currentMonthSpending,
    required this.logCount,
    required this.isFiltered,
  });

  final int totalSpending;
  final int currentMonthSpending;
  final int logCount;
  final bool isFiltered;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: colors.surfaceWarm,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.warmAccent.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isFiltered ? 'FILTERED CARE SPENDING' : 'TOTAL CARE SPENDING',
            style: AppTypography.caption.copyWith(
              color: colors.warmAccent,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: totalSpending),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 550),
            curve: Curves.easeOutCubic,
            builder: (context, animatedTotal, _) => Text(
              AppFormatters.idr(animatedTotal),
              style: AppTypography.tabular(
                AppTypography.displayMobile.copyWith(color: colors.textPrimary),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Divider(height: 1, color: colors.border),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'This month',
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppFormatters.idr(currentMonthSpending),
                      style: AppTypography.tabular(
                        AppTypography.cardTitle.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Completed logs',
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$logCount',
                      style: AppTypography.tabular(
                        AppTypography.cardTitle.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MaintenanceLogCard extends StatelessWidget {
  const _MaintenanceLogCard({
    required this.log,
    required this.thumbnailPath,
    required this.onTap,
  });

  final MaintenanceLog log;
  final String? thumbnailPath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppPressable(
      key: ValueKey<String>('history-log-${log.id}'),
      onPressed: onTap,
      borderRadius: AppRadius.card,
      child: Container(
        padding: AppSpacing.cardPadding,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadius.card,
          border: Border.all(color: colors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                borderRadius: AppRadius.cardCompact,
              ),
              alignment: Alignment.center,
              child: thumbnailPath != null
                  ? Image.asset(
                      thumbnailPath!,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    )
                  : Icon(
                      LucideIcons.wrench,
                      size: 20,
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardTitle.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    log.assetName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppFormatters.shortDate(log.performedDate),
                    style: AppTypography.caption.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  log.cost != null && log.cost! > 0
                      ? AppFormatters.idr(log.cost!)
                      : 'No cost',
                  style: AppTypography.tabular(
                    AppTypography.labelLarge.copyWith(
                      color: log.cost != null && log.cost! > 0
                          ? colors.textPrimary
                          : colors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: colors.textDisabled,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthlySpendingChartCard extends StatelessWidget {
  const _MonthlySpendingChartCard({
    required this.points,
    required this.selectedRange,
    required this.onRangeChanged,
  });

  final List<({String label, String tooltipLabel, int total, bool isCurrent})>
  points;
  final SpendingRange selectedRange;
  final ValueChanged<SpendingRange> onRangeChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final maxVal = points.fold<int>(
      0,
      (prev, item) => item.total > prev ? item.total : prev,
    );
    final maxY = maxVal > 0 ? (maxVal * 1.25) : 100.0;
    final barWidth = points.length > 8
        ? 12.0
        : points.length <= 4
        ? 28.0
        : 22.0;

    final chartTitle = switch (selectedRange) {
      SpendingRange.sixMonths => '6-Month Spending',
      SpendingRange.oneYear => '12-Month Spending',
      SpendingRange.allTime => 'Yearly Spending',
    };

    return Semantics(
      label: '$chartTitle trend chart',
      child: Container(
        key: const ValueKey<String>('insights-spending-chart'),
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
              chartTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.cardTitle.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                borderRadius: AppRadius.control,
              ),
              child: Row(
                children: [
                  for (final range in SpendingRange.values)
                    Expanded(
                      child: AppPressable(
                        key: ValueKey<String>('insights-range-${range.name}'),
                        isSelected: selectedRange == range,
                        borderRadius: AppRadius.control,
                        onPressed: () => onRangeChanged(range),
                        child: Center(
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.sm,
                            ),
                            decoration: BoxDecoration(
                              color: selectedRange == range
                                  ? colors.surface
                                  : Colors.transparent,
                              borderRadius: AppRadius.control,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              range.shortLabel,
                              style: AppTypography.caption.copyWith(
                                color: selectedRange == range
                                    ? colors.warmAccent
                                    : colors.textSecondary,
                                fontWeight: selectedRange == range
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 148,
              child: RepaintBoundary(
                child: BarChart(
                  BarChartData(
                    maxY: maxY,
                    minY: 0,
                    alignment: BarChartAlignment.spaceAround,
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: maxY / 3,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: colors.divider,
                        strokeWidth: 1,
                        dashArray: [4, 4],
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 24,
                          getTitlesWidget: (value, meta) {
                            final idx = value.toInt();
                            if (idx < 0 || idx >= points.length) {
                              return const SizedBox.shrink();
                            }
                            final item = points[idx];
                            return Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.xs,
                              ),
                              child: Text(
                                item.label,
                                style: AppTypography.caption.copyWith(
                                  color: item.isCurrent
                                      ? colors.warmAccent
                                      : colors.textSecondary,
                                  fontWeight: item.isCurrent
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (_) => colors.brandPrimary,
                        tooltipBorderRadius: AppRadius.control,
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          final item = points[group.x];
                          return BarTooltipItem(
                            '${item.tooltipLabel}\n${AppFormatters.idr(item.total)}',
                            AppTypography.tabular(
                              AppTypography.caption.copyWith(
                                color: colors.onActionPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    barGroups: List.generate(points.length, (i) {
                      final item = points[i];
                      return BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: item.total.toDouble(),
                            width: barWidth,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(6),
                            ),
                            color: item.isCurrent
                                ? colors.warmAccent
                                : colors.warmAccent.withValues(alpha: 0.32),
                          ),
                        ],
                      );
                    }),
                  ),
                  duration: AppMotion.effective(context, AppMotion.normal),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpendingBreakdownCard extends StatelessWidget {
  const _SpendingBreakdownCard({required this.items});

  final List<({String assetName, int total, double ratio})> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      key: const ValueKey<String>('insights-spending-breakdown'),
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
            'Top Assets by Care Cost',
            style: AppTypography.cardTitle.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < items.length; i++) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    items[i].assetName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '${AppFormatters.idr(items[i].total)} (${(items[i].ratio * 100).round()}%)',
                  style: AppTypography.tabular(
                    AppTypography.caption.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            ClipRRect(
              borderRadius: AppRadius.full,
              child: LinearProgressIndicator(
                value: items[i].ratio.clamp(0.04, 1.0),
                minHeight: 7,
                backgroundColor: colors.surfaceElevated,
                valueColor: AlwaysStoppedAnimation<Color>(
                  i == 0
                      ? colors.warmAccent
                      : colors.warmAccent.withValues(alpha: 0.45),
                ),
              ),
            ),
            if (i < items.length - 1) const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}
