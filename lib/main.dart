import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hold_short/core/analytics/analytics_service.dart';
import 'package:hold_short/core/config/app_config.dart';
import 'package:hold_short/core/database/local_database.dart';
import 'package:hold_short/core/database/local_store.dart';
import 'package:hold_short/core/database/session_store.dart';
import 'package:hold_short/core/router/app_router.dart';
import 'package:hold_short/core/router/router_refresh_notifier.dart';
import 'package:hold_short/core/services/api_client.dart';
import 'package:hold_short/core/notifications/push_notification_service.dart';
import 'package:hold_short/core/services/feedback_service.dart';
import 'package:hold_short/core/services/firebase_bootstrap.dart';
import 'package:hold_short/core/services/google_id_token_provider.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/features/academy/data/lesson_repository.dart';
import 'package:hold_short/features/admin/data/admin_repository.dart';
import 'package:hold_short/features/auth/data/auth_repository.dart';
import 'package:hold_short/features/auth/logic/auth_cubit.dart';
import 'package:hold_short/features/incidents/data/incident_repository.dart';
import 'package:hold_short/features/logbook/data/logbook_repository.dart';
import 'package:hold_short/features/pro/data/billing_repository.dart';
import 'package:hold_short/features/settings/data/settings_repository.dart';
import 'package:hold_short/features/settings/logic/settings_cubit.dart';
import 'package:hold_short/l10n/app_strings.dart';
import 'package:http/http.dart' as http;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await FirebaseBootstrap.initialize();
  final store = await LocalStore.open();
  final database = await LocalDatabase.open();
  runApp(HoldShortApp(
    store: store,
    database: database,
    sessionStore: SecureSessionStore(),
  ));
}

class HoldShortApp extends StatefulWidget {
  const HoldShortApp({
    super.key,
    required this.store,
    this.database,
    required this.sessionStore,
    this.httpClient,
    this.apiBaseUrl,
    this.googleProvider,
    this.analytics,
  });

  /// Preferences (theme, onboarding flag, Pro unlock).
  final LocalStore store;

  /// Local SQLite cache and replay-progress store. Optional only for tests.
  final LocalDatabase? database;

  /// Where the access token is kept (secure storage in the real app).
  final SessionStore sessionStore;

  /// Injectable for tests; defaults to a real HTTP client.
  final http.Client? httpClient;

  /// Defaults to [AppConfig.apiBaseUrl].
  final String? apiBaseUrl;

  /// Source of Google ID tokens; defaults to the native Google Sign-In SDK.
  final GoogleIdTokenProvider? googleProvider;

  /// Injectable analytics facade; defaults to Firebase Analytics when configured.
  final AnalyticsService? analytics;

  @override
  State<HoldShortApp> createState() => _HoldShortAppState();
}

class _HoldShortAppState extends State<HoldShortApp> {
  late final SettingsRepository _settings;
  late final IncidentRepository _incidents;
  late final AdminRepository _admin;
  late final LessonRepository _lessons;
  late final BillingRepository _billing;
  late final LogbookRepository _logbook;
  late final FeedbackService _feedback;
  late final AnalyticsService _analytics;
  late final PushNotificationService _pushNotifications;
  late final ApiClient _api;
  late final AuthRepository _auth;
  late final AuthCubit _authCubit;
  late final StreamSubscription<AuthState> _authRoleSubscription;
  late final RouterRefreshNotifier _routerRefresh;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _settings = SettingsRepository(widget.store);
    _analytics = widget.analytics ?? const AnalyticsService();
    _lessons = LessonRepository();
    _billing = BillingRepository(widget.store);
    _feedback = FeedbackService();
    _api = ApiClient(
      baseUrl: widget.apiBaseUrl ?? AppConfig.apiBaseUrl,
      httpClient: widget.httpClient,
    );
    _auth = AuthRepository(
      api: _api,
      store: widget.sessionStore,
      google: widget.googleProvider ?? PlatformGoogleIdTokenProvider(),
      analytics: _analytics,
    );
    _authCubit = AuthCubit(_auth);
    _authRoleSubscription = _authCubit.stream.listen(
      (state) => _billing.setAccountRole(state.user?.role),
    );
    _incidents = IncidentRepository(
      api: _api,
      auth: _auth,
      database: widget.database,
      analytics: _analytics,
    );
    _admin = AdminRepository(api: _api, auth: _auth);
    _logbook = LogbookRepository(_incidents, _lessons);
    _routerRefresh = RouterRefreshNotifier(_authCubit.stream);
    _router = AppRouter.create(
      authCubit: _authCubit,
      settings: _settings,
      incidents: _incidents,
      billing: _billing,
      refreshListenable: _routerRefresh,
      analyticsObserverFactory: Firebase.apps.isEmpty
          ? null
          : () => FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
    );
    _pushNotifications = PushNotificationService(
      auth: _auth,
      api: _api,
      analytics: _analytics,
      router: _router,
    );
    unawaited(_pushNotifications.initialize(_authCubit));
    _analytics.logEvent('app_open');
    // Look for a saved session; the router shows the splash until it is known.
    _authCubit.restoreSession();
  }

  @override
  void dispose() {
    _router.dispose();
    unawaited(_pushNotifications.dispose());
    unawaited(widget.database?.close() ?? Future<void>.value());
    _routerRefresh.dispose();
    _authRoleSubscription.cancel();
    _authCubit.close();
    _auth.dispose();
    _api.close();
    _incidents.dispose();
    _lessons.dispose();
    _billing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<SettingsRepository>.value(value: _settings),
        RepositoryProvider<IncidentRepository>.value(value: _incidents),
        RepositoryProvider<AdminRepository>.value(value: _admin),
        RepositoryProvider<LessonRepository>.value(value: _lessons),
        RepositoryProvider<BillingRepository>.value(value: _billing),
        RepositoryProvider<LogbookRepository>.value(value: _logbook),
        RepositoryProvider<FeedbackService>.value(value: _feedback),
        RepositoryProvider<AuthRepository>.value(value: _auth),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: _authCubit),
          BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(_settings, _feedback)),
        ],
        child: BlocBuilder<SettingsCubit, SettingsState>(
          buildWhen: (previous, current) =>
              previous.themeMode != current.themeMode || previous.locale != current.locale,
          builder: (context, settings) {
            return MaterialApp.router(
              title: AppStrings.appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: settings.themeMode,
              locale: settings.locale,
              supportedLocales: const [Locale('en'), Locale('fr')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              routerConfig: _router,
              builder: (context, child) {
                final isDark = Theme.of(context).brightness == Brightness.dark;
                final palette = isDark ? AppPalette.dark : AppPalette.light;
                return AnnotatedRegion<SystemUiOverlayStyle>(
                  value: (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
                    statusBarColor: Colors.transparent,
                    systemNavigationBarColor: palette.background,
                  ),
                  child: child ?? const SizedBox.shrink(),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
