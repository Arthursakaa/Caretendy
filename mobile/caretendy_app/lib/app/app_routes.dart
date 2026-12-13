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

  // Utility / QA
  static const String designSystem = '/design-system';
}
