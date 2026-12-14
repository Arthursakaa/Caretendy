import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/network/api_client.dart';
import '../core/preferences/preferences_provider.dart';
import '../core/storage/token_storage.dart';
import '../core/theme/theme.dart';
import '../features/assets/data/asset_repository.dart';
import '../features/assets/data/http_asset_repository.dart';
import '../features/assets/presentation/assets_provider.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/data/http_auth_repository.dart';
import '../features/auth/presentation/auth_provider.dart';
import '../features/history/data/http_maintenance_log_repository.dart';
import '../features/history/data/maintenance_log_repository.dart';
import '../features/history/presentation/history_provider.dart';
import '../features/schedules/data/http_schedule_repository.dart';
import '../features/schedules/data/schedule_repository.dart';
import '../features/schedules/presentation/schedules_provider.dart';
import 'app_config.dart';
import 'app_routes.dart';
import 'router.dart';

/// Root widget for the Caretendy Android application.
class CaretendyApp extends StatefulWidget {
  const CaretendyApp({
    super.key,
    this.initialThemeMode = ThemeMode.system,
    this.authRepository,
    this.assetRepository,
    this.scheduleRepository,
    this.historyRepository,
    this.useMockData = AppConfig.useMockData,
    this.apiBaseUrl = AppConfig.apiBaseUrl,
    this.initialLocation = AppRoutes.splash,
    this.home,
  });

  final ThemeMode initialThemeMode;
  final AuthRepository? authRepository;
  final AssetRepository? assetRepository;
  final ScheduleRepository? scheduleRepository;
  final MaintenanceLogRepository? historyRepository;
  final bool useMockData;
  final String apiBaseUrl;
  final String initialLocation;

  /// Optional override used by isolated widget tests (e.g. Design System preview).
  final Widget? home;

  @override
  State<CaretendyApp> createState() => _CaretendyAppState();
}

class _CaretendyAppState extends State<CaretendyApp> {
  late final TokenStorage _tokenStorage;
  late final ApiClient _apiClient;
  late final ThemeProvider _themeProvider;
  late final PreferencesProvider _preferencesProvider;
  late final AuthProvider _authProvider;
  late final AssetsProvider _assetsProvider;
  late final SchedulesProvider _schedulesProvider;
  late final HistoryProvider _historyProvider;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _tokenStorage = SecureTokenStorage();
    _apiClient = ApiClient(
      baseUrl: widget.apiBaseUrl,
      tokenStorage: _tokenStorage,
    );

    _themeProvider = ThemeProvider(initialMode: widget.initialThemeMode);
    _preferencesProvider = PreferencesProvider()..load();
    _authProvider = AuthProvider(
      repository:
          widget.authRepository ??
          (widget.useMockData
              ? MockAuthRepository()
              : HttpAuthRepository(
                  apiClient: _apiClient,
                  tokenStorage: _tokenStorage,
                )),
    );

    _apiClient.onSessionExpired = () {
      _authProvider.signOut();
    };

    _assetsProvider = AssetsProvider(
      repository:
          widget.assetRepository ??
          (widget.useMockData
              ? MockAssetRepository()
              : HttpAssetRepository(apiClient: _apiClient)),
    );
    _schedulesProvider = SchedulesProvider(
      repository:
          widget.scheduleRepository ??
          (widget.useMockData
              ? MockScheduleRepository()
              : HttpScheduleRepository(apiClient: _apiClient)),
    );
    _historyProvider = HistoryProvider(
      repository:
          widget.historyRepository ??
          (widget.useMockData
              ? MockMaintenanceLogRepository()
              : HttpMaintenanceLogRepository(apiClient: _apiClient)),
    );
    _router = createAppRouter(
      _authProvider,
      initialLocation: widget.initialLocation,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _historyProvider.dispose();
    _schedulesProvider.dispose();
    _assetsProvider.dispose();
    _authProvider.dispose();
    _preferencesProvider.dispose();
    _themeProvider.dispose();
    _apiClient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>.value(value: _themeProvider),
        ChangeNotifierProvider<PreferencesProvider>.value(
          value: _preferencesProvider,
        ),
        ChangeNotifierProvider<AuthProvider>.value(value: _authProvider),
        ChangeNotifierProvider<AssetsProvider>.value(value: _assetsProvider),
        ChangeNotifierProvider<SchedulesProvider>.value(
          value: _schedulesProvider,
        ),
        ChangeNotifierProvider<HistoryProvider>.value(value: _historyProvider),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          if (widget.home != null) {
            return MaterialApp(
              title: 'Caretendy',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeProvider.themeMode,
              home: widget.home,
            );
          }

          return MaterialApp.router(
            title: 'Caretendy',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeProvider.themeMode,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
