import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hold_short/core/router/app_routes.dart';
import 'package:hold_short/core/services/feedback_service.dart';
import 'package:hold_short/core/widgets/locale_rebuilder.dart';
import 'package:hold_short/features/academy/data/lesson_repository.dart';
import 'package:hold_short/features/academy/logic/academy_cubit.dart';
import 'package:hold_short/features/academy/presentation/screens/academy_screen.dart';
import 'package:hold_short/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:hold_short/features/admin/presentation/screens/admin_incidents_screen.dart';
import 'package:hold_short/features/auth/data/auth_repository.dart';
import 'package:hold_short/features/auth/logic/auth_cubit.dart';
import 'package:hold_short/features/auth/logic/google_sign_in_cubit.dart';
import 'package:hold_short/features/auth/logic/login_cubit.dart';
import 'package:hold_short/features/auth/logic/register_cubit.dart';
import 'package:hold_short/features/auth/presentation/screens/login_screen.dart';
import 'package:hold_short/features/auth/presentation/screens/register_screen.dart';
import 'package:hold_short/features/auth/presentation/screens/splash_screen.dart';
import 'package:hold_short/features/home/logic/home_cubit.dart';
import 'package:hold_short/features/home/presentation/screens/home_screen.dart';
import 'package:hold_short/features/incidents/data/incident_repository.dart';
import 'package:hold_short/features/incidents/logic/briefing_cubit.dart';
import 'package:hold_short/features/incidents/logic/incident_library_cubit.dart';
import 'package:hold_short/features/incidents/presentation/screens/incident_library_screen.dart';
import 'package:hold_short/features/incidents/presentation/screens/scenario_briefing_screen.dart';
import 'package:hold_short/features/logbook/data/logbook_repository.dart';
import 'package:hold_short/features/logbook/logic/logbook_cubit.dart';
import 'package:hold_short/features/logbook/presentation/screens/logbook_screen.dart';
import 'package:hold_short/features/onboarding/logic/onboarding_cubit.dart';
import 'package:hold_short/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:hold_short/features/pro/data/billing_repository.dart';
import 'package:hold_short/features/pro/logic/pro_cubit.dart';
import 'package:hold_short/features/pro/presentation/screens/pro_screen.dart';
import 'package:hold_short/features/replay/logic/replay_cubit.dart';
import 'package:hold_short/features/replay/presentation/screens/replay_screen.dart';
import 'package:hold_short/features/settings/data/settings_repository.dart';
import 'package:hold_short/features/settings/presentation/screens/settings_screen.dart';
import 'package:hold_short/features/shell/presentation/screens/main_shell_screen.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// Builds the app's [GoRouter] (screen flow from the specification, plus the
/// authentication guard).
class AppRouter {
  AppRouter._();

  /// [refreshListenable] must notify whenever the auth state changes so the
  /// guard below is evaluated again (sign-in, sign-out, session restored).
  static GoRouter create({
    required AuthCubit authCubit,
    required SettingsRepository settings,
    required IncidentRepository incidents,
    required BillingRepository billing,
    required Listenable refreshListenable,
    NavigatorObserver Function()? analyticsObserverFactory,
  }) {
    final rootObservers = analyticsObserverFactory == null
        ? const <NavigatorObserver>[]
        : <NavigatorObserver>[analyticsObserverFactory()];
    List<NavigatorObserver>? branchObservers() => analyticsObserverFactory == null
        ? null
        : <NavigatorObserver>[analyticsObserverFactory()];
    return GoRouter(
      initialLocation: AppRoutes.splash,
      refreshListenable: refreshListenable,
      observers: rootObservers,
      redirect: (context, state) async {
        final location = state.matchedLocation;
        final status = authCubit.state.status;

        // 1. Still checking for a saved session.
        if (status == AuthStatus.unknown) {
          return location == AppRoutes.splash ? null : AppRoutes.splash;
        }
        // 2. First launch: onboarding comes first.
        if (!settings.isOnboardingComplete) {
          return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
        }
        // 3. Signed out: only login / registration are reachable.
        final onAuthPage = location == AppRoutes.login || location == AppRoutes.register;
        if (status == AuthStatus.unauthenticated) {
          return onAuthPage ? null : AppRoutes.login;
        }
        // 4. Signed in: admins use only the two admin screens.
        final user = authCubit.state.user;
        final isAdmin = user?.isAdmin == true;
        if (isAdmin) {
          if (location == AppRoutes.adminDashboard || location == AppRoutes.adminIncidents) return null;
          return AppRoutes.adminDashboard;
        }
        if (location == AppRoutes.adminDashboard || location == AppRoutes.adminIncidents) {
          return AppRoutes.home;
        }
        if (onAuthPage || location == AppRoutes.splash || location == AppRoutes.onboarding) {
          return AppRoutes.home;
        }

        // Refresh the catalogue before opening an incident so a Pro user can
        // open newly admin-published scenarios through a direct link. The API
        // filters Pro content for regular users, and bundled/last-known content
        // remains available offline.
        final incidentId = state.pathParameters['id'];
        if (incidentId != null) {
          await incidents.fetchIncidents();
          if (incidents.isLocked(incidentId, isPro: billing.isPro)) {
            return AppRoutes.pro;
          }
        }
        return null;
      },
      errorBuilder: (context, state) => LocaleRebuilder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => context.go(AppRoutes.home),
              child: Text(AppStrings.back),
            ),
          ),
        ),
      ),
      routes: [
        // Startup: checking the saved session
        GoRoute(
          path: AppRoutes.splash,
          builder: (context, state) => LocaleRebuilder(builder: (_) => SplashScreen()),
        ),

        // Authentication
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider(create: (context) => LoginCubit(context.read<AuthRepository>())),
              BlocProvider(create: (context) => GoogleSignInCubit(context.read<AuthRepository>())),
            ],
            child: LocaleRebuilder(builder: (_) => LoginScreen()),
          ),
        ),
        GoRoute(
          path: AppRoutes.register,
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider(create: (context) => RegisterCubit(context.read<AuthRepository>())),
              BlocProvider(create: (context) => GoogleSignInCubit(context.read<AuthRepository>())),
            ],
            child: LocaleRebuilder(builder: (_) => RegisterScreen()),
          ),
        ),

        // UI-01 Onboarding
        GoRoute(
          path: AppRoutes.onboarding,
          builder: (context, state) => BlocProvider(
            create: (context) => OnboardingCubit(context.read<SettingsRepository>()),
            child: LocaleRebuilder(builder: (_) => OnboardingScreen()),
          ),
        ),

        // Bottom navigation: UI-02 Home, UI-03 Incident Library,
        // UI-08 ATC Academy, UI-09 Logbook
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              MainShellScreen(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              observers: branchObservers(),
              routes: [
                GoRoute(
                  path: AppRoutes.home,
                  builder: (context, state) => BlocProvider(
                    create: (context) => HomeCubit(
                      context.read<IncidentRepository>(),
                      context.read<BillingRepository>(),
                    )..load(),
                    child: LocaleRebuilder(builder: (_) => HomeScreen()),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              observers: branchObservers(),
              routes: [
                GoRoute(
                  path: AppRoutes.incidents,
                  builder: (context, state) => BlocProvider(
                    create: (context) => IncidentLibraryCubit(
                      context.read<IncidentRepository>(),
                      context.read<BillingRepository>(),
                    )..load(),
                    child: LocaleRebuilder(builder: (_) => IncidentLibraryScreen()),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              observers: branchObservers(),
              routes: [
                GoRoute(
                  path: AppRoutes.academy,
                  builder: (context, state) => BlocProvider(
                    create: (context) => AcademyCubit(context.read<LessonRepository>())..load(),
                    child: LocaleRebuilder(builder: (_) => AcademyScreen()),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              observers: branchObservers(),
              routes: [
                GoRoute(
                  path: AppRoutes.logbook,
                  builder: (context, state) => BlocProvider(
                    create: (context) => LogbookCubit(context.read<LogbookRepository>())..load(),
                    child: LocaleRebuilder(builder: (_) => LogbookScreen()),
                  ),
                ),
              ],
            ),
          ],
        ),

        // UI-04 Scenario Briefing
        GoRoute(
          path: AppRoutes.incidentPattern,
          builder: (context, state) => BlocProvider(
            create: (context) => BriefingCubit(context.read<IncidentRepository>())
              ..load(state.pathParameters['id'] ?? ''),
            child: LocaleRebuilder(builder: (_) => ScenarioBriefingScreen()),
          ),
        ),

        // UI-05 Decision, UI-06 Consequence, UI-07 Debrief
        GoRoute(
          path: AppRoutes.replayPattern,
          builder: (context, state) => BlocProvider(
            create: (context) => ReplayCubit(
              context.read<IncidentRepository>(),
              context.read<FeedbackService>(),
            )..start(
                state.pathParameters['id'] ?? '',
                resume: state.uri.queryParameters['resume'] == 'true',
              ),
            child: LocaleRebuilder(builder: (_) => ReplayScreen()),
          ),
        ),

        // UI-10 Settings
        GoRoute(
          path: AppRoutes.settings,
          builder: (context, state) => const SettingsScreen(),
        ),

        // UI-10.1 Upgrade to Pro
        GoRoute(
          path: AppRoutes.pro,
          builder: (context, state) => BlocProvider(
            create: (context) => ProCubit(context.read<BillingRepository>())..load(),
            child: LocaleRebuilder(builder: (_) => ProScreen()),
          ),
        ),

        // Admin-only screens (the router redirect above enforces the role).
        GoRoute(
          path: AppRoutes.adminDashboard,
          builder: (context, state) => LocaleRebuilder(builder: (_) => AdminDashboardScreen()),
        ),
        GoRoute(
          path: AppRoutes.adminIncidents,
          builder: (context, state) => LocaleRebuilder(builder: (_) => AdminIncidentsScreen()),
        ),
      ],
    );
  }
}
