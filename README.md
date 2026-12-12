# Hold Short - Flutter front end

Flutter implementation of the **Hold Short** learner UI/UX specification (11 screens, all navigation flows), plus role-based admin screens
plus **registration and login** (e-mail + password, or **Google / OpenID Connect**) backed by a small
**Flask API** (`backend/`) that issues **JWT** access tokens with rotating refresh tokens.
All design decisions are explained in [`docs/AUTHENTICATION.md`](docs/AUTHENTICATION.md).

* `sqflite` persists the latest full incident catalogue in `cached_incidents` and per-account replay state in
  `incident_progress`. Decisions are written locally first and synchronized to the Flask API when connectivity returns.
  Pro-only cache rows are account-scoped so a regular account cannot read content downloaded by a Pro account.
* Firebase Cloud Messaging handles new-incident pushes and server-scheduled three-day learning reminders. Reminders
  stop when a user has completed every active incident available to their role. Firebase Analytics records learning,
  authentication, notification and screen-view events when Firebase is configured.
* Accounts are real: `backend/` stores users in SQLite with a server-authoritative `admin`, `pro` or `regular` role.
  See `backend/README.md` for the table scheme, API reference and security notes.

## Run it

**1. Start the backend** (see `backend/README.md`):

```bash
cd backend
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
SECRET_KEY=$(python -c "import secrets; print(secrets.token_hex(32))") python run.py
```

**2. Start the app.** This archive contains the Dart sources, assets and config (no `android/` / `ios/` folders).

```bash
flutter create hold_short --org com.holdshort --platforms=android,ios
# copy lib/, test/, assets/, pubspec.yaml, analysis_options.yaml from this archive
# over the generated project (replace the generated ones), then:
cd hold_short
flutter pub get
flutter analyze
flutter test
flutter run                      # Android emulator / iOS simulator on the same computer
```

Where the app looks for the API (`AppConfig.apiBaseUrl`): `http://10.0.2.2:5000` on the Android emulator
(that address is the host computer), `http://127.0.0.1:5000` elsewhere. For a **real phone** use your computer's
LAN address and make sure both are on the same Wi-Fi:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:5000
```

**Google sign-in** needs your OAuth *Web application* client id (see `docs/AUTHENTICATION.md`, section 4, for the
Android/iOS setup). The same id goes to the backend (`GOOGLE_CLIENT_IDS`) and to the app:

```bash
flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=123456-abc.apps.googleusercontent.com
```

Without it the "Continue with Google" button is hidden and everything else works.

**Platform setup for plain `http://` during development** (production should use HTTPS and none of this):

* Android - in `android/app/src/main/AndroidManifest.xml`, add inside `<manifest>`
  `<uses-permission android:name="android.permission.INTERNET"/>` and on the `<application>` tag
  `android:usesCleartextTraffic="true"`.
* iOS - in `ios/Runner/Info.plist` add
  `<key>NSAppTransportSecurity</key><dict><key>NSAllowsLocalNetworking</key><true/></dict>`
  (a LAN IP address on a real device additionally needs `NSAllowsArbitraryLoads`, or use HTTPS).

Requires Flutter 3.32+ (Dart 3.8+) for the Firebase and local-notification plugins; the backend requires Python 3.11+. The Inter font is bundled in `assets/fonts` (SIL OFL licence included).
To see onboarding again, clear the app's storage (settings, the onboarding flag and the Pro unlock are persisted).

## Project structure (follows the provided structure)

```
lib/
  main.dart                      app root, repositories, SettingsCubit, MaterialApp.router
  core/
    config/        AppConfig (simulated latency, dummy price, featured incident)
    constants/     AppConstants, AppSpacing, AppRadius
    theme/         AppPalette (spec colours, dark + light), AppTextStyles, AppTheme
    database/      LocalDatabase (SQLite cache/progress), LocalStore (preferences), SessionStore (secure tokens)
  analytics/     AnalyticsService (Firebase Analytics facade)
  notifications/ PushNotificationService (FCM token lifecycle and notification taps)
    services/      ApiClient (HTTP/JSON to the Flask API), FeedbackService (haptics + click sound)
    router/        AppRoutes, AppRouter (go_router, StatefulShellRoute for the tabs)
    widgets/       PrimaryButton, AppCard, AppBottomNavBar, AppProgressBar, controls,
                   illustrations, info note, loading/error views, ...
  features/<feature>/{data, logic, presentation/{screens, widgets}}
    auth  onboarding  home  incidents  replay  academy  logbook  settings  pro  admin  shell
  l10n/            AppStrings (all user-facing copy in one place)
```

## Screens (spec IDs)

| ID | Screen | Entry |
|----|--------|-------|
| - | Splash (checks the saved session) | app start |
| - | **Login** (email + password, inline errors, Continue with Google) | signed out |
| - | **Registration** (nickname, email, password, confirm, Continue with Google) | "Create account" on Login |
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
| UI-10.1 | Pro access information and status | Home PRO row, Pro incidents |
| ADMIN-01 | Admin dashboard (user totals by role, incident total) | Admin sign-in |
| ADMIN-02 | Incident management (create, edit, delete) | Admin dashboard |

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
| `AuthCubit` | app-wide auth state (unknown / authenticated / unauthenticated); the router listens to it |
| `AdminRepository` | admin dashboard stats and incident CRUD over the authenticated API |
| `LoginCubit` | login form: validation, submit, server error mapping |
| `RegisterCubit` | registration form: validation, submit, "email already registered" under the email field |
| `GoogleSignInCubit` | "Continue with Google": loading / error state (cancelling is not an error) |

