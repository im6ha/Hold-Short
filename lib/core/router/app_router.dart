import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hold_short/core/router/app_routes.dart';
import 'package:hold_short/core/services/feedback_service.dart';
import 'package:hold_short/features/academy/data/lesson_repository.dart';
import 'package:hold_short/features/academy/logic/academy_cubit.dart';
import 'package:hold_short/features/academy/presentation/screens/academy_screen.dart';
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

/// Builds the app's [GoRouter] (screen flow from the specification).
class AppRouter {
  AppRouter._();

  static GoRouter create({required bool showOnboarding}) {
    return GoRouter(
      initialLocation: showOnboarding ? AppRoutes.onboarding : AppRoutes.home,
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => context.go(AppRoutes.home),
            child: const Text(AppStrings.back),
          ),
        ),
      ),
      routes: [
        // UI-01 Onboarding
        GoRoute(
          path: AppRoutes.onboarding,
          builder: (context, state) => BlocProvider(
            create: (context) => OnboardingCubit(context.read<SettingsRepository>()),
            child: const OnboardingScreen(),
          ),
        ),

        // Bottom navigation: UI-02 Home, UI-03 Incident Library,
        // UI-08 ATC Academy, UI-09 Logbook
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              MainShellScreen(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.home,
                  builder: (context, state) => BlocProvider(
                    create: (context) => HomeCubit(
                      context.read<IncidentRepository>(),
                      context.read<BillingRepository>(),
                    )..load(),
                    child: const HomeScreen(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.incidents,
                  builder: (context, state) => BlocProvider(
                    create: (context) => IncidentLibraryCubit(
                      context.read<IncidentRepository>(),
                      context.read<BillingRepository>(),
                    )..load(),
                    child: const IncidentLibraryScreen(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.academy,
                  builder: (context, state) => BlocProvider(
                    create: (context) => AcademyCubit(context.read<LessonRepository>())..load(),
                    child: const AcademyScreen(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.logbook,
                  builder: (context, state) => BlocProvider(
                    create: (context) => LogbookCubit(context.read<LogbookRepository>())..load(),
                    child: const LogbookScreen(),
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
            child: const ScenarioBriefingScreen(),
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
            child: const ReplayScreen(),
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
            child: const ProScreen(),
          ),
        ),
      ],
    );
  }
}
