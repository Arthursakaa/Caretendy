import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/maintenance_log.dart';
import '../history_provider.dart';

enum _LogMenuAction { edit, delete }

/// Maintenance Log Detail screen (`UX_FLOW.md` §7).
class MaintenanceLogDetailScreen extends StatelessWidget {
  const MaintenanceLogDetailScreen({super.key, required this.logId});

  final String logId;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final provider = context.watch<HistoryProvider>();
    final log = provider.findById(logId);

    if (log == null) {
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
            'Care Log Detail',
            style: AppTypography.title.copyWith(color: colors.textPrimary),
          ),
        ),
        body: EmptyState(
          title: 'Log not found',
          message: 'This maintenance record may have been deleted.',
          icon: Icons.receipt_long_outlined,
          actionLabel: 'Back to Insights',
          onAction: () => context.go(AppRoutes.insights),
        ),
      );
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
        title: Text(
          'Care Log Detail',
          style: AppTypography.title.copyWith(color: colors.textPrimary),
        ),
        actions: [
          PopupMenuButton<_LogMenuAction>(
            key: const ValueKey<String>('log-detail-overflow'),
            tooltip: 'More options',
            icon: Icon(Icons.more_vert_rounded, color: colors.textPrimary),
            color: colors.surface,
            onSelected: (action) => _handleMenuAction(context, log, action),
            itemBuilder: (_) => [
              const PopupMenuItem<_LogMenuAction>(
                value: _LogMenuAction.edit,
                child: Text('Edit log'),
              ),
              PopupMenuItem<_LogMenuAction>(
                value: _LogMenuAction.delete,
                child: Text(
                  'Delete log',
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
            // Hero Summary Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: colors.surfaceWarm,
                borderRadius: AppRadius.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatusBadge(
                    status: CareStatus.completed,
                    backgroundColor: colors.surface,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    log.title,
                    style: AppTypography.title.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    log.assetName,
                    style: AppTypography.body.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    log.cost != null && log.cost! > 0
                        ? AppFormatters.idr(log.cost!)
                        : 'No recorded cost',
                    style: AppTypography.tabular(
                      AppTypography.title.copyWith(color: colors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Record Details Card
            Container(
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
                  Text(
                    'Record Details',
                    style: AppTypography.cardTitle.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _LogDetailRow(
                    label: 'Performed date',
                    value: AppFormatters.longDate(log.performedDate),
                  ),
                  _LogDetailRow(
                    label: 'Source',
                    value: log.isLinkedToSchedule
                        ? 'Completed schedule'
                        : 'Manual record',
                  ),
                  if (log.providerName != null)
                    _LogDetailRow(
                      label: 'Service provider',
                      value: log.providerName!,
                    ),
                  if (log.notes != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Notes',
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      log.notes!,
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            SecondaryButton(
              label: 'View linked asset',
              icon: Icons.inventory_2_outlined,
              onPressed: () =>
                  context.push(AppRoutes.assetDetailPath(log.assetId)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleMenuAction(
    BuildContext context,
    MaintenanceLog log,
    _LogMenuAction action,
  ) async {
    final provider = context.read<HistoryProvider>();
    switch (action) {
      case _LogMenuAction.edit:
        context.push(AppRoutes.editLogPath(log.id));
      case _LogMenuAction.delete:
        final confirmed = await ConfirmDialog.show(
          context,
          title: 'Delete maintenance log?',
          message:
              'Deleting "${log.title}" permanently removes this record from your care history and spending totals.',
          confirmLabel: 'Delete',
          isDestructive: true,
        );
        if (!confirmed || !context.mounted) return;
        final deleted = await provider.deleteLog(log.id);
        if (deleted && context.mounted) {
          context.go(AppRoutes.insights);
        }
    }
  }
}

class _LogDetailRow extends StatelessWidget {
  const _LogDetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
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
              style: AppTypography.bodySmall.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
