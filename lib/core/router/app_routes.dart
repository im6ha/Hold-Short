/// Route locations. Bottom-navigation tabs are shell branches; everything
/// else (briefing, replay, settings, pro) is pushed above the shell.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String incidents = '/incidents';
  static const String academy = '/academy';
  static const String logbook = '/logbook';
  static const String settings = '/settings';
  static const String pro = '/pro';
  static const String adminDashboard = '/admin';
  static const String adminIncidents = '/admin/incidents';

  static const String incidentPattern = '/incident/:id';
  static const String replayPattern = '/replay/:id';

  static String incident(String id) => '/incident/$id';

  static String replay(String id, {bool resume = false}) {
    return resume ? '/replay/$id?resume=true' : '/replay/$id';
  }
}
