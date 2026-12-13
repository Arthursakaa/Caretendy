/// Centralized runtime configuration for Caretendy Android.
///
/// Override at build/run time via `--dart-define`:
/// - `--dart-define=API_BASE_URL=http://10.0.2.2:5009` (local dev server)
/// - `--dart-define=USE_MOCK_DATA=true` (offline mock mode)
abstract final class AppConfig {
  /// Default targets the live Caretendy API hosted on SnapDeploy (backed by
  /// Supabase PostgreSQL).
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://caretendy-d11c5.containers.snapdeploy.app',
  );

  /// When `true`, uses local in-memory mock repositories instead of live HTTP.
  static const bool useMockData = bool.fromEnvironment(
    'USE_MOCK_DATA',
    defaultValue: false,
  );
}
