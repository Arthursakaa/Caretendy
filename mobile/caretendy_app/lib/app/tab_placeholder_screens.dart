import 'package:material_ui/material_ui.dart';

import '../core/theme/theme.dart';
import '../core/widgets/widgets.dart';

/// Insights/History tab shell ready for Milestone 8 Care History.
class InsightsTabShellScreen extends StatelessWidget {
  const InsightsTabShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Text(
          'Insights',
          style: AppTypography.title.copyWith(color: colors.textPrimary),
        ),
      ),
      body: const SafeArea(
        child: EmptyState(
          title: 'No care history recorded yet',
          message: 'Completed maintenance logs and monthly care spending will appear here.',
          icon: Icons.insights_outlined,
        ),
      ),
    );
  }
}