## Authentication flow

```
launch -> Splash (session check) -> first launch?  -> Onboarding -> Login <-> Register
                                  -> regular / pro -> Home
                                  -> admin         -> Admin Dashboard -> Manage Incidents
```

* The router guard is role-aware: admins are restricted to the dashboard and incident-management screens; regular and
  Pro users use the learner app. Admin endpoints independently enforce the role on the server.
* Public registration and Google sign-in always create regular users. Pro/admin roles are assigned server-side and are
  included in `/me`, login and token-refresh responses.
* `features/auth/data/auth_repository.dart` talks to the API through `core/services/api_client.dart`.
  It holds the **JWT access token** (15 min) and the **refresh token** (30 days, single use, rotated), both in
  **secure storage** (`flutter_secure_storage`: Keychain / Keystore) together with the user, so the app opens offline.
* Tokens are refreshed automatically: 30 s before expiry, and once more if the server answers `token_expired`.
  Parallel requests share a single refresh (a refresh token works only once). Use
  `AuthRepository.withAccessToken(...)` for every authenticated API call. A rejected refresh token signs the user out;
  network errors never do.
* On start the saved session is verified (`GET /api/auth/me`, refreshing first if needed): rejected -> signed out;
  server unreachable -> the saved session is kept.
* **Continue with Google**: the native Google SDK returns an OpenID Connect ID token
  (`core/services/google_id_token_provider.dart`), the app sends it to `POST /api/auth/google`, and the backend
  verifies it and signs the user in - creating the account on first use. The same button is on Login and Register.
* Client-side validation mirrors the backend rules (`features/auth/logic/auth_validators.dart`); the server stays the
  source of truth and its field errors (e.g. `email_taken`) are shown under the matching field.
* Nicknames are free text and may be shared by several users; Home greets the user with theirs. Google users get
  theirs from their Google profile.
* Sign out clears the device first, signs out of Google, then revokes the session on the server (best effort).
* Replay progress is stored locally per account and synchronized to the API. The API also tracks activity timestamps
  and completion for reminder eligibility. Lessons/settings remain device-local. Pro access for signed-in users comes
  from their database role; the old device-only purchase simulation cannot grant a server role.

## Assumptions / decisions

* **Lessons and settings rows had no screens in the spec.** Academy lessons open a short practice
  bottom sheet (2 questions each) so progress can change; About / Disclaimer / Privacy open text sheets and
  Contact & Feedback opens a validated form (send is simulated).
* **Filter button** (Incident Library) opens a sort + status sheet; the Academy header badge is decorative.
* **Light Mode / System Default** need colours the spec does not give: a light palette was derived.
* **Price**: the screenshot shows the placeholder "[Google Play price]"; `$4.99` remains a display placeholder. Signed-in users receive Pro access only through the server-side role.
  Purchase/restore are simulated; Pro unlocks the three Pro incidents and persists.
* Disclaimer checkbox starts **unchecked** (the screenshot shows the checked state) so the acknowledgement is explicit.
* Dummy data: 6 incidents (3 free, 3 Pro), seeded so the screens match the screenshots
  (2/6 replays, 2/5 lessons, US Airways 1549 at 2 of 5 decisions, 2 of 4 hangar aircraft).
* Debrief adds a short "Lessons learned" list below "Contributing factors" (the onboarding promises it).
* Bottom-nav "selected" pill: the screenshots disagree, so only the amber colour is used.
* Pro entry from Settings is not implemented (the Settings screenshot has no Pro row).

## Dependencies

`flutter_bloc`, `equatable`, `go_router`, `shared_preferences`, `http`, `flutter_secure_storage`,
`google_sign_in`, `sqflite`, `firebase_core`, `firebase_messaging`, `firebase_analytics`,
`flutter_local_notifications` (+ `sqflite_common_ffi` and `flutter_lints` dev).
Backend: `Flask`, `PyJWT[crypto]`, `firebase-admin` (FCM delivery).

Firebase app configuration and reminder scheduling: [`docs/FIREBASE_SETUP.md`](docs/FIREBASE_SETUP.md).


## Local persistence, push notifications and analytics

See [`docs/FIREBASE_SETUP.md`](docs/FIREBASE_SETUP.md) for Firebase project setup, Android/iOS configuration,
backend service-account configuration, and the daily reminder scheduler. Firebase project credentials are intentionally
not included in this source archive. Without Firebase configuration, the app still works, but push delivery and
analytics are disabled. The SQLite cache and replay progress continue to work independently.

The backend reminder job must be scheduled daily. It sends at most one reminder per user per three-day inactivity
window and skips accounts that have completed the active incident catalogue for their role. Learning progress is
synchronized through `GET /api/progress` and `PUT /api/progress/<incident_id>`.
