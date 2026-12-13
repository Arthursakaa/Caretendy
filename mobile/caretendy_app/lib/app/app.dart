import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme/theme.dart';
import '../core/theme/design_system_preview.dart';

/// Root widget for the Caretendy Android application.
class CaretendyApp extends StatelessWidget {
  const CaretendyApp({
    super.key,
    this.initialThemeMode = ThemeMode.system,
    this.home,
  });

  final ThemeMode initialThemeMode;
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ThemeProvider>(
      create: (_) => ThemeProvider(initialMode: initialThemeMode),
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'Caretendy',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeProvider.themeMode,
            home: home ?? const DesignSystemPreviewScreen(),
          );
        },
      ),
    );
  }
}
