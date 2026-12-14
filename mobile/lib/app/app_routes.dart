/// Declarative route paths for Caretendy's GoRouter navigation tree.
abstract final class AppRoutes {
  // Unauthenticated
  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String signIn = '/sign-in';
  static const String register = '/register';
  static const String guide = '/guide';

  // Authenticated 5-tab MVP shell
  static const String home = '/home';
  static const String assets = '/assets';
  static const String schedule = '/schedule';
  static const String insights = '/insights';
  static const String profile = '/profile';

  // Asset detail & CRUD routes (outside bottom nav shell)
  static const String addAsset = '/assets/new';
  static const String assetDetail = '/assets/:id';
  static const String editAsset = '/assets/:id/edit';

  static String assetDetailPath(String id) => '/assets/$id';
  static String editAssetPath(String id) => '/assets/$id/edit';

  // Schedule detail, CRUD & completion routes (outside bottom nav shell)
  static const String addSchedule = '/schedules/new';
  static const String scheduleDetail = '/schedules/:id';
  static const String editSchedule = '/schedules/:id/edit';
  static const String completeSchedule = '/schedules/:id/complete';

  static String addScheduleForAssetPath(String assetId) =>
      '/schedules/new?assetId=$assetId';
  static String scheduleDetailPath(String id) => '/schedules/$id';
  static String editSchedulePath(String id) => '/schedules/$id/edit';
  static String completeSchedulePath(String id) => '/schedules/$id/complete';

  // History / Maintenance Log routes (outside bottom nav shell)
  static const String addLog = '/history/new';
  static const String logDetail = '/history/:id';
  static const String editLog = '/history/:id/edit';

  static String addLogForAssetPath(String assetId) =>
      '/history/new?assetId=$assetId';
  static String logDetailPath(String id) => '/history/$id';
  static String editLogPath(String id) => '/history/$id/edit';

  // Utility / QA
  static const String designSystem = '/design-system';
}
