import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_assets.dart';
import '../core/widgets/widgets.dart';
import '../features/schedules/presentation/schedules_provider.dart';

/// Persistent five-tab MVP application shell backed by [StatefulNavigationShell].
class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  CaretendyNavDestination get _currentDestination =>
      CaretendyNavDestination.values[navigationShell.currentIndex];

  void _onDestinationSelected(CaretendyNavDestination destination) {
    final targetIndex = CaretendyNavDestination.values.indexOf(destination);
    navigationShell.goBranch(
      targetIndex,
      initialLocation: targetIndex == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final schedulesProvider = context.watch<SchedulesProvider>();
    final urgentCount =
        schedulesProvider.overdueSchedules.length +
        schedulesProvider.todaySchedules.length;

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: CaretendyBottomNav(
        selected: _currentDestination,
        onSelected: _onDestinationSelected,
        scheduleBadgeCount: urgentCount,
      ),
    );
  }
}
