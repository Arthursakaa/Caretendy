/// Centralized runtime configuration for Caretendy Android.
///
/// Override at build/run time via `--dart-define`:
/// - `--dart-define=API_BASE_URL=http://10.0.2.2:5009`
/// - `--dart-define=USE_MOCK_DATA=true`
abstract final class AppConfig {
  /// Default targets the local ASP.NET Core dev server (`launchSettings.json`
  /// port `5009`) via Android Emulator's host loopback (`10.0.2.2`).
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5009',
  );

  /// When `true`, uses local in-memory mock repositories instead of live HTTP.
  static const bool useMockData = bool.fromEnvironment(
    'USE_MOCK_DATA',
    defaultValue: false,
  );
}
