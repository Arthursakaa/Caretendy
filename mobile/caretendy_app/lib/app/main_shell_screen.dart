import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_assets.dart';
import '../core/widgets/widgets.dart';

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
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: CaretendyBottomNav(
        selected: _currentDestination,
        onSelected: _onDestinationSelected,
      ),
    );
  }
}
