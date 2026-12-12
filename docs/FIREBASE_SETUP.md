# Firebase setup (FCM + Analytics)

Hold Short uses Firebase only for push delivery and product analytics. Its Flask API remains the source of truth for users, roles, incidents, and learning progress. The Flutter app still runs without Firebase configuration; push and analytics are then disabled. Screen views are captured through the GoRouter analytics observer when Firebase is initialized.

## 1. Configure the Flutter platforms

The source archive does not include generated `android/` or `ios/` platform projects. Create them first (or use the ones in your existing Flutter app):

```bash
flutter create hold_short --org com.holdshort --platforms=android,ios
```

Create a Firebase project in the Firebase console. Register the Android application using its actual `applicationId` (normally `com.holdshort.hold_short`) and the iOS application using the bundle identifier from Xcode. Then install and run FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project YOUR_FIREBASE_PROJECT_ID --platforms=android,ios
```

This adds the platform configuration files and Gradle/plugin integration needed by the native SDKs. Keep `google-services.json` and `GoogleService-Info.plist` out of public source control if your repository policy treats them as private configuration. The application initializes Firebase from these native platform files; no project-specific Firebase identifiers are embedded in the Dart source.

For Android, use a current Flutter toolchain and ensure the generated app uses the compile SDK required by the installed Firebase and local-notification plugins. For iOS, enable the **Push Notifications** capability and configure an APNs authentication key in Firebase Console → Project Settings → Cloud Messaging. Enable the **Background Modes → Remote notifications** capability if background data handling is needed.

## 2. Configure Firebase Cloud Messaging on the backend

Create a Firebase service account with permission to send Firebase Cloud Messaging messages. Do not put its JSON key in the Flutter app or commit it to Git. Provide its path and Firebase project ID to the Flask process:

```bash
export FIREBASE_PROJECT_ID=your-firebase-project-id
export FIREBASE_SERVICE_ACCOUNT_FILE=/secure/path/firebase-service-account.json
```

Alternatively, omit `FIREBASE_SERVICE_ACCOUNT_FILE` and configure Google Application Default Credentials for the backend runtime. `FIREBASE_PROJECT_ID` is still required. Install backend dependencies:

```bash
cd backend
pip install -r requirements.txt
```

If Firebase credentials are absent, the backend continues to serve the API but skips push sends and writes a diagnostic log entry when a send is attempted.

## 3. Push notification behavior

- When an admin creates a free incident, devices registered by all notification-enabled accounts are eligible for a push.
- When an admin creates a Pro-only incident, only Pro and admin devices receive the push.
- The Flutter client registers its FCM token after sign-in, updates it when FCM rotates it, and unregisters it before sign-out.
- Notification taps open the incident briefing for a new incident or the Incident Library for a learning reminder.
- Foreground messages are displayed using `flutter_local_notifications`.

Users can disable push delivery through the authenticated endpoint `POST /api/notifications/preferences` with `{"enabled": false}` (and re-enable it with `true`). The default is enabled, subject to the operating-system permission prompt. Notification preferences should be surfaced in Settings before production release.

## 4. Three-day learning reminders

Reminder eligibility is evaluated on the server so it works across devices and reinstalls. The progress API updates the user's `last_activity_at`. A reminder is due when at least three days have passed since the later of the last learning activity and the last reminder. A reminder is not sent when the learner has completed every active incident available to their role:

- Regular accounts are evaluated against free incidents.
- Pro accounts are evaluated against all active incidents.
- Admin accounts do not receive learning reminders.

The Flutter client synchronizes its bundled/managed incident catalogue manifest and progress to the API. Existing bundled incidents are included in the manifest even if their full content remains bundled in the app. Admin-created incidents enter the same catalogue automatically.

Run the Flask command once per day using cron, a container scheduler, or a managed job scheduler. For example, run at 09:00 UTC daily:

```cron
0 9 * * * cd /path/to/hold_short/backend && /path/to/venv/bin/flask --app run send-learning-reminders
```

The command is idempotent within each three-day interval. If it is not scheduled, the API will still save progress and send new-incident notifications, but no periodic learning reminders will be generated.

## 5. Analytics events

When Firebase is initialized, the app records events including:

- `app_open`
- `sign_up` and `login` (method parameter: password or Google)
- `incident_catalogue_loaded`
- `incident_replay_started`
- `incident_decision_confirmed`
- `incident_replay_completed`
- `lesson_completed`
- `push_notification_received` and `push_notification_opened`

The Firebase Analytics user ID is the server user ID; the `user_role` user property is updated on authentication. Avoid adding e-mail addresses, names, free-form user content, or other personal data to event parameters.


## 6. Local SQLite storage

The Flutter app uses `sqflite` on Android/iOS. It stores the latest downloaded incident catalogue in `cached_incidents`
and replay choices/completion/debrief state in `incident_progress`. Free content is shared in the on-device cache;
Pro-only content is scoped to the account that downloaded it. This prevents a later regular sign-in from reading a
previous Pro account's cached Pro content. Progress is stored locally before the network request; rows with a null
`synced_at` value are retried when the catalogue is next fetched online. Completion and debrief flags are monotonic.

The Flutter tests use `sqflite_common_ffi` to run these same SQLite operations in memory. On non-mobile desktop
runtimes, configure the FFI database factory before opening the database.
