import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:hold_short/core/analytics/analytics_service.dart';
import 'package:hold_short/core/router/app_routes.dart';
import 'package:hold_short/core/services/api_client.dart';
import 'package:hold_short/core/services/firebase_bootstrap.dart';
import 'package:hold_short/features/auth/data/auth_repository.dart';
import 'package:hold_short/features/auth/logic/auth_cubit.dart';
import 'package:hold_short/features/auth/logic/auth_state.dart';

const AndroidNotificationChannel _updatesChannel = AndroidNotificationChannel(
  'hold_short_updates',
  'Hold Short updates',
  description: 'New incidents and learning reminders.',
  importance: Importance.high,
);

@pragma('vm:entry-point')
Future<void> holdShortFirebaseBackgroundHandler(RemoteMessage message) async {
  await FirebaseBootstrap.initialize();
}

/// Owns FCM permission/token lifecycle and notification tap routing.
/// The backend stores device tokens and decides who receives each push.
class PushNotificationService {
  PushNotificationService({
    required AuthRepository auth,
    required ApiClient api,
    required AnalyticsService analytics,
    required GoRouter router,
  })  : _auth = auth,
        _api = api,
        _analytics = analytics,
        _router = router;

  final AuthRepository _auth;
  final ApiClient _api;
  final AnalyticsService _analytics;
  final GoRouter _router;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  StreamSubscription<AuthState>? _authSubscription;
  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedSubscription;
  String? _registeredToken;
  bool _initialized = false;

  Future<void> initialize(AuthCubit authCubit) async {
    if (_initialized || !FirebaseBootstrap.isInitialized) return;
    _initialized = true;

    FirebaseMessaging.onBackgroundMessage(holdShortFirebaseBackgroundHandler);
    await _initializeLocalNotifications();
    // Foreground alerts are displayed by flutter_local_notifications on both
    // platforms; disabling the native iOS foreground banner avoids duplicates.
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: false,
      sound: false,
    );

    _tokenSubscription = FirebaseMessaging.instance.onTokenRefresh.listen(_registerToken);
    _foregroundSubscription = FirebaseMessaging.onMessage.listen(_showForegroundNotification);
    _openedSubscription = FirebaseMessaging.onMessageOpenedApp.listen(_handleOpenedMessage);
    _authSubscription = authCubit.stream.listen(_handleAuthState);

    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _handleOpenedMessage(initialMessage);
    } else {
      final launchDetails = await _localNotifications.getNotificationAppLaunchDetails();
      final payload = launchDetails?.notificationResponse?.payload;
      if (launchDetails?.didNotificationLaunchApp == true && payload != null && payload.isNotEmpty) {
        _routeFromPayload(payload);
      }
    }
    await _handleAuthState(authCubit.state);

    // Remove the server-side token before the JWT session is cleared.
    _auth.setBeforeSignOutHandler(_unregisterCurrentDevice);
  }

  Future<void> _initializeLocalNotifications() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _localNotifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload == null || payload.isEmpty) return;
        _routeFromPayload(payload);
      },
    );
    final android = _localNotifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(_updatesChannel);
  }

  Future<void> _handleAuthState(AuthState state) async {
    if (state.status == AuthStatus.unknown) return;
    final user = state.user;
    if (user == null) {
      await _deleteLocalToken();
      await _analytics.setUserId(null);
      return;
    }
    await _analytics.setUserId(user.id.toString());
    await _analytics.setUserProperty('user_role', user.role.name);
    try {
      final permission = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      final isAllowed = permission.authorizationStatus == AuthorizationStatus.authorized ||
          permission.authorizationStatus == AuthorizationStatus.provisional;
      if (!isAllowed) return;

      // Apple requires the APNs token to be available before the FCM token can
      // reliably be requested. FCM token refresh will retry later if needed.
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        for (var attempt = 0; attempt < 10; attempt++) {
          if (await FirebaseMessaging.instance.getAPNSToken() != null) break;
          await Future<void>.delayed(const Duration(milliseconds: 300));
        }
      }
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) await _registerToken(token);
    } on Exception {
      // Permission denial or FCM unavailability must not block sign-in.
    }
  }

  Future<void> _registerToken(String token) async {
    if (_auth.currentUser == null || token.isEmpty) return;
    final previousToken = _registeredToken;
    if (previousToken != null && previousToken != token) {
      try {
        await _auth.withAccessToken((accessToken) => _api.post(
              '/api/devices/unregister',
              token: accessToken,
              body: {'token': previousToken},
            ));
      } on Exception {
        // An expired token is removed by the backend after its next FCM send.
      }
    }
    final platform = kIsWeb
        ? 'web'
        : defaultTargetPlatform == TargetPlatform.iOS
            ? 'ios'
            : defaultTargetPlatform == TargetPlatform.android
                ? 'android'
                : 'unknown';
    try {
      await _auth.withAccessToken((accessToken) => _api.post(
            '/api/devices',
            token: accessToken,
            body: {'token': token, 'platform': platform},
          ));
      _registeredToken = token;
    } on Exception {
      // The next app launch or FCM token refresh retries registration.
    }
  }

  Future<void> _unregisterCurrentDevice() async {
    final token = _registeredToken;
    if (token == null) return;
    try {
      await _auth.withAccessToken((accessToken) => _api.post(
            '/api/devices/unregister',
            token: accessToken,
            body: {'token': token},
          ));
    } on Exception {
      // FCM token deletion below also invalidates delivery if the API is offline.
    }
    _registeredToken = null;
    await _deleteLocalToken();
  }

  Future<void> _deleteLocalToken() async {
    try {
      await FirebaseMessaging.instance.deleteToken();
    } on Exception {
      // A later sign-in can register the refreshed token.
    }
    _registeredToken = null;
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final title = message.notification?.title ?? 'Hold Short';
    final body = message.notification?.body ?? 'There is an update for your training.';
    await _analytics.logEvent(
      'push_notification_received',
      parameters: {'notification_type': message.data['type']?.toString() ?? 'unknown'},
    );
    await _localNotifications.show(
      id: (message.messageId?.hashCode.abs() ?? DateTime.now().millisecondsSinceEpoch) % 2147483647,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _updatesChannel.id,
          _updatesChannel.name,
          channelDescription: _updatesChannel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: jsonEncode(message.data),
    );
  }

  void _handleOpenedMessage(RemoteMessage message) {
    _analytics.logEvent(
      'push_notification_opened',
      parameters: {'notification_type': message.data['type']?.toString() ?? 'unknown'},
    );
    _routeForData(message.data.map((key, value) => MapEntry(key, value?.toString() ?? '')));
  }

  void _routeFromPayload(String payload) {
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        _routeForData(decoded.map((key, value) => MapEntry(key, '$value')));
      }
    } on FormatException {
      // Ignore malformed notification payloads.
    }
  }

  void _routeForData(Map<String, String> data) {
    final type = data['type'];
    final incidentId = data['incident_id'];
    if (type == 'new_incident' && incidentId != null && incidentId.isNotEmpty) {
      _router.push(AppRoutes.incident(incidentId));
    } else {
      _router.go(AppRoutes.incidents);
    }
  }

  Future<void> dispose() async {
    await _authSubscription?.cancel();
    await _tokenSubscription?.cancel();
    await _foregroundSubscription?.cancel();
    await _openedSubscription?.cancel();
    _auth.setBeforeSignOutHandler(null);
  }
}
