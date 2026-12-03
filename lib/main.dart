import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hold_short/core/database/local_store.dart';
import 'package:hold_short/core/router/app_router.dart';
import 'package:hold_short/core/services/feedback_service.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/features/academy/data/lesson_repository.dart';
import 'package:hold_short/features/incidents/data/incident_repository.dart';
import 'package:hold_short/features/logbook/data/logbook_repository.dart';
import 'package:hold_short/features/pro/data/billing_repository.dart';
import 'package:hold_short/features/settings/data/settings_repository.dart';
import 'package:hold_short/features/settings/logic/settings_cubit.dart';
import 'package:hold_short/l10n/app_strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final store = await LocalStore.open();
  runApp(HoldShortApp(store: store));
}

class HoldShortApp extends StatefulWidget {
  const HoldShortApp({super.key, required this.store});

  final LocalStore store;

  @override
  State<HoldShortApp> createState() => _HoldShortAppState();
}

class _HoldShortAppState extends State<HoldShortApp> {
  late final SettingsRepository _settings;
  late final IncidentRepository _incidents;
  late final LessonRepository _lessons;
  late final BillingRepository _billing;
  late final LogbookRepository _logbook;
  late final FeedbackService _feedback;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _settings = SettingsRepository(widget.store);
    _incidents = IncidentRepository();
    _lessons = LessonRepository();
    _billing = BillingRepository(widget.store);
    _logbook = LogbookRepository(_incidents, _lessons);
    _feedback = FeedbackService();
    _router = AppRouter.create(showOnboarding: !_settings.isOnboardingComplete);
  }

  @override
  void dispose() {
    _router.dispose();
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
        RepositoryProvider<LessonRepository>.value(value: _lessons),
        RepositoryProvider<BillingRepository>.value(value: _billing),
        RepositoryProvider<LogbookRepository>.value(value: _logbook),
        RepositoryProvider<FeedbackService>.value(value: _feedback),
      ],
      child: BlocProvider(
        create: (_) => SettingsCubit(_settings, _feedback),
        child: BlocBuilder<SettingsCubit, SettingsState>(
          buildWhen: (previous, current) => previous.themeMode != current.themeMode,
          builder: (context, settings) {
            return MaterialApp.router(
              title: AppStrings.appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: settings.themeMode,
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
