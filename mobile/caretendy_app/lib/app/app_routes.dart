/// Declarative route paths for Caretendy's GoRouter navigation tree.
abstract final class AppRoutes {
  // Unauthenticated
  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String signIn = '/sign-in';
  static const String register = '/register';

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

  // Utility / QA
  static const String designSystem = '/design-system';
}
