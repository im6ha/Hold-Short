# Hold Short - Flutter front end

Complete, backend-free Flutter implementation of the **Hold Short** UI/UX specification
(11 screens, all navigation flows). Data is simulated with local, in-memory repositories.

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

## Assumptions / decisions

* **Lessons and settings rows had no screens in the spec.** Academy lessons open a short practice
  bottom sheet (2 questions each) so progress can change; About / Disclaimer / Privacy open text sheets and
  Contact & Feedback opens a validated form (send is simulated).
* **Filter button** (Incident Library) opens a sort + status sheet; the Academy header badge is decorative.
* **Light Mode / System Default** need colours the spec does not give: a light palette was derived.
* **Price**: the screenshot shows the placeholder "[Google Play price]"; the app shows a simulated `$4.99`.
  Purchase/restore are simulated; Pro unlocks the three Pro incidents and persists.
* Disclaimer checkbox starts **unchecked** (the screenshot shows the checked state) so the acknowledgement is explicit.
* Dummy data: 6 incidents (3 free, 3 Pro), seeded so the screens match the screenshots
  (2/6 replays, 2/5 lessons, US Airways 1549 at 2 of 5 decisions, 2 of 4 hangar aircraft).
* Debrief adds a short "Lessons learned" list below "Contributing factors" (the onboarding promises it).
* Bottom-nav "selected" pill: the screenshots disagree, so only the amber colour is used.
* Pro entry from Settings is not implemented (the Settings screenshot has no Pro row).

## Dependencies

`flutter_bloc`, `equatable`, `go_router`, `shared_preferences` (+ `flutter_lints` dev).
No Firebase, no network, no database package.
