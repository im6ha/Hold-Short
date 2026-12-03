# Hold Short - Flutter front end
## Run it

This archive contains the Dart sources, assets and config (no `android/` / `ios/` folders).

```bash
flutter create hold_short --org com.holdshort --platforms=android,ios
# copy lib/, test/, assets/, pubspec.yaml, analysis_options.yaml from this archive
# over the generated project (replace the generated ones), then:
cd hold_short
flutter pub get
flutter analyze
flutter test
flutter run
```

Requires Flutter 3.24+ (Dart 3.4+). The Inter font is bundled in `assets/fonts` (SIL OFL licence included).
To see onboarding again, clear the app's storage (settings, the onboarding flag and the Pro unlock are persisted).

## Project structure (follows the provided structure)

```
lib/
  main.dart                      app root, repositories, SettingsCubit, MaterialApp.router
  core/
    config/        AppConfig (simulated latency, dummy price, featured incident)
    constants/     AppConstants, AppSpacing, AppRadius
    theme/         AppPalette (spec colours, dark + light), AppTextStyles, AppTheme
    database/      LocalStore (SharedPreferences wrapper, preferences only)
    services/      FeedbackService (haptics + click sound, honours Settings)
    router/        AppRoutes, AppRouter (go_router, StatefulShellRoute for the tabs)
    widgets/       PrimaryButton, AppCard, AppBottomNavBar, AppProgressBar, controls,
                   illustrations, info note, loading/error views, ...
  features/<feature>/{data, logic, presentation/{screens, widgets}}
    onboarding  home  incidents  replay  academy  logbook  settings  pro  shell
  l10n/            AppStrings (all user-facing copy in one place)
```

## Screens (spec IDs)

| ID | Screen | Entry |
|----|--------|-------|
| UI-01 | Onboarding (disclaimer checkbox gates "Get Started") | first launch |
| UI-02 | Home (continue learning, featured incident, explore, Pro row) | landing |
| UI-03 | Incident Library (search, category chips, filter/sort sheet, featured card) | bottom nav |
| UI-04 | Scenario Briefing | select an incident |
| UI-05 | Decision (disabled -> enabled "Confirm Decision") | Start / Continue Replay |
| UI-06 | Consequence | Confirm Decision |
| UI-07 | Debrief | Continue on the last decision |
| UI-08 | ATC Academy (+ practice bottom sheet) | bottom nav |
| UI-09 | Logbook (stats, achievements, hangar) | bottom nav / Complete Replay |
| UI-10 | Settings (theme, sound, haptics, info sheets, feedback form) | gear icon on Home |
| UI-10.1 | Upgrade to Pro (simulated purchase / restore) | Home PRO row, Pro incidents |

## Cubits

| Cubit | Responsibility |
|-------|----------------|
| `OnboardingCubit` | disclaimer acknowledgement, completes onboarding |
| `HomeCubit` | unfinished replay + featured incident, reacts to progress / Pro changes |
| `IncidentLibraryCubit` | loading, search, category, sort, status filter, Pro locks |
| `BriefingCubit` | loads one incident, knows whether a replay can be continued |
| `ReplayCubit` | Decision -> Consequence -> Debrief flow, option selection, saved progress, completion |
| `AcademyCubit` | lessons + overall academy progress |
| `LessonPracticeCubit` | one practice session (select, check, next, finish), saves progress |
| `LogbookCubit` | derived stats, achievements and hangar from incident + lesson progress |
| `SettingsCubit` | theme mode, sound effects, haptic feedback (persisted) |
| `FeedbackFormCubit` | Contact & Feedback form validation and simulated send |
| `ProCubit` | price loading, simulated purchase and restore |


## Dependencies

`flutter_bloc`, `equatable`, `go_router`, `shared_preferences` (+ `flutter_lints` dev).
